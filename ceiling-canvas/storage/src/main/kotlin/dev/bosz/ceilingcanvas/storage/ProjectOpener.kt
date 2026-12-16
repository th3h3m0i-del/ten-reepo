package dev.bosz.ceilingcanvas.storage

import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.model.Document

data class OpenedProject(val id: String, val state: EditorState, val note: String?)

/**
 * Mở dự án gần nhất hoặc tạo dự án mới. Không bao giờ xóa hay ghi đè dự án không đọc được.
 * Dự án phát lại sạch và không quá ngưỡng thì giữ nguyên (kèm lịch sử hoàn tác).
 * Dự án phải lùi về ảnh chụp hoặc vượt ngưỡng thì nén lại ngay (gốc mới, xóa sự kiện) để bộ nhớ và kho khớp nhau.
 */
object ProjectOpener {
    suspend fun openOrCreate(
        repository: ProjectRepository,
        demo: () -> Document,
        threshold: Int = ProjectRepository.DEFAULT_COMPACT_THRESHOLD,
    ): OpenedProject {
        val notes = mutableListOf<String>()
        for (summary in repository.summaries()) {
            val opened = openExisting(repository, summary.id, threshold, notes)
            if (opened != null) return opened
        }
        val document = demo()
        val id = repository.create(document.name, document)
        return OpenedProject(id, EditorState(document), notes.joinToString("; ").ifEmpty { null })
    }

    /** Mở đúng một dự án; trả null (lý do ghi vào [notes]) nếu không mở được. Không xóa hay ghi đè dự án lỗi. */
    suspend fun openExisting(
        repository: ProjectRepository,
        id: String,
        threshold: Int = ProjectRepository.DEFAULT_COMPACT_THRESHOLD,
        notes: MutableList<String> = mutableListOf(),
    ): OpenedProject? {
        val result = try {
            repository.load(id)
        } catch (e: RuntimeException) {
            notes += "Không tải được $id: ${e.message}"
            return null
        }
        when (result) {
            is LoadResult.Loaded -> {
                val state = result.state
                val clean = result.source == LoadSource.REPLAY && state.log.size <= threshold
                if (clean) return OpenedProject(id, state, result.note)
                val rebased = try {
                    repository.compact(id, state.document)
                } catch (e: RuntimeException) {
                    notes += "Lỗi khi nén $id: ${e.message}"
                    false
                }
                if (rebased) {
                    val why = result.note ?: "nhật ký ${state.log.size} sự kiện vượt ngưỡng $threshold"
                    return OpenedProject(id, EditorState(state.document), "Đã nén lại dự án: $why")
                }
                notes += "Không nén được $id"
            }
            LoadResult.NotFound -> notes += "Không thấy $id"
            is LoadResult.Unreadable -> notes += "Không đọc được $id: ${result.reason}"
        }
        return null
    }
}
