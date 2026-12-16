package dev.bosz.ceilingcanvas.storage

import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.DeleteNode
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.commands.LogEvent
import dev.bosz.ceilingcanvas.commands.MoveNode
import dev.bosz.ceilingcanvas.commands.ResizeNode
import dev.bosz.ceilingcanvas.commands.SetPaint
import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Dim
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.DocumentJson
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TextNode
import dev.bosz.ceilingcanvas.model.TokenSet
import dev.bosz.ceilingcanvas.model.TokenValue
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ProjectRepositoryTest {
    private class Ticker {
        var now = 1000L

        fun next(): Long {
            now += 1000L
            return now
        }
    }

    private fun newRepo(store: FakeProjectStore, threshold: Int = 1000): ProjectRepository {
        val ticker = Ticker()
        var n = 0
        return ProjectRepository(store, { ticker.next() }, { n += 1; "p$n" }, threshold)
    }

    private fun initial(): Document {
        val tokens = TokenSet()
            .with("color.primary", TokenValue.ColorToken(ColorArgb.fromHex("#1E88E5")))
            .with("space.m", TokenValue.DimensionToken(16f))
        return Document(name = "Mẫu", tokens = tokens)
    }

    private fun session(): EditorState {
        var s = EditorState(initial())
        val (f, s1) = s.newId()
        s = s1.execute(CreateNode(Frame(f, "Màn hình", Rect(0f, 0f, 394f, 853f), Paint.Solid(ColorArgb.WHITE)), null))
        val (r, s2) = s.newId()
        s = s2.execute(
            CreateNode(RectNode(r, "Nút", Rect(20.5f, 40f, 200f, 100f), Paint.TokenRef("color.primary"), Dim.Ref("space.m")), f),
        )
        val (t, s3) = s.newId()
        s = s3.execute(
            CreateNode(TextNode(t, "Tiêu đề", Rect(24f, 48f, 120f, 24f), "Xin chào", Paint.Solid(ColorArgb.BLACK), Dim.Fixed(18f)), f),
        )
        s = s.execute(MoveNode(r, 30.25f, 60f))
        s = s.execute(ResizeNode(r, 180f, 90f))
        s = s.execute(SetPaint(t, Paint.TokenRef("color.primary")))
        s = s.undo()
        s = s.redo()
        s = s.execute(SetPaint(r, null))
        s = s.execute(DeleteNode(t))
        s = s.undo()
        return s
    }

    private fun loaded(result: LoadResult): LoadResult.Loaded =
        result as? LoadResult.Loaded ?: throw AssertionError("Mong đợi Loaded, nhận $result")

    private fun enc(d: Document): String = DocumentJson.encode(d)

    @Test
    fun createThenLoadReturnsBaseState() = runBlocking<Unit> {
        val repo = newRepo(FakeProjectStore())
        val id = repo.create("Mẫu", initial())
        val l = loaded(repo.load(id))
        assertEquals(LoadSource.REPLAY, l.source)
        assertNull(l.note)
        assertEquals(enc(initial()), enc(l.state.document))
        assertTrue(l.state.log.isEmpty())
        assertFalse(l.state.canUndo)
    }

    @Test
    fun appendThenLoadReplaysToSameDocumentAndKeepsHistory() = runBlocking<Unit> {
        val s = session()
        val repo = newRepo(FakeProjectStore())
        val id = repo.create("Mẫu", initial())
        val appended = repo.append(id, s.log)
        assertEquals(s.log.size, appended.eventCount)
        assertFalse(appended.needsCompaction)
        assertTrue(repo.saveSnapshot(id, s.document, s.log.size))
        val l = loaded(repo.load(id))
        assertEquals(LoadSource.REPLAY, l.source)
        assertNull(l.note)
        assertEquals(enc(s.document), enc(l.state.document))
        assertEquals(s.undoStack.size, l.state.undoStack.size)
        assertEquals(s.redoStack.size, l.state.redoStack.size)
        assertEquals(s.log, l.state.log)
    }

    @Test
    fun loadWithoutSnapshotStillReplaysTheLog() = runBlocking<Unit> {
        val s = session()
        val repo = newRepo(FakeProjectStore())
        val id = repo.create("Mẫu", initial())
        repo.append(id, s.log)
        val l = loaded(repo.load(id))
        assertEquals(LoadSource.REPLAY, l.source)
        assertEquals(enc(s.document), enc(l.state.document))
    }

    @Test
    fun snapshotMismatchFallsBackToSnapshot() = runBlocking<Unit> {
        val s = session()
        val repo = newRepo(FakeProjectStore())
        val id = repo.create("Mẫu", initial())
        repo.append(id, s.log)
        repo.saveSnapshot(id, initial(), s.log.size)
        val l = loaded(repo.load(id))
        assertEquals(LoadSource.SNAPSHOT_FALLBACK, l.source)
        assertNotNull(l.note)
        assertEquals(enc(initial()), enc(l.state.document))
        assertTrue(l.state.log.isEmpty())
    }

    @Test
    fun corruptEventFallsBackToSnapshot() = runBlocking<Unit> {
        val s = session()
        val store = FakeProjectStore()
        val repo = newRepo(store)
        val id = repo.create("Mẫu", initial())
        repo.append(id, s.log)
        repo.saveSnapshot(id, s.document, s.log.size)
        store.events.getValue(id)[2] = """{"e":"explode"}"""
        val l = loaded(repo.load(id))
        assertEquals(LoadSource.SNAPSHOT_FALLBACK, l.source)
        assertNotNull(l.note)
        assertEquals(enc(s.document), enc(l.state.document))
        assertFalse(l.state.canUndo)
    }

    @Test
    fun unsupportedDocumentSchemaIsUnreadable() = runBlocking<Unit> {
        val store = FakeProjectStore()
        val repo = newRepo(store)
        val id = repo.create("Mẫu", initial())
        store.rows[id] = store.rows.getValue(id).copy(docSchema = 99)
        assertTrue(repo.load(id) is LoadResult.Unreadable)
    }

    @Test
    fun unsupportedLogSchemaFallsBackToSnapshot() = runBlocking<Unit> {
        val store = FakeProjectStore()
        val repo = newRepo(store)
        val id = repo.create("Mẫu", initial())
        store.rows[id] = store.rows.getValue(id).copy(logSchema = 99)
        val l = loaded(repo.load(id))
        assertEquals(LoadSource.SNAPSHOT_FALLBACK, l.source)
        assertTrue(l.note!!.contains("99"))
        assertEquals(enc(initial()), enc(l.state.document))
    }

    @Test
    fun brokenBaseAndSnapshotIsUnreadable() = runBlocking<Unit> {
        val store = FakeProjectStore()
        val repo = newRepo(store)
        val id = repo.create("Mẫu", initial())
        store.rows[id] = store.rows.getValue(id).copy(baseJson = "{", snapshotJson = "{")
        assertTrue(repo.load(id) is LoadResult.Unreadable)
    }

    @Test
    fun appendReportsCompactionNeedAboveThreshold() = runBlocking<Unit> {
        val s = session()
        val repo = newRepo(FakeProjectStore(), threshold = 3)
        val id = repo.create("Mẫu", initial())
        val first = repo.append(id, s.log.take(3))
        assertEquals(3, first.eventCount)
        assertFalse(first.needsCompaction)
        val second = repo.append(id, s.log.drop(3).take(1))
        assertEquals(4, second.eventCount)
        assertTrue(second.needsCompaction)
    }

    @Test
    fun compactReplacesBaseAndClearsEvents() = runBlocking<Unit> {
        val s = session()
        val store = FakeProjectStore()
        val repo = newRepo(store)
        val id = repo.create("Mẫu", initial())
        repo.append(id, s.log)
        assertTrue(repo.compact(id, s.document))
        assertTrue(store.events.getValue(id).isEmpty())
        val row = store.rows.getValue(id)
        assertEquals(0, row.snapshotSeq)
        assertEquals(enc(s.document), row.baseJson)
        val l = loaded(repo.load(id))
        assertEquals(LoadSource.REPLAY, l.source)
        assertEquals(enc(s.document), enc(l.state.document))
        assertTrue(l.state.log.isEmpty())
        assertFalse(l.state.canUndo)
        val frameId = s.document.frames.first().id
        val next = repo.append(id, listOf(LogEvent.Executed(MoveNode(frameId, 5f, 6f))))
        assertEquals(1, next.eventCount)
        val after = loaded(repo.load(id))
        assertEquals(1, after.state.log.size)
        assertTrue(after.state.document.find(frameId)!!.bounds.x == 5f)
    }

    @Test
    fun twoAppendsKeepTheLogContiguous() = runBlocking<Unit> {
        val s = session()
        val repo = newRepo(FakeProjectStore())
        val id = repo.create("Mẫu", initial())
        assertEquals(3, repo.append(id, s.log.take(3)).eventCount)
        assertEquals(s.log.size, repo.append(id, s.log.drop(3)).eventCount)
        val l = loaded(repo.load(id))
        assertEquals(s.log, l.state.log)
        assertEquals(enc(s.document), enc(l.state.document))
    }

    @Test
    fun deleteRemovesProjectAndEvents() = runBlocking<Unit> {
        val s = session()
        val store = FakeProjectStore()
        val repo = newRepo(store)
        val id = repo.create("Mẫu", initial())
        repo.append(id, s.log)
        assertTrue(repo.delete(id))
        assertTrue(store.rows.isEmpty())
        assertTrue(store.events.isEmpty())
        assertEquals(LoadResult.NotFound, repo.load(id))
        assertFalse(repo.delete(id))
    }

    @Test
    fun summariesAreSortedByUpdatedDescending() = runBlocking<Unit> {
        val repo = newRepo(FakeProjectStore())
        val a = repo.create("A", initial())
        val b = repo.create("B", initial())
        val c = repo.create("C", initial())
        assertEquals(listOf(c, b, a), repo.summaries().map { it.id })
        assertTrue(repo.rename(a, "A2"))
        assertEquals(listOf(a, c, b), repo.summaries().map { it.id })
        assertEquals("A2", repo.summaries().first().name)
    }

    @Test
    fun operationsOnMissingProjectAreReported() = runBlocking<Unit> {
        val repo = newRepo(FakeProjectStore())
        assertFalse(repo.rename("zzz", "x"))
        assertFalse(repo.saveSnapshot("zzz", initial(), 0))
        assertFalse(repo.compact("zzz", initial()))
        val failed = runCatching { repo.append("zzz", emptyList()) }.exceptionOrNull()
        assertTrue(failed is IllegalStateException)
    }

    @Test
    fun createWithExistingIdFailsAndKeepsFirst() = runBlocking<Unit> {
        val store = FakeProjectStore()
        val repo = ProjectRepository(store, { 1L }, { "same" })
        repo.create("Một", initial())
        val failed = runCatching { repo.create("Hai", initial()) }.exceptionOrNull()
        assertTrue(failed is IllegalStateException)
        assertEquals(1, repo.summaries().size)
        assertEquals("Một", repo.summaries().first().name)
    }

    @Test
    fun loadMissingProjectReturnsNotFound() = runBlocking<Unit> {
        val repo = newRepo(FakeProjectStore())
        assertEquals(LoadResult.NotFound, repo.load("khong-co"))
    }
}
