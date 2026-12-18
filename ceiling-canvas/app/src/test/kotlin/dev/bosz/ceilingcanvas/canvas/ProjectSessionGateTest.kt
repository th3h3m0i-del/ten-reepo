package dev.bosz.ceilingcanvas.canvas

import dev.bosz.ceilingcanvas.commands.DeleteNode
import dev.bosz.ceilingcanvas.commands.MoveNode
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.proposal.PreviewEngine
import dev.bosz.ceilingcanvas.proposal.PreviewReplayEngine
import dev.bosz.ceilingcanvas.proposal.PreviewReplayResult
import dev.bosz.ceilingcanvas.proposal.PreviewStatus
import dev.bosz.ceilingcanvas.proposal.ValidationResult
import dev.bosz.ceilingcanvas.render.Viewport
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicInteger

class ProjectSessionGateTest {
    private data class Fixture(
        val base: CanvasUiState,
        val session: dev.bosz.ceilingcanvas.proposal.PreviewSession,
        val candidate: dev.bosz.ceilingcanvas.commands.EditorState,
    )

    private fun fixture(projectId: String = "project-A"): Fixture {
        val base = CanvasController.initial()
        val editor = base.editor
        val node = editor.document.frames.first().children.first()
        val command = MoveNode(node.id, node.bounds.x + 12f, node.bounds.y + 8f)
        val candidate = editor.execute(command)
        val session = PreviewEngine.create(
            ValidationResult.Validated(
                projectId = projectId,
                baseState = editor,
                candidateState = candidate,
                commands = listOf(command),
                aliases = emptyMap(),
            ),
        )
        return Fixture(base, session, candidate)
    }

    private fun replay(f: Fixture) =
        PreviewReplayEngine.replay(f.session.preview).also {
            assertTrue(it is PreviewReplayResult.Replayed)
        } as PreviewReplayResult.Replayed

    @Test
    fun staleUpdateFromOldProjectCannotPublishAfterSwitch() {
        val gate = ProjectSessionGate()
        val old = CanvasController.initial()
        gate.initialize("project-A", old) {}
        assertTrue(gate.beginSwitch())
        val newState = CanvasController.addRect(CanvasController.initial())
        gate.finishSwitch("project-B", newState) {}

        var publishes = 0
        val accepted = gate.update(
            "project-A",
            old,
            CanvasController.addRect(old),
        ) { publishes++ }

        assertFalse(accepted)
        assertEquals(0, publishes)
    }

    @Test
    fun staleStateWithinSameProjectCannotPublish() {
        val gate = ProjectSessionGate()
        val base = CanvasController.initial()
        gate.initialize("project-A", base) {}
        val changed = CanvasController.pan(base, 10f, 0f)
        assertTrue(gate.update("project-A", base, changed) {})
        var publishes = 0
        assertFalse(gate.update("project-A", base, CanvasController.addRect(base)) { publishes++ })
        assertEquals(0, publishes)
    }

    @Test
    fun switchGateRejectsUpdatesUntilCompletion() {
        val gate = ProjectSessionGate()
        val base = CanvasController.initial()
        gate.initialize("project-A", base) {}
        assertTrue(gate.beginSwitch())
        assertFalse(gate.update("project-A", base, CanvasController.pan(base, 1f, 1f)) {})
        gate.endSwitch()
        assertTrue(gate.update("project-A", base, CanvasController.pan(base, 1f, 1f)) {})
    }

    @Test
    fun previewApplyPreservesHistoryViewportAndValidSelectionAndClearsDrag() {
        val f = fixture()
        val node = f.base.document.frames.first().children.first()
        val base = f.base.copy(
            viewport = Viewport(1.5f, 23f, -9f),
            selection = node.id,
            drag = DragState(DragMode.NODE, node.id, 5f, 6f),
        )
        val gate = ProjectSessionGate()
        gate.initialize("project-A", base) {}
        var published: CanvasUiState? = null

        val result = gate.applyPreview(f.session, replay(f).state, "project-A") {
            published = it
        }

        assertEquals(PreviewApplyStatus.APPLIED, result)
        val applied = published!!
        assertEquals(f.candidate, applied.editor)
        assertEquals(base.viewport, applied.viewport)
        assertEquals(node.id, applied.selection)
        assertNull(applied.drag)
        assertEquals(f.candidate.undoStack, applied.editor.undoStack)
        assertEquals(f.candidate.redoStack, applied.editor.redoStack)
        assertEquals(f.candidate.log, applied.editor.log)
        assertEquals(PreviewStatus.CONSUMED, f.session.status)
    }

    @Test
    fun staleProjectPreviewIsRejectedWithoutPublish() {
        val f = fixture()
        val gate = ProjectSessionGate()
        gate.initialize("project-B", CanvasController.initial()) {}
        var publishes = 0

        val result = gate.applyPreview(f.session, replay(f).state, "project-B") {
            publishes++
        }

        assertEquals(PreviewApplyStatus.STALE, result)
        assertEquals(0, publishes)
        assertEquals(PreviewStatus.STALE, f.session.status)
    }

    @Test
    fun managerIdentityMismatchRejectsWithoutConsumingPreview() {
        val f = fixture()
        val gate = ProjectSessionGate()
        gate.initialize("project-A", f.base) {}

        val result = gate.applyPreview(f.session, replay(f).state, "project-B") {}

        assertEquals(PreviewApplyStatus.MANAGER_MISMATCH, result)
        assertEquals(PreviewStatus.ACTIVE, f.session.status)
    }

    @Test
    fun switchingReturnsBusyWithoutConsumingPreview() {
        val f = fixture()
        val gate = ProjectSessionGate()
        gate.initialize("project-A", f.base) {}
        assertTrue(gate.beginSwitch())

        val result = gate.applyPreview(f.session, replay(f).state, "project-A") {}

        assertEquals(PreviewApplyStatus.BUSY, result)
        assertEquals(PreviewStatus.ACTIVE, f.session.status)
        gate.endSwitch()
    }

    @Test
    fun concurrentPreviewApplyHasExactlyOneWinner() {
        val f = fixture()
        val gate = ProjectSessionGate()
        gate.initialize("project-A", f.base) {}
        val replayed = replay(f).state
        val ready = CountDownLatch(2)
        val start = CountDownLatch(1)
        val publishes = AtomicInteger(0)
        val pool = Executors.newFixedThreadPool(2)

        try {
            val jobs = (1..2).map {
                pool.submit<PreviewApplyStatus> {
                    ready.countDown()
                    start.await()
                    gate.applyPreview(f.session, replayed, "project-A") {
                        publishes.incrementAndGet()
                    }
                }
            }
            ready.await()
            start.countDown()
            val results = jobs.map { it.get() }

            assertEquals(1, results.count { it == PreviewApplyStatus.APPLIED })
            assertEquals(1, results.count { it == PreviewApplyStatus.NOT_ACTIVE })
            assertEquals(1, publishes.get())
        } finally {
            pool.shutdownNow()
        }
    }

    @Test
    fun selectionIsClearedWhenPreviewDeletesSelectedNode() {
        val base = CanvasController.initial()
        val selected = base.document.frames.first().children.first()
        val command = DeleteNode(selected.id)
        val candidate = base.editor.execute(command)
        val session = PreviewEngine.create(
            ValidationResult.Validated(
                projectId = "project-A",
                baseState = base.editor,
                candidateState = candidate,
                commands = listOf(command),
                aliases = emptyMap(),
            ),
        )

        val gate = ProjectSessionGate()
        val selectedUi = base.copy(selection = selected.id)
        gate.initialize("project-A", selectedUi) {}

        val replay = PreviewReplayEngine.replay(session.preview)
        assertTrue(replay is PreviewReplayResult.Replayed)
        val replayed = (replay as PreviewReplayResult.Replayed).state

        var published: CanvasUiState? = null
        val result = gate.applyPreview(session, replayed, "project-A") {
            published = it
        }

        assertEquals(PreviewApplyStatus.APPLIED, result)
        assertNotNull(published)
        assertNull(published!!.selection)
        assertNull(published!!.document.find(selected.id))
        assertEquals(PreviewStatus.CONSUMED, session.status)
    }

    @Test
    fun preexistingInvalidSelectionIsCleared() {
        val f = fixture()
        val selected = NodeId("not-present")
        val gate = ProjectSessionGate()
        gate.initialize("project-A", f.base.copy(selection = selected)) {}
        var published: CanvasUiState? = null

        val result = gate.applyPreview(f.session, replay(f).state, "project-A") {
            published = it
        }

        assertEquals(PreviewApplyStatus.APPLIED, result)
        assertNull(published!!.selection)
        assertNotNull(published)
    }

    @Test
    fun stalePreviewAfterEditorStateChangesWithinSameProjectIsRejectedWithoutPublish() {
        val f = fixture()
        val gate = ProjectSessionGate()
        gate.initialize("project-A", f.base) {}

        val changed = CanvasController.pan(f.base, 10f, 0f)
        var currentAfterUpdate: CanvasUiState? = null

        assertTrue(
            gate.update("project-A", f.base, changed) {
                currentAfterUpdate = it
            },
        )

        var publishes = 0
        val result = gate.applyPreview(f.session, replay(f).state, "project-A") {
            publishes++
        }

        assertEquals(PreviewApplyStatus.STALE, result)
        assertEquals(0, publishes)
        assertEquals(PreviewStatus.STALE, f.session.status)
        assertEquals(changed, currentAfterUpdate)
    }

    @Test
    fun concurrentProjectSwitchAndPreviewPublishAreSerialized() {
        val f = fixture()
        val gate = ProjectSessionGate()
        gate.initialize("project-A", f.base) {}

        val replayed = replay(f).state
        val ready = CountDownLatch(2)
        val start = CountDownLatch(1)
        val publishes = AtomicInteger(0)
        val pool = Executors.newFixedThreadPool(2)

        try {
            val switchJob = pool.submit<Boolean> {
                ready.countDown()
                start.await()
                gate.beginSwitch()
            }

            val previewJob = pool.submit<PreviewApplyStatus> {
                ready.countDown()
                start.await()
                gate.applyPreview(f.session, replayed, "project-A") {
                    publishes.incrementAndGet()
                }
            }

            ready.await()
            start.countDown()

            val switchStarted = switchJob.get()
            val firstApply = previewJob.get()

            assertTrue(switchStarted)
            assertTrue(
                firstApply == PreviewApplyStatus.APPLIED ||
                    firstApply == PreviewApplyStatus.BUSY,
            )

            if (firstApply == PreviewApplyStatus.APPLIED) {
                assertEquals(1, publishes.get())
                assertEquals(PreviewStatus.CONSUMED, f.session.status)
            } else {
                assertEquals(0, publishes.get())
                assertEquals(PreviewStatus.ACTIVE, f.session.status)
            }

            val nextProject = CanvasController.addRect(CanvasController.initial())
            gate.finishSwitch("project-B", nextProject) {}

            val afterSwitch = gate.applyPreview(
                f.session,
                replayed,
                "project-B",
            ) {
                publishes.incrementAndGet()
            }

            if (firstApply == PreviewApplyStatus.APPLIED) {
                assertEquals(PreviewApplyStatus.NOT_ACTIVE, afterSwitch)
            } else {
                assertEquals(PreviewApplyStatus.STALE, afterSwitch)
            }

            assertEquals(
                if (firstApply == PreviewApplyStatus.APPLIED) 1 else 0,
                publishes.get(),
            )
        } finally {
            pool.shutdownNow()
        }
    }

}
