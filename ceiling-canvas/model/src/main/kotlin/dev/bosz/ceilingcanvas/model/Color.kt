package dev.bosz.ceilingcanvas.model

@JvmInline
value class ColorArgb(val argb: Int) {
    val alpha: Int get() = (argb ushr 24) and 0xFF
    val red: Int get() = (argb ushr 16) and 0xFF
    val green: Int get() = (argb ushr 8) and 0xFF
    val blue: Int get() = argb and 0xFF

    /** "#RRGGBB" khi đục hoàn toàn, "#RRGGBBAA" khi có độ trong suốt. Chữ hoa, tất định. */
    fun toHex(): String {
        val rgb = (argb and 0xFFFFFF).toString(16).uppercase().padStart(6, '0')
        return if (alpha == 0xFF) {
            "#$rgb"
        } else {
            "#" + rgb + alpha.toString(16).uppercase().padStart(2, '0')
        }
    }

    companion object {
        val BLACK = ColorArgb(0xFF000000.toInt())
        val WHITE = ColorArgb(0xFFFFFFFF.toInt())
        private val HEX = Regex("^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$")

        fun rgb(r: Int, g: Int, b: Int): ColorArgb {
            require(r in 0..255 && g in 0..255 && b in 0..255) { "Thành phần màu ngoài 0..255" }
            return ColorArgb((0xFF shl 24) or (r shl 16) or (g shl 8) or b)
        }

        fun fromHex(text: String): ColorArgb {
            if (!HEX.matches(text)) throw ModelException("Màu không hợp lệ: $text")
            val digits = text.substring(1)
            val rgb = digits.substring(0, 6).toInt(16)
            val a = if (digits.length == 8) digits.substring(6, 8).toInt(16) else 0xFF
            return ColorArgb((a shl 24) or rgb)
        }
    }
}
