package dev.bosz.ceilingcanvas.render

import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Node
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TextNode

/** Màu đánh dấu khi một token màu không giải được (magenta đậm), để lỗi nhìn thấy ngay. */
val MISSING_COLOR: ColorArgb = ColorArgb(0xFFFF00FF.toInt())

const val DEFAULT_FONT_SIZE = 14f

/** Lệnh vẽ ở tọa độ thế giới tuyệt đối (đơn vị dp), không phụ thuộc Android hay Compose. */
sealed interface DrawOp {
    val id: NodeId

    data class FillRect(
        override val id: NodeId,
        val x: Float,
        val y: Float,
        val width: Float,
        val height: Float,
        val color: ColorArgb,
        val cornerRadius: Float,
    ) : DrawOp

    data class Text(
        override val id: NodeId,
        val x: Float,
        val y: Float,
        val width: Float,
        val height: Float,
        val text: String,
        val color: ColorArgb,
        val fontSize: Float,
    ) : DrawOp
}

private fun colorOf(doc: Document, paint: Paint?): ColorArgb? =
    if (paint == null) null else doc.resolveColor(paint) ?: MISSING_COLOR

/**
 * Dựng danh sách vẽ theo thứ tự tài liệu (cha trước, con sau, nên con nằm trên).
 * Tọa độ nút lưu tương đối khung cha; ở đây đổi sang tuyệt đối. Chưa cắt xén theo khung.
 */
fun buildDrawList(doc: Document): List<DrawOp> {
    val out = ArrayList<DrawOp>()

    fun walk(n: Node, ox: Float, oy: Float) {
        val x = ox + n.bounds.x
        val y = oy + n.bounds.y
        val w = n.bounds.width
        val h = n.bounds.height
        when (n) {
            is Frame -> {
                val c = colorOf(doc, n.fill)
                if (c != null) out.add(DrawOp.FillRect(n.id, x, y, w, h, c, 0f))
                for (child in n.children) walk(child, x, y)
            }
            is RectNode -> {
                val c = colorOf(doc, n.fill)
                val radius = (doc.resolveDim(n.cornerRadius) ?: 0f).coerceAtLeast(0f)
                if (c != null) out.add(DrawOp.FillRect(n.id, x, y, w, h, c, radius))
            }
            is TextNode -> {
                val c = colorOf(doc, n.color) ?: MISSING_COLOR
                val size = doc.resolveDim(n.fontSize) ?: DEFAULT_FONT_SIZE
                out.add(DrawOp.Text(n.id, x, y, w, h, n.text, c, size))
            }
        }
    }

    for (f in doc.frames) walk(f, 0f, 0f)
    return out
}

/** Hộp bao tuyệt đối (tọa độ thế giới) của một nút; null nếu không tìm thấy. */
fun absoluteBounds(doc: Document, id: NodeId): Rect? {
    fun search(nodes: List<Node>, ox: Float, oy: Float): Rect? {
        for (n in nodes) {
            val x = ox + n.bounds.x
            val y = oy + n.bounds.y
            if (n.id == id) return Rect(x, y, n.bounds.width, n.bounds.height)
            if (n is Frame) {
                val r = search(n.children, x, y)
                if (r != null) return r
            }
        }
        return null
    }
    return search(doc.frames, 0f, 0f)
}
