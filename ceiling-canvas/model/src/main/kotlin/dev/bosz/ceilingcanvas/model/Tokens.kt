package dev.bosz.ceilingcanvas.model

private val TOKEN_NAME = Regex("^[a-z][a-z0-9-]*(\\.[a-z0-9][a-z0-9-]*)*$")

/** Tên token dạng đường dẫn có dấu chấm, ví dụ "color.primary", "space.m" (khớp cách xếp nhóm của DTCG). */
fun isValidTokenName(name: String): Boolean = TOKEN_NAME.matches(name)

sealed interface TokenValue {
    data class ColorToken(val color: ColorArgb) : TokenValue

    data class DimensionToken(val dp: Float) : TokenValue {
        init {
            requireFinite(dp)
        }
    }
}

data class TokenSet(val entries: Map<String, TokenValue> = emptyMap()) {
    init {
        for (name in entries.keys) {
            require(isValidTokenName(name)) { "Tên token không hợp lệ: $name" }
        }
    }

    fun with(name: String, value: TokenValue): TokenSet = TokenSet(entries + (name to value))

    fun without(name: String): TokenSet = TokenSet(entries - name)

    fun sortedNames(): List<String> = entries.keys.sorted()
}

/** Màu của một nút: giá trị trực tiếp hoặc tham chiếu một token màu. */
sealed interface Paint {
    data class Solid(val color: ColorArgb) : Paint

    data class TokenRef(val name: String) : Paint {
        init {
            require(isValidTokenName(name)) { "Tên token không hợp lệ: $name" }
        }
    }
}

/** Độ dài của một nút (cỡ chữ, bo góc): giá trị trực tiếp hoặc tham chiếu một token độ dài. */
sealed interface Dim {
    data class Fixed(val dp: Float) : Dim {
        init {
            requireFinite(dp)
            require(dp >= 0f) { "Độ dài không được âm: $dp" }
        }
    }

    data class Ref(val name: String) : Dim {
        init {
            require(isValidTokenName(name)) { "Tên token không hợp lệ: $name" }
        }
    }
}
