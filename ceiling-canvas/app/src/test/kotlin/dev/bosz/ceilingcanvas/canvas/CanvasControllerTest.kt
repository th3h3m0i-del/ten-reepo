package dev.bosz.ceilingcanvas.canvas

import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.render.Viewport
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class CanvasControllerTest {
    private val n1 = NodeId("n1")
    private val n2 = NodeId("n2")
    private val n4 = NodeId("n4")

    @Test
    fun initialStateHasDemoDocumentAndCleanHistory() {
        val s = CanvasController.initial()
        assertEquals(1, s.document.frames.size)
        assertEquals(3, s.document.allNodes().size)
        assertFalse(s.editor.canUndo)
        assertFalse(s.editor.canRedo)
        assertNull(s.selection)
        assertNull(s.drag)
        assertTrue(s.document.validate().isEmpty())
    }

    @Test
    fun tapSelectsTopmostAndTapOutsideClears() {
        var s = CanvasController.initial()
        s = CanvasController.tap(s, 60f, 80f)
        assertEquals(n2, s.selection)
        s = CanvasController.tap(s, 30f, 30f)
        assertEquals(n1, s.selection)
        s = CanvasController.tap(s, 500f, 900f)
        assertNull(s.selection)
    }

    @Test
    fun panMovesViewportOnly() {
        val s0 = CanvasController.initial()
        val s1 = CanvasController.pan(s0, 10f, -5f)
        assertEquals(Viewport(1f, 10f, -5f), s1.viewport)
        assertEquals(s0.document, s1.document)
    }

    @Test
    fun zoomKeepsFocalPointAndAppliesPan() {
        val s0 = CanvasController.initial()
        val s1 = CanvasController.zoom(s0, 2f, 100f, 100f, 7f, 0f)
        assertEquals(2f, s1.viewport.scale, 1e-4f)
        assertEquals(107f, s1.viewport.worldToScreenX(100f), 1e-3f)
        assertEquals(100f, s1.viewport.worldToScreenY(100f), 1e-3f)
    }

    @Test
    fun dragStartOnSelectedNodeIsNodeMode() {
        var s = CanvasController.tap(CanvasController.initial(), 60f, 80f)
        s = CanvasController.dragStart(s, 60f, 80f)
        assertEquals(DragMode.NODE, s.drag?.mode)
        assertEquals(n2, s.drag?.id)
    }

    @Test
    fun dragStartOutsideSelectionPansCanvas() {
        var s = CanvasController.tap(CanvasController.initial(), 60f, 80f)
        val doc = s.document
        s = CanvasController.dragStart(s, 300f, 500f)
        assertEquals(DragMode.PAN, s.drag?.mode)
        s = CanvasController.dragBy(s, 10f, 20f)
        assertEquals(Viewport(1f, 10f, 20f), s.viewport)
        assertEquals(doc, s.document)
        assertNull(s.previewOffset)
    }

    @Test
    fun dragNodeCommitsSingleMoveWithScale() {
        var s = CanvasController.initial().copy(viewport = Viewport(2f, 0f, 0f))
        s = CanvasController.tap(s, 100f, 150f)
        assertEquals(n2, s.selection)
        s = CanvasController.dragStart(s, 100f, 150f)
        s = CanvasController.dragBy(s, 40f, 20f)
        assertEquals(20f to 10f, s.previewOffset)
        s = CanvasController.dragEnd(s)
        val b = s.document.find(n2)!!.bounds
        assertEquals(44f, b.x, 0f)
        assertEquals(58f, b.y, 0f)
        assertEquals(1, s.editor.undoStack.size)
        assertNull(s.drag)
        s = CanvasController.undo(s)
        assertEquals(24f, s.document.find(n2)!!.bounds.x, 0f)
    }

    @Test
    fun partialDragStepsAccumulateIntoOneCommand() {
        var s = CanvasController.tap(CanvasController.initial(), 60f, 80f)
        s = CanvasController.dragStart(s, 60f, 80f)
        s = CanvasController.dragBy(s, 10f, 0f)
        s = CanvasController.dragBy(s, 10f, 0f)
        s = CanvasController.dragEnd(s)
        assertEquals(44f, s.document.find(n2)!!.bounds.x, 0f)
        assertEquals(1, s.editor.undoStack.size)
    }

    @Test
    fun zeroDeltaDragEmitsNoCommand() {
        var s = CanvasController.tap(CanvasController.initial(), 60f, 80f)
        s = CanvasController.dragStart(s, 60f, 80f)
        s = CanvasController.dragEnd(s)
        assertFalse(s.editor.canUndo)
        s = CanvasController.dragStart(s, 60f, 80f)
        s = CanvasController.dragBy(s, 5f, 0f)
        s = CanvasController.dragBy(s, -5f, 0f)
        s = CanvasController.dragEnd(s)
        assertFalse(s.editor.canUndo)
    }

    @Test
    fun dragCancelDiscardsPreview() {
        var s = CanvasController.tap(CanvasController.initial(), 60f, 80f)
        val before = s.document
        s = CanvasController.dragStart(s, 60f, 80f)
        s = CanvasController.dragBy(s, 30f, 30f)
        assertNotNull(s.previewOffset)
        s = CanvasController.dragCancel(s)
        assertNull(s.drag)
        assertEquals(before, s.document)
        assertFalse(s.editor.canUndo)
    }

    @Test
    fun addRectCreatesSelectedNodeAndSupportsUndoRedo() {
        val s0 = CanvasController.initial()
        val s1 = CanvasController.addRect(s0)
        assertEquals(4, s1.document.allNodes().size)
        assertEquals(n4, s1.selection)
        assertTrue(s1.document.find(n4) is RectNode)
        assertTrue(s1.editor.canUndo)
        val s2 = CanvasController.undo(s1)
        assertEquals(3, s2.document.allNodes().size)
        assertNull(s2.selection)
        val s3 = CanvasController.redo(s2)
        assertNotNull(s3.document.find(n4))
    }

    @Test
    fun successiveAddedRectsAreOffsetAndNamed() {
        var s = CanvasController.addRect(CanvasController.initial())
        val first = s.document.find(n4)!!
        s = CanvasController.addRect(s)
        val second = s.document.find(NodeId("n5"))!!
        assertEquals("Hình 3", first.name)
        assertEquals("Hình 4", second.name)
        assertTrue(second.bounds.x > first.bounds.x)
        assertTrue(s.document.validate().isEmpty())
    }

    @Test
    fun undoRedoWithoutHistoryReturnSameState() {
        val s = CanvasController.initial()
        assertEquals(s, CanvasController.undo(s))
        assertEquals(s, CanvasController.redo(s))
    }
}
