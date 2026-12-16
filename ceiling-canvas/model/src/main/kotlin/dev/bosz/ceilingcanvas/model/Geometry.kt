package dev.bosz.ceilingcanvas.model

internal fun requireFinite(vararg values: Float) {
    for (v in values) {
        require(v.isFinite()) { "Giá trị không hữu hạn: $v" }
    }
}

/** Hình chữ nhật theo dp. Tọa độ của khung gốc là tọa độ canvas; của nút con là tọa độ trong khung cha. */
data class Rect(val x: Float, val y: Float, val width: Float, val height: Float) {
    init {
        requireFinite(x, y, width, height)
        require(width >= 0f && height >= 0f) { "Kích thước không được âm: ${width}x$height" }
    }

    val right: Float get() = x + width
    val bottom: Float get() = y + height

    fun movedBy(dx: Float, dy: Float): Rect = copy(x = x + dx, y = y + dy)

    fun resizedTo(newWidth: Float, newHeight: Float): Rect = copy(width = newWidth, height = newHeight)

    fun contains(px: Float, py: Float): Boolean = px >= x && px <= right && py >= y && py <= bottom
}
