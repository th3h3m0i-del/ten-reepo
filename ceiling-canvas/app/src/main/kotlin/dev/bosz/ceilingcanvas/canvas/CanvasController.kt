package dev.bosz.ceilingcanvas.canvas

import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.commands.MoveNode
import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Dim
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TextNode
import dev.bosz.ceilingcanvas.model.TokenSet
import dev.bosz.ceilingcanvas.model.TokenValue
import dev.bosz.ceilingcanvas.render.Viewport
import dev.bosz.ceilingcanvas.render.absoluteBounds
import dev.bosz.ceilingcanvas.render.hitTestScreen

enum class DragMode { NONE, PAN, NODE }

/** Trạng thái một lần kéo: NODE tích lũy dịch chuyển xem trước theo đơn vị thế giới (dp). */
data class DragState(val mode: DragMode, val id: NodeId?, val worldDx: Float, val worldDy: Float)

data class CanvasUiState(
    val editor: EditorState,
    val viewport: Viewport = Viewport(),
    val selection: NodeId? = null,
    val drag: DragState? = null,
) {
    val document: Document get() = editor.document

    /** Dịch chuyển xem trước (dx, dy thế giới) của nút đang kéo; null nếu không đang kéo nút. */
    val previewOffset: Pair<Float, Float>?
        get() {
            val d = drag
            return if (d != null && d.mode == DragMode.NODE) d.worldDx to d.worldDy else null
        }
}

/**
 * Bộ điều khiển canvas thuần (không phụ thuộc Compose, Android): mọi hàm nhận trạng thái và trả trạng thái mới.
 * Tọa độ màn hình tính bằng dp; lớp giao diện tự đổi pixel sang dp theo mật độ.
 */
object CanvasController {
    fun initial(): CanvasUiState {
        val tokens = TokenSet()
            .with("color.primary", TokenValue.ColorToken(ColorArgb.fromHex("#1E88E5")))
            .with("space.m", TokenValue.DimensionToken(16f))
        var e = EditorState(Document(name = "Mẫu", tokens = tokens))
        val (f, e1) = e.newId()
        e = e1.execute(CreateNode(Frame(f, "Màn hình", Rect(24f, 24f, 360f, 640f), Paint.Solid(ColorArgb.WHITE)), null))
        val (r, e2) = e.newId()
        e = e2.execute(
            CreateNode(RectNode(r, "Nút", Rect(24f, 48f, 200f, 56f), Paint.TokenRef("color.primary"), Dim.Ref("space.m")), f),
        )
        val (t, e3) = e.newId()
        e = e3.execute(
            CreateNode(TextNode(t, "Xin chào", Rect(24f, 128f, 200f, 28f), "Xin chào", Paint.Solid(ColorArgb.BLACK), Dim.Fixed(20f)), f),
        )
        return CanvasUiState(EditorState(e.document))
    }

    fun tap(s: CanvasUiState, sx: Float, sy: Float): CanvasUiState =
        s.copy(selection = hitTestScreen(s.document, s.viewport, sx, sy), drag = null)

    fun pan(s: CanvasUiState, dx: Float, dy: Float): CanvasUiState = s.copy(viewport = s.viewport.panBy(dx, dy))

    fun zoom(s: CanvasUiState, factor: Float, focalX: Float, focalY: Float, panDx: Float, panDy: Float): CanvasUiState =
        s.copy(viewport = s.viewport.zoomAt(factor, focalX, focalY).panBy(panDx, panDy))

    /** Chạm xuống trong vùng nút đang chọn thì kéo nút; ngược lại kéo canvas. */
    fun dragStart(s: CanvasUiState, sx: Float, sy: Float): CanvasUiState {
        val sel = s.selection
        if (sel != null) {
            val b = absoluteBounds(s.document, sel)
            if (b != null && b.contains(s.viewport.screenToWorldX(sx), s.viewport.screenToWorldY(sy))) {
                return s.copy(drag = DragState(DragMode.NODE, sel, 0f, 0f))
            }
        }
        return s.copy(drag = DragState(DragMode.PAN, null, 0f, 0f))
    }

    fun dragBy(s: CanvasUiState, dx: Float, dy: Float): CanvasUiState {
        val d = s.drag ?: return s
        return when (d.mode) {
            DragMode.PAN -> s.copy(viewport = s.viewport.panBy(dx, dy))
            DragMode.NODE -> s.copy(drag = d.copy(worldDx = d.worldDx + dx / s.viewport.scale, worldDy = d.worldDy + dy / s.viewport.scale))
            DragMode.NONE -> s
        }
    }

    /** Thả: kéo nút phát đúng một MoveNode (tọa độ đích tuyệt đối); dịch chuyển 0 hoặc lệnh lỗi thì bỏ qua. */
    fun dragEnd(s: CanvasUiState): CanvasUiState {
        val d = s.drag ?: return s
        val id = d.id
        if (d.mode != DragMode.NODE || id == null) return s.copy(drag = null)
        if (d.worldDx == 0f && d.worldDy == 0f) return s.copy(drag = null)
        val node = s.document.find(id) ?: return s.copy(drag = null)
        val b = node.bounds
        return try {
            s.copy(editor = s.editor.execute(MoveNode(id, b.x + d.worldDx, b.y + d.worldDy)), drag = null)
        } catch (e: IllegalArgumentException) {
            s.copy(drag = null)
        }
    }

    fun dragCancel(s: CanvasUiState): CanvasUiState = s.copy(drag = null)

    /** Thêm một hình chữ nhật vào khung đầu tiên (tạo khung mặc định nếu chưa có), rồi chọn nó. */
    fun addRect(s: CanvasUiState): CanvasUiState {
        val existing = s.document.frames.firstOrNull()
        val base: EditorState
        val frame: Frame
        if (existing != null) {
            base = s.editor
            frame = existing
        } else {
            val (fid, e1) = s.editor.newId()
            val created = e1.execute(CreateNode(Frame(fid, "Màn hình", Rect(24f, 24f, 360f, 640f), Paint.Solid(ColorArgb.WHITE)), null))
            base = created
            frame = created.document.frames.first()
        }
        val k = frame.children.size % 8
        val (id, e2) = base.newId()
        val rect = RectNode(
            id,
            "Hình ${frame.children.size + 1}",
            Rect(16f + 16f * k, 16f + 16f * k, 96f, 64f),
            Paint.Solid(ColorArgb.fromHex("#FF7043")),
            Dim.Fixed(8f),
        )
        return s.copy(editor = e2.execute(CreateNode(rect, frame.id)), selection = id, drag = null)
    }

    fun undo(s: CanvasUiState): CanvasUiState {
        if (!s.editor.canUndo) return s
        val e = s.editor.undo()
        return s.copy(editor = e, selection = keepIfExists(e.document, s.selection), drag = null)
    }

    fun redo(s: CanvasUiState): CanvasUiState {
        if (!s.editor.canRedo) return s
        val e = s.editor.redo()
        return s.copy(editor = e, selection = keepIfExists(e.document, s.selection), drag = null)
    }

    private fun keepIfExists(doc: Document, id: NodeId?): NodeId? = if (id != null && doc.find(id) != null) id else null
}
