package dev.bosz.ceilingcanvas.render

/**
 * Phép chiếu từ thế giới (đơn vị dp) sang màn hình: screen = world * scale + offset.
 * Tọa độ màn hình ở đây tính bằng dp; nơi gọi tự đổi pixel sang dp theo mật độ.
 */
data class Viewport(
    val scale: Float = 1f,
    val offsetX: Float = 0f,
    val offsetY: Float = 0f,
) {
    init {
        require(scale.isFinite() && scale >= MIN_SCALE && scale <= MAX_SCALE) { "scale ngoài khoảng cho phép: $scale" }
        require(offsetX.isFinite() && offsetY.isFinite()) { "offset không hữu hạn" }
    }

    fun worldToScreenX(x: Float): Float = x * scale + offsetX

    fun worldToScreenY(y: Float): Float = y * scale + offsetY

    fun screenToWorldX(sx: Float): Float = (sx - offsetX) / scale

    fun screenToWorldY(sy: Float): Float = (sy - offsetY) / scale

    fun panBy(dx: Float, dy: Float): Viewport = copy(offsetX = offsetX + dx, offsetY = offsetY + dy)

    /** Thu phóng giữ nguyên điểm neo (focal) đứng yên trên màn hình; scale bị chặn trong [MIN_SCALE, MAX_SCALE]. */
    fun zoomAt(factor: Float, focalX: Float, focalY: Float): Viewport {
        require(factor.isFinite() && factor > 0f) { "factor không hợp lệ: $factor" }
        val target = (scale * factor).coerceIn(MIN_SCALE, MAX_SCALE)
        val k = target / scale
        return Viewport(target, focalX - (focalX - offsetX) * k, focalY - (focalY - offsetY) * k)
    }

    companion object {
        const val MIN_SCALE = 0.05f
        const val MAX_SCALE = 32f
    }
}
