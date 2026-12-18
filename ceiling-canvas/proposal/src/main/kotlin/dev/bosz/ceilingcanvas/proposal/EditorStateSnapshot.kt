package dev.bosz.ceilingcanvas.proposal

import dev.bosz.ceilingcanvas.commands.Command
import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.DeleteNode
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.commands.HistoryEntry
import dev.bosz.ceilingcanvas.commands.LogEvent
import dev.bosz.ceilingcanvas.commands.MoveNode
import dev.bosz.ceilingcanvas.commands.ResizeNode
import dev.bosz.ceilingcanvas.commands.SetPaint
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Node
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TextNode
import dev.bosz.ceilingcanvas.model.TokenSet
import java.util.Collections

/**
 * Defensive deep snapshot cho toàn bộ EditorState.
 *
 * Không dựa vào Kotlin List/Map read-only interface:
 * backing collections được bọc bằng Java unmodifiable collections.
 */
internal object EditorStateSnapshot {
    fun copyOf(state: EditorState): EditorState = EditorState(
        document = copyDocument(state.document),
        undoStack = immutableList(state.undoStack.map(::copyHistory)),
        redoStack = immutableList(state.redoStack.map(::copyHistory)),
        log = immutableList(state.log.map(::copyLogEvent)),
    )

    fun <T> immutableList(values: Collection<T>): List<T> {
        val copy = ArrayList<T>(values.size)
        copy.addAll(values)
        return Collections.unmodifiableList(copy)
    }

    fun <K, V> immutableMap(values: Map<K, V>): Map<K, V> {
        val copy = LinkedHashMap<K, V>()
        copy.putAll(values)
        return Collections.unmodifiableMap(copy)
    }

    fun copyCommand(command: Command): Command = when (command) {
        is CreateNode -> command.copy(node = copyNode(command.node))
        is MoveNode -> command.copy()
        is ResizeNode -> command.copy()
        is SetPaint -> command.copy()
        is DeleteNode -> command.copy()
    }

    private fun copyDocument(document: Document): Document = document.copy(
        frames = immutableList(document.frames.map { copyNode(it) as Frame }),
        tokens = TokenSet(immutableMap(document.tokens.entries)),
    )

    private fun copyNode(node: Node): Node = when (node) {
        is Frame -> node.copy(
            children = immutableList(node.children.map(::copyNode)),
        )
        is RectNode -> node.copy()
        is TextNode -> node.copy()
    }

    private fun copyHistory(entry: HistoryEntry): HistoryEntry = HistoryEntry(
        command = copyCommand(entry.command),
        inverse = copyCommand(entry.inverse),
    )

    private fun copyLogEvent(event: LogEvent): LogEvent = when (event) {
        is LogEvent.Executed -> LogEvent.Executed(copyCommand(event.command))
        LogEvent.Undone -> LogEvent.Undone
        LogEvent.Redone -> LogEvent.Redone
    }
}
