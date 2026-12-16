package dev.bosz.ceilingcanvas.storage

import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.commands.MoveNode
import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import kotlinx.coroutines.delay
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.atomic.AtomicInteger

class AutosaveCoordinatorTest {
    private class FlakyStore(private val d: ProjectStore) : ProjectStore by d {
        @Volatile
        var failAppends = false

        @Volatile
        var appendBias = 0
        val appendCalls = AtomicInteger()
        val snapshotCalls = AtomicInteger()

        override suspend fun append(id: String, eventsJson: List<String>, nowEpochMs: Long): Int {
            appendCalls.incrementAndGet()
            if (failAppends) throw IllegalStateException("giả lập lỗi ghi")
            return d.append(id, eventsJson, nowEpochMs) + appendBias
        }

        override suspend fun saveSnapshot(id: String, snapshotJson: String, coveredEvents: Int, nowEpochMs: Long): Boolean {
            snapshotCalls.incrementAndGet()
            return d.saveSnapshot(id, snapshotJson, coveredEvents, nowEpochMs)
        }
    }

    private class Rig(quietMs: Long) {
        val store = FlakyStore(FakeProjectStore())
        val repo = ProjectRepository(store)
        val problems = CopyOnWriteArrayList<String>()
        val base = EditorState(Document(name = "T"))
        val id: String = runBlocking { repo.create("T", base.document) }
        val co: AutosaveCoordinator = AutosaveCoordinator.create(repo, id, base, quietMs) { problems.add(it) }

        suspend fun events(): Int = store.load(id)!!.events.size

        suspend fun snapshotSeq(): Int = store.load(id)!!.row.snapshotSeq

        suspend fun flush() {
            withTimeout(5_000) { co.flushAndAwait() }
        }
    }

    private fun addFrame(s: EditorState, name: String): EditorState {
        val (id, e) = s.newId()
        return e.execute(CreateNode(Frame(id, name, Rect(0f, 0f, 100f, 100f), Paint.Solid(ColorArgb.WHITE)), null))
    }

    private suspend fun waitUntil(cond: suspend () -> Boolean) {
        withTimeout(5_000) {
            while (!cond()) delay(5)
        }
    }

    @Test
    fun appendsOnlyNewEventsInOrderAndSnapshotsOnFlush() = runBlocking<Unit> {
        val r = Rig(60_000L)
        try {
            val s1 = addFrame(r.base, "A")
            r.co.submit(s1)
            r.flush()
            assertEquals(1, r.events())
            val s2 = s1.execute(MoveNode(s1.document.frames.first().id, 10f, 20f))
            r.co.submit(s2)
            r.flush()
            assertEquals(2, r.events())
            assertEquals(2, r.snapshotSeq())
            val loaded = r.repo.load(r.id) as LoadResult.Loaded
            assertEquals(LoadSource.REPLAY, loaded.source)
            assertEquals(s2.document, loaded.state.document)
            assertEquals(2, loaded.state.log.size)
            assertEquals(2, r.co.persistedCount)
        } finally {
            r.co.close()
        }
    }

    @Test
    fun changeWithSeveralCommandsIsAppendedTogether() = runBlocking<Unit> {
        val r = Rig(60_000L)
        try {
            val s = addFrame(addFrame(r.base, "A"), "B")
            r.co.submit(s)
            r.flush()
            assertEquals(2, r.events())
            assertEquals(1, r.store.appendCalls.get())
        } finally {
            r.co.close()
        }
    }

    @Test
    fun undoAndRedoAreLoggedAndHistorySurvivesReload() = runBlocking<Unit> {
        val r = Rig(60_000L)
        try {
            val s1 = addFrame(r.base, "A")
            val s2 = s1.execute(MoveNode(s1.document.frames.first().id, 10f, 20f))
            val s4 = s2.undo().redo()
            r.co.submit(s4)
            r.flush()
            assertEquals(4, r.events())
            val loaded = r.repo.load(r.id) as LoadResult.Loaded
            assertEquals(LoadSource.REPLAY, loaded.source)
            assertEquals(s4.document, loaded.state.document)
            assertTrue(loaded.state.canUndo)
            assertFalse(loaded.state.canRedo)
            assertEquals(4, loaded.state.log.size)
        } finally {
            r.co.close()
        }
    }

    @Test
    fun unchangedLogCausesNoStoreCalls() = runBlocking<Unit> {
        val r = Rig(60_000L)
        try {
            r.co.submit(r.base)
            r.flush()
            assertEquals(0, r.store.appendCalls.get())
            assertEquals(0, r.store.snapshotCalls.get())
            assertEquals(0, r.events())
        } finally {
            r.co.close()
        }
    }

    @Test
    fun snapshotIsSavedOnlyAfterQuietPeriod() = runBlocking<Unit> {
        val r = Rig(400L)
        try {
            r.co.submit(addFrame(r.base, "A"))
            waitUntil { r.events() == 1 }
            assertEquals(0, r.snapshotSeq())
            waitUntil { r.snapshotSeq() == 1 }
            assertTrue(r.problems.isEmpty())
        } finally {
            r.co.close()
        }
    }

    @Test
    fun storeFailureIsReportedAndNextSubmitRetriesFromPersistedPoint() = runBlocking<Unit> {
        val r = Rig(60_000L)
        try {
            r.store.failAppends = true
            val s1 = addFrame(r.base, "A")
            r.co.submit(s1)
            r.flush()
            assertEquals(0, r.events())
            assertFalse(r.problems.isEmpty())
            r.store.failAppends = false
            val s2 = addFrame(s1, "B")
            r.co.submit(s2)
            r.flush()
            assertEquals(2, r.events())
            assertEquals(2, r.snapshotSeq())
        } finally {
            r.co.close()
        }
    }

    @Test
    fun countMismatchStopsAutosave() = runBlocking<Unit> {
        val r = Rig(60_000L)
        try {
            r.store.appendBias = 5
            val s1 = addFrame(r.base, "A")
            r.co.submit(s1)
            r.flush()
            assertFalse(r.problems.isEmpty())
            r.store.appendBias = 0
            r.co.submit(addFrame(s1, "B"))
            r.flush()
            assertEquals(1, r.events())
        } finally {
            r.co.close()
        }
    }
}
