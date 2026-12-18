package dev.bosz.ceilingcanvas.proposal

import dev.bosz.ceilingcanvas.commands.Command
import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.EditorState

/**
 * Kết quả replay chỉ mô tả trạng thái tính toán tạm.
 * Nó không công bố state vào ProjectSession và không khẳng định đã lưu bền vững.
 */
sealed interface PreviewReplayResult {
    data class Replayed(
        val state: EditorState,
    ) : PreviewReplayResult

    data class Rejected(
        val commandIndex: Int?,
        val reason: Reason,
        val message: String,
    ) : PreviewReplayResult

    enum class Reason {
        CREATE_ID_MISMATCH,
        COMMAND_FAILED,
        CANDIDATE_MISMATCH,
    }
}

/**
 * Phát lại command plan từ snapshot gốc của Preview.
 *
 * Mỗi CreateNode phải mô phỏng đúng quy trình Validator:
 * newId() trước, xác minh ID, rồi execute() trên state đã cấp ID.
 * Chỉ trả state khi toàn bộ EditorState khớp candidate.
 */
object PreviewReplayEngine {
    fun replay(preview: Preview): PreviewReplayResult {
        var replayed = EditorStateSnapshot.copyOf(preview.baseState)

        preview.commands.forEachIndexed { index, command ->
            try {
                replayed = if (command is CreateNode) {
                    val (allocatedId, allocatedState) = replayed.newId()
                    if (allocatedId != command.node.id) {
                        return PreviewReplayResult.Rejected(
                            commandIndex = index,
                            reason = PreviewReplayResult.Reason.CREATE_ID_MISMATCH,
                            message = "CreateNode ID không khớp: cấp được ${allocatedId.value}, command chứa ${command.node.id.value}",
                        )
                    }
                    allocatedState.execute(command)
                } else {
                    replayed.execute(command)
                }
            } catch (error: Exception) {
                return PreviewReplayResult.Rejected(
                    commandIndex = index,
                    reason = PreviewReplayResult.Reason.COMMAND_FAILED,
                    message = error.message ?: error::class.java.simpleName,
                )
            }
        }

        val expected = EditorStateSnapshot.copyOf(preview.candidateState)
        if (replayed != expected) {
            return PreviewReplayResult.Rejected(
                commandIndex = null,
                reason = PreviewReplayResult.Reason.CANDIDATE_MISMATCH,
                message = "EditorState sau replay không bằng candidateState",
            )
        }

        return PreviewReplayResult.Replayed(
            state = EditorStateSnapshot.copyOf(replayed),
        )
    }
}
