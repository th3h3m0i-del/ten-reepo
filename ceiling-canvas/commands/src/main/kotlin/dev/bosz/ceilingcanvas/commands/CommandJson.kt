package dev.bosz.ceilingcanvas.commands

import dev.bosz.ceilingcanvas.model.DocumentJson
import dev.bosz.ceilingcanvas.model.JsonObject
import dev.bosz.ceilingcanvas.model.ModelException
import dev.bosz.ceilingcanvas.model.NodeId

/**
 * Tuần tự hóa JSON tất định cho lệnh và sự kiện nhật ký: khóa theo thứ tự cố định, không khoảng trắng.
 * Lệnh nghịch đảo không được lưu vì EditorState.replay tự dựng lại.
 */
object CommandJson {
    const val SCHEMA_VERSION = 1

    fun encode(command: Command): String = when (command) {
        is CreateNode -> {
            val parent = command.parent?.let { DocumentJson.quote(it.value) } ?: "null"
            val index = command.index?.toString() ?: "null"
            "{\"t\":\"create\",\"node\":" + DocumentJson.encodeNode(command.node) +
                ",\"parent\":" + parent + ",\"index\":" + index + "}"
        }
        is MoveNode -> "{\"t\":\"move\",\"id\":" + DocumentJson.quote(command.id.value) +
            ",\"x\":" + DocumentJson.number(command.x) + ",\"y\":" + DocumentJson.number(command.y) + "}"
        is ResizeNode -> "{\"t\":\"resize\",\"id\":" + DocumentJson.quote(command.id.value) +
            ",\"w\":" + DocumentJson.number(command.width) + ",\"h\":" + DocumentJson.number(command.height) + "}"
        is SetPaint -> "{\"t\":\"paint\",\"id\":" + DocumentJson.quote(command.id.value) +
            ",\"paint\":" + DocumentJson.encodePaint(command.paint) + "}"
        is DeleteNode -> "{\"t\":\"delete\",\"id\":" + DocumentJson.quote(command.id.value) + "}"
    }

    fun decode(json: String): Command = decodeObject(DocumentJson.parseObject(json))

    fun encodeEvent(event: LogEvent): String = when (event) {
        is LogEvent.Executed -> "{\"e\":\"exec\",\"cmd\":" + encode(event.command) + "}"
        LogEvent.Undone -> "{\"e\":\"undo\"}"
        LogEvent.Redone -> "{\"e\":\"redo\"}"
    }

    fun decodeEvent(json: String): LogEvent = decodeEventObject(DocumentJson.parseObject(json))

    fun encodeLog(events: List<LogEvent>): String =
        events.joinToString(separator = ",", prefix = "[", postfix = "]") { encodeEvent(it) }

    fun decodeLog(json: String): List<LogEvent> = DocumentJson.parseArray(json).map { decodeEventObject(it) }

    private fun finite(name: String, v: Float): Float {
        if (!v.isFinite()) throw ModelException("Số không hữu hạn ở '$name'")
        return v
    }

    private fun decodeObject(o: JsonObject): Command = when (val t = o.str("t")) {
        "create" -> {
            if (!o.has("parent") || !o.has("index")) throw ModelException("Lệnh create thiếu parent hoặc index")
            val index = o.longOrNull("index")?.also { v ->
                if (v < 0L || v > Int.MAX_VALUE.toLong()) throw ModelException("index ngoài phạm vi: $v")
            }?.toInt()
            CreateNode(DocumentJson.decodeNode(o.obj("node")), o.strOrNull("parent")?.let { NodeId(it) }, index)
        }
        "move" -> MoveNode(NodeId(o.str("id")), finite("x", o.f("x")), finite("y", o.f("y")))
        "resize" -> ResizeNode(NodeId(o.str("id")), finite("w", o.f("w")), finite("h", o.f("h")))
        "paint" -> {
            if (!o.has("paint")) throw ModelException("Lệnh paint thiếu trường paint")
            SetPaint(NodeId(o.str("id")), DocumentJson.decodePaint(o.raw("paint")))
        }
        "delete" -> DeleteNode(NodeId(o.str("id")))
        else -> throw ModelException("Loại lệnh không hỗ trợ: $t")
    }

    private fun decodeEventObject(o: JsonObject): LogEvent = when (val e = o.str("e")) {
        "exec" -> LogEvent.Executed(decodeObject(o.obj("cmd")))
        "undo" -> LogEvent.Undone
        "redo" -> LogEvent.Redone
        else -> throw ModelException("Loại sự kiện không hỗ trợ: $e")
    }
}
