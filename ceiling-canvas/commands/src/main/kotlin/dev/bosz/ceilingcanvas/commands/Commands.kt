package dev.bosz.ceilingcanvas.commands

import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.ModelException
import dev.bosz.ceilingcanvas.model.Node
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Paint

private val SEQ_ID = Regex("^n(\\d+)$")

private fun seqOf(id: NodeId): Long? = SEQ_ID.matchEntire(id.value)?.groupValues?.get(1)?.toLongOrNull()

private fun idsOf(node: Node): List<NodeId> = when (node) {
    is Frame -> listOf(node.id) + node.children.flatMap { idsOf(it) }
    else -> listOf(node.id)
}

/** Tạo nút (đã có ID, cấp trước bằng EditorState.newId). Nghịch đảo: DeleteNode. */
data class CreateNode(val node: Node, val parent: NodeId?, val index: Int? = null) : Command {
    override val label: String get() = "Tạo ${node.name}"

    override fun applyTo(doc: Document): Applied {
        val inserted = doc.insert(node, parent, index)
        val top = idsOf(node).mapNotNull { seqOf(it) }.maxOrNull()
        val next = if (top != null && top >= inserted.nextSeq) inserted.copy(nextSeq = top + 1L) else inserted
        return Applied(next, DeleteNode(node.id))
    }
}

/** Dời nút tới tọa độ đích tuyệt đối. Nghịch đảo: MoveNode về tọa độ cũ. */
data class MoveNode(val id: NodeId, val x: Float, val y: Float) : Command {
    override val label: String get() = "Dời ${id.value}"

    override fun applyTo(doc: Document): Applied {
        val old = requireNode(doc, id).bounds
        val moved = doc.update(id) { n -> withBounds(n, old.copy(x = x, y = y)) }
        return Applied(moved, MoveNode(id, old.x, old.y))
    }
}

/** Đổi cỡ nút tới rộng và cao đích tuyệt đối. Nghịch đảo: ResizeNode về cỡ cũ. */
data class ResizeNode(val id: NodeId, val width: Float, val height: Float) : Command {
    override val label: String get() = "Đổi cỡ ${id.value}"

    override fun applyTo(doc: Document): Applied {
        val old = requireNode(doc, id).bounds
        val resized = doc.update(id) { n -> withBounds(n, old.resizedTo(width, height)) }
        return Applied(resized, ResizeNode(id, old.width, old.height))
    }
}

/** Đặt màu tô (Frame, Rect) hoặc màu chữ (Text). Nghịch đảo: SetPaint về giá trị cũ. */
data class SetPaint(val id: NodeId, val paint: Paint?) : Command {
    override val label: String get() = "Tô màu ${id.value}"

    override fun applyTo(doc: Document): Applied {
        val old = paintOf(requireNode(doc, id))
        val p = paint
        if (p is Paint.TokenRef && doc.resolveColor(p) == null) {
            throw ModelException("Token màu không hợp lệ: ${p.name}")
        }
        val changed = doc.update(id) { n -> withPaint(n, p) }
        return Applied(changed, SetPaint(id, old))
    }
}

/** Xóa nút cùng cây con. Nghịch đảo: CreateNode với đúng nút, cha và chỉ số cũ. */
data class DeleteNode(val id: NodeId) : Command {
    override val label: String get() = "Xóa ${id.value}"

    override fun applyTo(doc: Document): Applied {
        val node = requireNode(doc, id)
        val parent = doc.parentOf(id)
        val siblings: List<Node> = parent?.children ?: doc.frames
        val index = siblings.indexOfFirst { it.id == id }
        if (index < 0) throw ModelException("Không xác định được vị trí của ${id.value}")
        return Applied(doc.remove(id), CreateNode(node, parent?.id, index))
    }
}
