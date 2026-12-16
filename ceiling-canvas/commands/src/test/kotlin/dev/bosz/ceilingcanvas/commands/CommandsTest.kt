package dev.bosz.ceilingcanvas.commands

import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Dim
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TextNode
import dev.bosz.ceilingcanvas.model.TokenSet
import dev.bosz.ceilingcanvas.model.TokenValue
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

class CommandsTest {
    private fun expectFailure(block: () -> Unit) {
        try {
            block()
        } catch (e: IllegalArgumentException) {
            return
        }
        fail("Mong đợi IllegalArgumentException (ModelException)")
    }

    private fun sample(): EditorState {
        val tokens = TokenSet()
            .with("color.primary", TokenValue.ColorToken(ColorArgb.fromHex("#1E88E5")))
            .with("space.m", TokenValue.DimensionToken(16f))
        var s = EditorState(Document(name = "Mẫu", tokens = tokens))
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
        return s
    }

    @Test
    fun createThenInverseRestoresDocument() {
        val s0 = EditorState(Document(name = "x"))
        val (id, s1) = s0.newId()
        val applied = CreateNode(Frame(id, "F", Rect(0f, 0f, 10f, 10f), null), null).applyTo(s1.document)
        assertEquals(1, applied.document.frames.size)
        assertEquals(DeleteNode(id), applied.inverse)
        assertEquals(s1.document, applied.inverse.applyTo(applied.document).document)
    }

    @Test
    fun createUnderFrameAtIndexThenUndo() {
        val s = sample()
        val (id, s1) = s.newId()
        val s2 = s1.execute(CreateNode(RectNode(id, "đáy", Rect(0f, 0f, 1f, 1f)), NodeId("n1"), 0))
        assertEquals(id, (s2.document.find(NodeId("n1")) as Frame).children.first().id)
        assertEquals(s1.document, s2.undo().document)
    }

    @Test
    fun createRejectsInvalidRequests() {
        val d = sample().document
        val r = RectNode(NodeId("n9"), "x", Rect(0f, 0f, 1f, 1f))
        expectFailure { CreateNode(RectNode(NodeId("n2"), "trùng", Rect(0f, 0f, 1f, 1f)), NodeId("n1")).applyTo(d) }
        expectFailure { CreateNode(r, null).applyTo(d) }
        expectFailure { CreateNode(r, NodeId("n404")).applyTo(d) }
    }

    @Test
    fun moveRestoresExactBits() {
        val s = sample().execute(MoveNode(NodeId("n2"), 0.1f, 0.3f))
        val b = s.document.find(NodeId("n2"))!!.bounds
        assertEquals(0.1f, b.x, 0f)
        assertEquals(0.3f, b.y, 0f)
        assertEquals(200f, b.width, 0f)
        assertEquals(sample().document, s.undo().document)
    }

    @Test
    fun resizeAppliesAndRejectsInvalid() {
        val s = sample().execute(ResizeNode(NodeId("n2"), 50f, 60f))
        val b = s.document.find(NodeId("n2"))!!.bounds
        assertEquals(50f, b.width, 0f)
        assertEquals(60f, b.height, 0f)
        assertEquals(20.5f, b.x, 0f)
        assertEquals(sample().document, s.undo().document)
        expectFailure { ResizeNode(NodeId("n2"), -1f, 5f).applyTo(sample().document) }
        expectFailure { ResizeNode(NodeId("n404"), 1f, 1f).applyTo(sample().document) }
    }

    @Test
    fun setPaintOnEachNodeType() {
        var s = sample()
        s = s.execute(SetPaint(NodeId("n1"), Paint.Solid(ColorArgb.BLACK)))
        s = s.execute(SetPaint(NodeId("n2"), null))
        s = s.execute(SetPaint(NodeId("n3"), Paint.TokenRef("color.primary")))
        assertEquals(Paint.Solid(ColorArgb.BLACK), (s.document.find(NodeId("n1")) as Frame).fill)
        assertNull((s.document.find(NodeId("n2")) as RectNode).fill)
        assertEquals(Paint.TokenRef("color.primary"), (s.document.find(NodeId("n3")) as TextNode).color)
        assertEquals(sample().document, s.undo().undo().undo().document)
    }

    @Test
    fun setPaintRejectsInvalid() {
        val d = sample().document
        expectFailure { SetPaint(NodeId("n2"), Paint.TokenRef("color.missing")).applyTo(d) }
        expectFailure { SetPaint(NodeId("n2"), Paint.TokenRef("space.m")).applyTo(d) }
        expectFailure { SetPaint(NodeId("n3"), null).applyTo(d) }
        expectFailure { SetPaint(NodeId("n404"), Paint.Solid(ColorArgb.BLACK)).applyTo(d) }
    }

    @Test
    fun deleteLeafRestoresPosition() {
        val s = sample()
        val s1 = s.execute(DeleteNode(NodeId("n2")))
        assertNull(s1.document.find(NodeId("n2")))
        assertEquals(1, (s1.document.find(NodeId("n1")) as Frame).children.size)
        assertEquals(s.document, s1.undo().document)
    }

    @Test
    fun deleteFrameRestoresSubtree() {
        val s = sample()
        val s1 = s.execute(DeleteNode(NodeId("n1")))
        assertEquals(0, s1.document.frames.size)
        assertNull(s1.document.find(NodeId("n3")))
        assertEquals(s.document, s1.undo().document)
    }

    @Test
    fun undoRedoCycle() {
        val s0 = sample()
        val s1 = s0.execute(MoveNode(NodeId("n2"), 5f, 6f))
        assertTrue(s1.canUndo)
        assertFalse(s1.canRedo)
        val s2 = s1.undo()
        assertEquals(s0.document, s2.document)
        assertTrue(s2.canRedo)
        val s3 = s2.redo()
        assertEquals(s1.document, s3.document)
        assertFalse(s3.canRedo)
    }

    @Test
    fun newCommandClearsRedo() {
        val s1 = sample().execute(MoveNode(NodeId("n2"), 1f, 1f)).undo()
        assertTrue(s1.canRedo)
        val s2 = s1.execute(ResizeNode(NodeId("n2"), 9f, 9f))
        assertFalse(s2.canRedo)
        expectFailure { s2.redo() }
    }

    @Test
    fun failedCommandLeavesStateUnchanged() {
        val s = sample()
        expectFailure { s.execute(MoveNode(NodeId("n404"), 1f, 1f)) }
        assertEquals(sample(), s)
    }

    @Test
    fun undoRedoOnEmptyStateFail() {
        val e = EditorState(Document(name = "x"))
        expectFailure { e.undo() }
        expectFailure { e.redo() }
    }

    @Test
    fun replayIsDeterministic() {
        val doc0 = Document(
            name = "R",
            tokens = TokenSet().with("color.primary", TokenValue.ColorToken(ColorArgb.fromHex("#1E88E5"))),
        )
        var s = EditorState(doc0)
        val (a, sa) = s.newId()
        s = sa.execute(CreateNode(Frame(a, "F", Rect(0f, 0f, 100f, 100f), null), null))
        val (b, sb) = s.newId()
        s = sb.execute(CreateNode(RectNode(b, "R", Rect(1f, 2f, 3f, 4f), Paint.TokenRef("color.primary")), a))
        s = s.execute(MoveNode(b, 10f, 20f))
        s = s.undo()
        s = s.redo()
        s = s.execute(SetPaint(b, null))
        s = s.execute(DeleteNode(b))
        s = s.undo()
        val r = EditorState.replay(doc0, s.log)
        assertEquals(s.document, r.document)
        assertEquals(s.undoStack, r.undoStack)
        assertEquals(s.redoStack, r.redoStack)
        assertEquals(s.log, r.log)
    }
}
