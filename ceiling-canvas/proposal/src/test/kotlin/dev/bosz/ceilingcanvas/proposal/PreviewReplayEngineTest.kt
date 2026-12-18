package dev.bosz.ceilingcanvas.proposal

import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.commands.HistoryEntry
import dev.bosz.ceilingcanvas.commands.LogEvent
import dev.bosz.ceilingcanvas.commands.MoveNode
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class PreviewReplayEngineTest {
    private fun baseState(): EditorState {
        val child = RectNode(
            id = NodeId("n2"),
            name = "Existing",
            bounds = Rect(1f, 2f, 30f, 40f),
        )
        val root = Frame(
            id = NodeId("n1"),
            name = "Root",
            bounds = Rect(0f, 0f, 100f, 100f),
            children = listOf(child),
        )
        return EditorState(
            Document("Replay test", listOf(root), nextSeq = 3L),
        )
    }

    private fun preview(
        base: EditorState,
        commands: List<dev.bosz.ceilingcanvas.commands.Command>,
        candidate: EditorState,
    ): Preview = PreviewEngine.create(
        ValidationResult.Validated(
            projectId = "project-A",
            baseState = base,
            candidateState = candidate,
            commands = commands,
            aliases = emptyMap(),
        ),
    ).preview

    @Test
    fun replaysCreateWithAllocatedIdThenSubsequentCommand() {
        val base = baseState()
        val create = CreateNode(
            node = RectNode(
                id = NodeId("n3"),
                name = "New rect",
                bounds = Rect(5f, 6f, 20f, 30f),
            ),
            parent = NodeId("n1"),
        )
        val (allocatedId, allocatedState) = base.newId()
        assertEquals(NodeId("n3"), allocatedId)

        val afterCreate = allocatedState.execute(create)
        val move = MoveNode(NodeId("n3"), 15f, 16f)
        val candidate = afterCreate.execute(move)

        val result = PreviewReplayEngine.replay(
            preview(base, listOf(create, move), candidate),
        )

        assertTrue(result is PreviewReplayResult.Replayed)
        assertEquals(candidate, (result as PreviewReplayResult.Replayed).state)
        assertEquals(baseState(), base)
    }

    @Test
    fun rejectsCreateNodeWhenCommandIdDiffersFromAllocatedId() {
        val base = baseState()
        val command = CreateNode(
            node = RectNode(
                id = NodeId("n99"),
                name = "Wrong ID",
                bounds = Rect(0f, 0f, 10f, 10f),
            ),
            parent = NodeId("n1"),
        )

        val result = PreviewReplayEngine.replay(
            preview(base, listOf(command), base),
        )

        assertTrue(result is PreviewReplayResult.Rejected)
        val rejected = result as PreviewReplayResult.Rejected
        assertEquals(0, rejected.commandIndex)
        assertEquals(
            PreviewReplayResult.Reason.CREATE_ID_MISMATCH,
            rejected.reason,
        )
        assertEquals(baseState(), base)
    }

    @Test
    fun commandFailureMidPlanRejectsWithoutChangingBaseState() {
        val base = baseState()
        val commands = listOf(
            MoveNode(NodeId("n2"), 10f, 11f),
            MoveNode(NodeId("n404"), 20f, 21f),
        )

        val result = PreviewReplayEngine.replay(
            preview(base, commands, base),
        )

        assertTrue(result is PreviewReplayResult.Rejected)
        val rejected = result as PreviewReplayResult.Rejected
        assertEquals(1, rejected.commandIndex)
        assertEquals(
            PreviewReplayResult.Reason.COMMAND_FAILED,
            rejected.reason,
        )
        assertEquals(baseState(), base)
    }

    @Test
    fun candidateComparisonCoversDocumentUndoRedoAndLog() {
        val base = baseState()
        val command = MoveNode(NodeId("n2"), 8f, 9f)
        val actual = base.execute(command)
        val history = HistoryEntry(
            command = command,
            inverse = MoveNode(NodeId("n2"), 1f, 2f),
        )

        val mismatches = listOf(
            actual.copy(document = actual.document.copy(name = "Different")),
            actual.copy(undoStack = emptyList()),
            actual.copy(redoStack = listOf(history)),
            actual.copy(log = emptyList()),
        )

        mismatches.forEach { wrongCandidate ->
            val result = PreviewReplayEngine.replay(
                preview(base, listOf(command), wrongCandidate),
            )
            assertTrue(result is PreviewReplayResult.Rejected)
            assertEquals(
                PreviewReplayResult.Reason.CANDIDATE_MISMATCH,
                (result as PreviewReplayResult.Rejected).reason,
            )
        }
    }

    @Test
    fun replayPreservesUndoRedoAndLogSemantics() {
        val base = baseState()
        val prior = MoveNode(NodeId("n2"), 3f, 4f)
        val inverse = MoveNode(NodeId("n2"), 1f, 2f)
        val withHistory = base.copy(
            undoStack = listOf(HistoryEntry(prior, inverse)),
            redoStack = listOf(HistoryEntry(prior, inverse)),
            log = listOf(LogEvent.Undone),
        )
        val command = MoveNode(NodeId("n2"), 25f, 26f)
        val candidate = withHistory.execute(command)

        val result = PreviewReplayEngine.replay(
            preview(withHistory, listOf(command), candidate),
        )

        assertTrue(result is PreviewReplayResult.Replayed)
        val replayed = (result as PreviewReplayResult.Replayed).state
        assertEquals(candidate, replayed)
        assertTrue(replayed.redoStack.isEmpty())
        assertEquals(2, replayed.undoStack.size)
        assertEquals(2, replayed.log.size)
        assertEquals(LogEvent.Undone, replayed.log.first())
        assertEquals(LogEvent.Executed(command), replayed.log.last())
        assertEquals(baseState(), base)
    }
}
