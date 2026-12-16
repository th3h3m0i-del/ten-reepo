package dev.bosz.ceilingcanvas.storage

import dev.bosz.ceilingcanvas.commands.CommandJson
import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.commands.LogEvent
import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.DocumentJson
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ProjectOpenerTest {
    private fun demo(): Document = Document(name = "Mẫu")

    private fun addFrame(s: EditorState): EditorState {
        val (id, e) = s.newId()
        return e.execute(CreateNode(Frame(id, "F", Rect(0f, 0f, 100f, 100f), Paint.Solid(ColorArgb.WHITE)), null))
    }

    @Test
    fun emptyStoreCreatesDemoProject() = runBlocking<Unit> {
        val repo = ProjectRepository(FakeProjectStore())
        val o = ProjectOpener.openOrCreate(repo, { demo() })
        assertEquals(demo(), o.state.document)
        assertTrue(o.state.log.isEmpty())
        assertNull(o.note)
        assertEquals(1, repo.summaries().size)
        val loaded = repo.load(o.id) as LoadResult.Loaded
        assertEquals(LoadSource.REPLAY, loaded.source)
        assertEquals(demo(), loaded.state.document)
    }

    @Test
    fun reopenKeepsLogAndUndoHistory() = runBlocking<Unit> {
        val repo = ProjectRepository(FakeProjectStore())
        val first = ProjectOpener.openOrCreate(repo, { demo() })
        val s1 = addFrame(first.state)
        repo.append(first.id, s1.log)
        val s2 = s1.undo()
        repo.append(first.id, listOf(LogEvent.Undone))
        val second = ProjectOpener.openOrCreate(repo, { demo() })
        assertEquals(first.id, second.id)
        assertEquals(2, second.state.log.size)
        assertTrue(second.state.canRedo)
        assertEquals(s2.document, second.state.document)
        assertEquals(1, repo.summaries().size)
    }

    @Test
    fun snapshotFallbackIsRebasedAndOldEventsAreCleared() = runBlocking<Unit> {
        val store = FakeProjectStore()
        val repo = ProjectRepository(store)
        val first = ProjectOpener.openOrCreate(repo, { demo() })
        repo.append(first.id, addFrame(first.state).log)
        val other = Document(name = "Khác")
        store.saveSnapshot(first.id, DocumentJson.encode(other), 1, 5L)
        val o = ProjectOpener.openOrCreate(repo, { demo() })
        assertEquals(first.id, o.id)
        assertEquals(other, o.state.document)
        assertTrue(o.state.log.isEmpty())
        assertNotNull(o.note)
        assertEquals(0, store.load(first.id)!!.events.size)
        val loaded = repo.load(first.id) as LoadResult.Loaded
        assertEquals(LoadSource.REPLAY, loaded.source)
    }

    @Test
    fun overThresholdIsCompactedOnOpen() = runBlocking<Unit> {
        val store = FakeProjectStore()
        val repo = ProjectRepository(store)
        val first = ProjectOpener.openOrCreate(repo, { demo() })
        var s = first.state
        repeat(3) { s = addFrame(s) }
        repo.append(first.id, s.log)
        val o = ProjectOpener.openOrCreate(repo, { demo() }, 2)
        assertEquals(first.id, o.id)
        assertEquals(s.document, o.state.document)
        assertTrue(o.state.log.isEmpty())
        assertNotNull(o.note)
        assertEquals(0, store.load(first.id)!!.events.size)
    }

    @Test
    fun unreadableProjectIsKeptAndNewOneIsCreatedOnce() = runBlocking<Unit> {
        val store = FakeProjectStore()
        val repo = ProjectRepository(store)
        store.create(ProjectRow("old", "Cũ", 1L, 1L, -1, CommandJson.SCHEMA_VERSION, "{}", "{}", 0))
        val o = ProjectOpener.openOrCreate(repo, { demo() })
        assertNotEquals("old", o.id)
        assertNotNull(o.note)
        assertEquals(2, repo.summaries().size)
        assertNotNull(store.load("old"))
        val again = ProjectOpener.openOrCreate(repo, { demo() })
        assertEquals(o.id, again.id)
        assertEquals(2, repo.summaries().size)
    }
}
