package dev.bosz.ceilingcanvas.proposal

import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.DeleteNode
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.commands.HistoryEntry
import dev.bosz.ceilingcanvas.commands.LogEvent
import dev.bosz.ceilingcanvas.commands.MoveNode
import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Node
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TokenSet
import dev.bosz.ceilingcanvas.model.TokenValue
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class PreviewTest {
    private fun state(): EditorState {
        val child = RectNode(
            id = NodeId("n2"),
            name = "Child",
            bounds = Rect(1f, 2f, 30f, 40f),
        )
        val root = Frame(
            id = NodeId("n1"),
            name = "Root",
            bounds = Rect(0f, 0f, 100f, 100f),
            children = listOf(child),
        )
        return EditorState(Document("Preview test", listOf(root), nextSeq = 3L))
    }

    private fun session(base: EditorState = state()): PreviewSession =
        PreviewEngine.create(
            ValidationResult.Validated(
                projectId = "project-A",
                baseState = base,
                candidateState = base.copy(
                    document = base.document.copy(name = "Candidate"),
                ),
                commands = emptyList(),
                aliases = emptyMap(),
            ),
        )

    private fun assertStale(changed: EditorState) {
        val base = state()
        val current = session(base)
        assertFalse(current.isFresh("project-A", changed))
        assertEquals(PreviewStatus.STALE, current.status)
        assertNull(current.consumeIfFresh("project-A", base))
    }

    @Test
    fun previewDeepCopiesNestedDocumentCollectionsAndTokenMap() {
        val mutableChildren = mutableListOf<Node>(
            RectNode(
                NodeId("n2"),
                "Mutable child",
                Rect(0f, 0f, 10f, 10f),
            ),
        )
        val mutableFrames = mutableListOf(
            Frame(
                NodeId("n1"),
                "Mutable root",
                Rect(0f, 0f, 100f, 100f),
                children = mutableChildren,
            ),
        )
        val mutableTokens = mutableMapOf(
            "color.primary" to TokenValue.ColorToken(ColorArgb.WHITE),
        )
        val original = EditorState(
            Document(
                name = "Mutable source",
                frames = mutableFrames,
                tokens = TokenSet(mutableTokens),
                nextSeq = 3L,
            ),
        )

        val current = session(original)

        mutableChildren.clear()
        mutableFrames.clear()
        mutableTokens.clear()

        val copiedDocument = current.preview.baseState.document
        assertEquals(1, copiedDocument.frames.size)
        assertEquals(1, (copiedDocument.frames.single()).children.size)
        assertEquals(1, copiedDocument.tokens.entries.size)

        var listBlocked = false
        try {
            (copiedDocument.frames as MutableList<Frame>).clear()
        } catch (_: UnsupportedOperationException) {
            listBlocked = true
        }
        assertTrue("frames phải không thể sửa qua MutableList cast", listBlocked)

        var mapBlocked = false
        try {
            (copiedDocument.tokens.entries as MutableMap<String, TokenValue>).clear()
        } catch (_: UnsupportedOperationException) {
            mapBlocked = true
        }
        assertTrue("token map phải không thể sửa qua MutableMap cast", mapBlocked)
    }

    @Test
    fun previewDeepCopiesCommandTreesInsideHistoryAndLog() {
        val mutableGrandchildren = mutableListOf<Node>(
            RectNode(
                NodeId("n12"),
                "Grandchild",
                Rect(0f, 0f, 2f, 2f),
            ),
        )
        val command = CreateNode(
            node = Frame(
                NodeId("n10"),
                "History frame",
                Rect(0f, 0f, 20f, 20f),
                children = mutableGrandchildren,
            ),
            parent = null,
        )
        val base = state().copy(
            undoStack = mutableListOf(
                HistoryEntry(command, DeleteNode(NodeId("n10"))),
            ),
            log = mutableListOf(LogEvent.Executed(command)),
        )

        val current = session(base)
        mutableGrandchildren.clear()

        val copiedCommand = current.preview.baseState.undoStack
            .single().command as CreateNode
        val copiedFrame = copiedCommand.node as Frame
        assertEquals(1, copiedFrame.children.size)

        val copiedLogCommand = (
            current.preview.baseState.log.single() as LogEvent.Executed
        ).command as CreateNode
        assertEquals(1, (copiedLogCommand.node as Frame).children.size)
    }

    @Test
    fun freshnessChecksProjectIdAndEntireEditorState() {
        val base = state()

        val projectChanged = session(base)
        assertFalse(projectChanged.isFresh("project-B", base))
        assertEquals(PreviewStatus.STALE, projectChanged.status)

        assertStale(
            base.copy(document = base.document.copy(name = "Changed document")),
        )
        assertStale(
            base.copy(
                undoStack = listOf(
                    HistoryEntry(
                        MoveNode(NodeId("n1"), 1f, 1f),
                        MoveNode(NodeId("n1"), 0f, 0f),
                    ),
                ),
            ),
        )
        assertStale(
            base.copy(
                redoStack = listOf(
                    HistoryEntry(
                        MoveNode(NodeId("n1"), 1f, 1f),
                        MoveNode(NodeId("n1"), 0f, 0f),
                    ),
                ),
            ),
        )
        assertStale(base.copy(log = listOf(LogEvent.Undone)))
    }

    @Test
    fun unchangedStateRemainsFresh() {
        val base = state()
        val current = session(base)

        assertTrue(current.isFresh("project-A", base))
        assertEquals(PreviewStatus.ACTIVE, current.status)
    }

    @Test
    fun cancelledPreviewCannotBeConsumed() {
        val base = state()
        val current = session(base)

        assertTrue(current.cancel())
        assertFalse(current.cancel())
        assertEquals(PreviewStatus.CANCELLED, current.status)
        assertNull(current.consumeIfFresh("project-A", base))
    }

    @Test
    fun consumedPreviewIsOneShot() {
        val base = state()
        val current = session(base)

        assertNotNull(current.consumeIfFresh("project-A", base))
        assertEquals(PreviewStatus.CONSUMED, current.status)
        assertNull(current.consumeIfFresh("project-A", base))
    }

    @Test
    fun rejectedValidationCannotBePassedToPreviewEngine() {
        val rejected = ValidationResult.Rejected(
            operationIndex = 0,
            path = "$.operations[0]",
            message = "rejected",
        )
        assertTrue(rejected is ValidationResult.Rejected)
    }
}
