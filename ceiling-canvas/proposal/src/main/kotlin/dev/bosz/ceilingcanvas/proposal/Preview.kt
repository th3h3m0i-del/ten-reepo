package dev.bosz.ceilingcanvas.proposal

import dev.bosz.ceilingcanvas.commands.Command
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.model.NodeId
import java.util.concurrent.atomic.AtomicReference

/** Payload Preview không chứa trạng thái lifecycle. */
class Preview internal constructor(
    val projectId: String,
    baseState: EditorState,
    candidateState: EditorState,
    commands: List<Command>,
    aliases: Map<String, NodeId>,
) {
    val baseState: EditorState = EditorStateSnapshot.copyOf(baseState)
    val candidateState: EditorState = EditorStateSnapshot.copyOf(candidateState)
    val commands: List<Command> = EditorStateSnapshot.immutableList(
        commands.map(EditorStateSnapshot::copyCommand),
    )
    val aliases: Map<String, NodeId> = EditorStateSnapshot.immutableMap(aliases)
}

enum class PreviewStatus {
    ACTIVE,
    CANCELLED,
    STALE,
    CONSUMED,
}

/**
 * Tạo Preview chỉ từ kết quả đã được Validator chấp nhận.
 * Không áp command và không cập nhật ProjectSession/Storage.
 */
object PreviewEngine {
    fun create(validated: ValidationResult.Validated): PreviewSession {
        val payload = Preview(
            projectId = validated.projectId,
            baseState = validated.baseState,
            candidateState = validated.candidateState,
            commands = validated.commands,
            aliases = validated.aliases,
        )
        return PreviewSession(payload)
    }
}

/**
 * Lifecycle một lần. CAS bảo đảm các thao tác cancel/stale/consume
 * không thể cùng kết thúc thành nhiều trạng thái khác nhau.
 *
 * Freshness ở đây chỉ kiểm tra snapshot được truyền vào. MC-1d vẫn phải
 * kiểm tra lại tại cùng ranh giới đồng bộ với thao tác publish/apply.
 */
class PreviewSession internal constructor(
    val preview: Preview,
) {
    private val lifecycle = AtomicReference(PreviewStatus.ACTIVE)

    val status: PreviewStatus
        get() = lifecycle.get()

    fun cancel(): Boolean =
        lifecycle.compareAndSet(PreviewStatus.ACTIVE, PreviewStatus.CANCELLED)

    fun isFresh(
        currentProjectId: String,
        currentState: EditorState,
    ): Boolean {
        if (lifecycle.get() != PreviewStatus.ACTIVE) return false

        val currentSnapshot = EditorStateSnapshot.copyOf(currentState)
        val matches = currentProjectId == preview.projectId &&
            currentSnapshot == preview.baseState

        if (matches) return lifecycle.get() == PreviewStatus.ACTIVE

        lifecycle.compareAndSet(PreviewStatus.ACTIVE, PreviewStatus.STALE)
        return false
    }

    /**
     * Trả Preview đúng một lần nếu snapshot hiện tại còn khớp.
     * Đây không thay thế khóa đồng bộ của MC-1d đối với state bên ngoài.
     */
    fun consumeIfFresh(
        currentProjectId: String,
        currentState: EditorState,
    ): Preview? {
        if (!isFresh(currentProjectId, currentState)) return null
        return if (lifecycle.compareAndSet(
                PreviewStatus.ACTIVE,
                PreviewStatus.CONSUMED,
            )
        ) {
            preview
        } else {
            null
        }
    }
}
