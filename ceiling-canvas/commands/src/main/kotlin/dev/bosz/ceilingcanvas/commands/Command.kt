package dev.bosz.ceilingcanvas.commands

import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.ModelException
import dev.bosz.ceilingcanvas.model.Node
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TextNode

/** Kết quả áp dụng một lệnh: tài liệu mới và lệnh nghịch đảo đưa về đúng trạng thái trước. */
data class Applied(val document: Document, val inverse: Command)

/**
 * Lệnh thuần: mang giá trị đích tuyệt đối, không phụ thuộc trạng thái ngoài tài liệu.
 * Lệnh sai ném ModelException; tài liệu đầu vào bất biến nên không bị ảnh hưởng.
 */
sealed interface Command {
    val label: String

    fun applyTo(doc: Document): Applied
}

internal fun requireNode(doc: Document, id: NodeId): Node =
    doc.find(id) ?: throw ModelException("Không tìm thấy nút ${id.value}")

internal fun withBounds(node: Node, bounds: Rect): Node = when (node) {
    is Frame -> node.copy(bounds = bounds)
    is RectNode -> node.copy(bounds = bounds)
    is TextNode -> node.copy(bounds = bounds)
}

internal fun paintOf(node: Node): Paint? = when (node) {
    is Frame -> node.fill
    is RectNode -> node.fill
    is TextNode -> node.color
}

internal fun withPaint(node: Node, paint: Paint?): Node = when (node) {
    is Frame -> node.copy(fill = paint)
    is RectNode -> node.copy(fill = paint)
    is TextNode -> node.copy(color = paint ?: throw ModelException("Chữ phải có màu"))
}
