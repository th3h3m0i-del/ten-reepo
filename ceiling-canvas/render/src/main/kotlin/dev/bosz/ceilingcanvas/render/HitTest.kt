package dev.bosz.ceilingcanvas.render

import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Node
import dev.bosz.ceilingcanvas.model.NodeId

/**
 * Nút trên cùng tại điểm thế giới (worldX, worldY), theo đúng thứ tự vẽ: nút duyệt sau thắng.
 * Biên được tính là trúng. Trả null nếu không trúng nút nào.
 */
fun hitTest(doc: Document, worldX: Float, worldY: Float): NodeId? {
    var hit: NodeId? = null

    fun walk(n: Node, ox: Float, oy: Float) {
        val x = ox + n.bounds.x
        val y = oy + n.bounds.y
        if (worldX >= x && worldX <= x + n.bounds.width && worldY >= y && worldY <= y + n.bounds.height) {
            hit = n.id
        }
        if (n is Frame) {
            for (child in n.children) walk(child, x, y)
        }
    }

    for (f in doc.frames) walk(f, 0f, 0f)
    return hit
}

/** Như hitTest nhưng nhận tọa độ màn hình (dp) và đổi qua viewport. */
fun hitTestScreen(doc: Document, viewport: Viewport, screenX: Float, screenY: Float): NodeId? =
    hitTest(doc, viewport.screenToWorldX(screenX), viewport.screenToWorldY(screenY))
