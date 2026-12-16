package dev.bosz.ceilingcanvas.commands

import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.ModelException
import dev.bosz.ceilingcanvas.model.NodeId

/** Sự kiện trong nhật ký, đủ để phát lại tất định từ tài liệu ban đầu. */
sealed interface LogEvent {
    data class Executed(val command: Command) : LogEvent

    data object Undone : LogEvent

    data object Redone : LogEvent
}

data class HistoryEntry(val command: Command, val inverse: Command)

/**
 * Trạng thái trình soạn bất biến: tài liệu, ngăn xếp hoàn tác/làm lại và nhật ký.
 * Mọi thao tác trả trạng thái mới; thao tác lỗi ném ModelException và trạng thái cũ không đổi.
 */
data class EditorState(
    val document: Document,
    val undoStack: List<HistoryEntry> = emptyList(),
    val redoStack: List<HistoryEntry> = emptyList(),
    val log: List<LogEvent> = emptyList(),
) {
    val canUndo: Boolean get() = undoStack.isNotEmpty()

    val canRedo: Boolean get() = redoStack.isNotEmpty()

    /** Cấp ID mới (không nằm trong lịch sử hoàn tác; ID đã cấp không bao giờ dùng lại). */
    fun newId(): Pair<NodeId, EditorState> {
        val (id, doc) = document.allocateId()
        return id to copy(document = doc)
    }

    fun execute(command: Command): EditorState {
        val applied = command.applyTo(document)
        return copy(
            document = applied.document,
            undoStack = undoStack + HistoryEntry(command, applied.inverse),
            redoStack = emptyList(),
            log = log + LogEvent.Executed(command),
        )
    }

    fun undo(): EditorState {
        val entry = undoStack.lastOrNull() ?: throw ModelException("Không có gì để hoàn tác")
        val applied = entry.inverse.applyTo(document)
        return copy(
            document = applied.document,
            undoStack = undoStack.dropLast(1),
            redoStack = redoStack + entry,
            log = log + LogEvent.Undone,
        )
    }

    fun redo(): EditorState {
        val entry = redoStack.lastOrNull() ?: throw ModelException("Không có gì để làm lại")
        val applied = entry.command.applyTo(document)
        return copy(
            document = applied.document,
            undoStack = undoStack + HistoryEntry(entry.command, applied.inverse),
            redoStack = redoStack.dropLast(1),
            log = log + LogEvent.Redone,
        )
    }

    companion object {
        /** Phát lại nhật ký từ tài liệu ban đầu; cho đúng trạng thái đã ghi nếu ID cấp không có khoảng trống. */
        fun replay(initial: Document, events: List<LogEvent>): EditorState {
            var s = EditorState(initial)
            for (e in events) {
                s = when (e) {
                    is LogEvent.Executed -> s.execute(e.command)
                    LogEvent.Undone -> s.undo()
                    LogEvent.Redone -> s.redo()
                }
            }
            return s
        }
    }
}
