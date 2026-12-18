package dev.bosz.ceilingcanvas.canvas

import dev.bosz.ceilingcanvas.proposal.PreviewSession
import dev.bosz.ceilingcanvas.proposal.PreviewStatus
import dev.bosz.ceilingcanvas.commands.EditorState

enum class PreviewApplyStatus {
    APPLIED,
    REPLAY_REJECTED,
    BUSY,
    STALE,
    NOT_ACTIVE,
    NO_ACTIVE_PROJECT,
    MANAGER_MISMATCH,
}

/**
 * Một gate duy nhất bảo vệ project identity, CanvasUiState và ranh giới publish.
 * Callback publish chạy bên trong synchronized block để submit không thể chen
 * giữa việc kiểm tra freshness và công bố state.
 */
internal class ProjectSessionGate {
    private val lock = Any()
    private var activeProjectId: String? = null
    private var activeUi: CanvasUiState? = null
    private var switching = false

    fun initialize(projectId: String?, state: CanvasUiState, publish: () -> Unit) {
        synchronized(lock) {
            activeProjectId = projectId
            activeUi = state
            switching = false
            publish()
        }
    }

    fun update(
        expectedProjectId: String?,
        expectedState: CanvasUiState,
        nextState: CanvasUiState,
        publish: (CanvasUiState) -> Unit,
    ): Boolean = synchronized(lock) {
        if (switching ||
            activeProjectId != expectedProjectId ||
            activeUi != expectedState
        ) {
            return@synchronized false
        }
        activeUi = nextState
        publish(nextState)
        true
    }

    fun beginSwitch(): Boolean = synchronized(lock) {
        if (switching) return@synchronized false
        switching = true
        true
    }

    fun finishSwitch(
        projectId: String,
        state: CanvasUiState,
        publish: () -> Unit,
    ) {
        synchronized(lock) {
            activeProjectId = projectId
            activeUi = state
            switching = false
            publish()
        }
    }

    fun endSwitch() {
        synchronized(lock) {
            switching = false
        }
    }

    fun applyPreview(
        session: PreviewSession,
        replayedState: EditorState,
        managerCurrentId: String?,
        publish: (CanvasUiState) -> Unit,
    ): PreviewApplyStatus = synchronized(lock) {
        if (switching) return@synchronized PreviewApplyStatus.BUSY

        val projectId = activeProjectId
            ?: return@synchronized PreviewApplyStatus.NO_ACTIVE_PROJECT
        if (managerCurrentId != projectId) {
            return@synchronized PreviewApplyStatus.MANAGER_MISMATCH
        }

        val current = activeUi
            ?: return@synchronized PreviewApplyStatus.STALE

        if (session.status != PreviewStatus.ACTIVE) {
            return@synchronized PreviewApplyStatus.NOT_ACTIVE
        }
        if (!session.isFresh(projectId, current.editor)) {
            return@synchronized if (session.status == PreviewStatus.ACTIVE) {
                PreviewApplyStatus.STALE
            } else {
                PreviewApplyStatus.NOT_ACTIVE
            }
        }

        if (session.consumeIfFresh(projectId, current.editor) == null) {
            return@synchronized PreviewApplyStatus.NOT_ACTIVE
        }

        val selected = current.selection?.takeIf { replayedState.document.find(it) != null }
        val next = current.copy(
            editor = replayedState,
            selection = selected,
            drag = null,
        )
        activeUi = next
        publish(next)
        PreviewApplyStatus.APPLIED
    }
}
