package dev.bosz.ceilingcanvas.proposal

import java.nio.charset.StandardCharsets

class StrictJsonException(message: String) : IllegalArgumentException(message)

sealed interface StrictJsonValue {
    data class ObjectValue(val members: Map<String, StrictJsonValue>) : StrictJsonValue
    data class ArrayValue(val elements: List<StrictJsonValue>) : StrictJsonValue
    data class StringValue(val value: String) : StrictJsonValue
    data class NumberValue(val lexeme: String) : StrictJsonValue
    data class BooleanValue(val value: Boolean) : StrictJsonValue
    data object NullValue : StrictJsonValue
}

/**
 * Parser JSON nghiêm ngặt cho MC-TEXT-ASCII-v1.
 *
 * Giữ nguyên lexeme số để Validator quyết định cách chuyển kiểu.
 * Không dùng parser riêng của DocumentJson vì parser đó không public
 * và chưa áp dụng đầy đủ grammar JSON.
 */
object StrictJson {
    const val MAX_SCENARIO_BYTES: Int = 256 * 1024
    private const val MAX_NESTING_DEPTH = 64

    fun parse(
        input: String,
        maxBytes: Int = MAX_SCENARIO_BYTES,
    ): StrictJsonValue {
        if (maxBytes <= 0) {
            throw StrictJsonException("Giới hạn byte phải lớn hơn 0")
        }

        val byteCount = input.toByteArray(StandardCharsets.UTF_8).size
        if (byteCount > maxBytes) {
            throw StrictJsonException(
                "JSON vượt giới hạn: $byteCount byte, tối đa $maxBytes byte"
            )
        }

        return Parser(input).parse()
    }

    private class Parser(private val source: String) {
        private var index = 0

        fun parse(): StrictJsonValue {
            val result = value(0)
            whitespace()
            if (index != source.length) {
                fail("Có dữ liệu thừa sau JSON")
            }
            return result
        }

        private fun fail(message: String): Nothing {
            throw StrictJsonException("JSON lỗi tại vị trí $index: $message")
        }

        private fun whitespace() {
            while (index < source.length) {
                when (source[index]) {
                    ' ', '\t', '\r', '\n' -> index++
                    else -> return
                }
            }
        }

        private fun value(depth: Int): StrictJsonValue {
            whitespace()
            if (index >= source.length) {
                fail("Kết thúc đột ngột")
            }

            return when (source[index]) {
                '{' -> {
                    if (depth >= MAX_NESTING_DEPTH) fail("JSON lồng quá sâu")
                    objectValue(depth + 1)
                }
                '[' -> {
                    if (depth >= MAX_NESTING_DEPTH) fail("JSON lồng quá sâu")
                    arrayValue(depth + 1)
                }
                '"' -> StrictJsonValue.StringValue(stringValue())
                't' -> {
                    literal("true")
                    StrictJsonValue.BooleanValue(true)
                }
                'f' -> {
                    literal("false")
                    StrictJsonValue.BooleanValue(false)
                }
                'n' -> {
                    literal("null")
                    StrictJsonValue.NullValue
                }
                '-', in '0'..'9' -> numberValue()
                else -> fail("Ký tự không hợp lệ '${source[index]}'")
            }
        }

        private fun literal(expected: String) {
            if (!source.startsWith(expected, index)) {
                fail("Mong đợi $expected")
            }
            index += expected.length
        }

        private fun objectValue(childDepth: Int): StrictJsonValue.ObjectValue {
            index++
            whitespace()

            val members = LinkedHashMap<String, StrictJsonValue>()

            if (take('}')) {
                return StrictJsonValue.ObjectValue(members.toMap())
            }

            while (true) {
                whitespace()
                if (index >= source.length || source[index] != '"') {
                    fail("Khóa đối tượng phải là chuỗi")
                }

                val key = stringValue()
                whitespace()
                expect(':')

                val memberValue = value(childDepth)

                if (members.containsKey(key)) {
                    fail("Khóa trùng sau giải mã: $key")
                }
                members[key] = memberValue

                whitespace()
                when {
                    take(',') -> Unit
                    take('}') -> return StrictJsonValue.ObjectValue(members.toMap())
                    else -> fail("Mong đợi ',' hoặc '}'")
                }
            }
        }

        private fun arrayValue(childDepth: Int): StrictJsonValue.ArrayValue {
            index++
            whitespace()

            val elements = ArrayList<StrictJsonValue>()

            if (take(']')) {
                return StrictJsonValue.ArrayValue(elements.toList())
            }

            while (true) {
                elements.add(value(childDepth))
                whitespace()

                when {
                    take(',') -> Unit
                    take(']') -> return StrictJsonValue.ArrayValue(elements.toList())
                    else -> fail("Mong đợi ',' hoặc ']'")
                }
            }
        }

        private fun stringValue(): String {
            expect('"')
            val result = StringBuilder()

            while (index < source.length) {
                val c = source[index++]

                when {
                    c == '"' -> return result.toString()

                    c == '\\' -> {
                        if (index >= source.length) {
                            fail("Escape chưa hoàn tất")
                        }

                        when (val escaped = source[index++]) {
                            '"' -> result.append('"')
                            '\\' -> result.append('\\')
                            '/' -> result.append('/')
                            'b' -> result.append('\b')
                            'f' -> result.append('\u000C')
                            'n' -> result.append('\n')
                            'r' -> result.append('\r')
                            't' -> result.append('\t')
                            'u' -> appendUnicodeEscape(result)
                            else -> fail("Escape không hợp lệ '$escaped'")
                        }
                    }

                    c.code <= 0x1F -> fail("Chuỗi chứa ký tự điều khiển chưa escape")

                    c.code in 0xD800..0xDBFF -> {
                        if (index >= source.length) {
                            fail("Surrogate cao không có cặp")
                        }
                        val low = source[index]
                        if (low.code !in 0xDC00..0xDFFF) {
                            fail("Surrogate cao không có surrogate thấp")
                        }
                        result.append(c)
                        result.append(low)
                        index++
                    }

                    c.code in 0xDC00..0xDFFF ->
                        fail("Surrogate thấp đứng riêng")

                    else -> result.append(c)
                }
            }

            fail("Chuỗi chưa đóng")
        }

        private fun appendUnicodeEscape(out: StringBuilder) {
            val first = readHexCodeUnit()

            when (first) {
                in 0xD800..0xDBFF -> {
                    if (index + 2 > source.length ||
                        source[index] != '\\' ||
                        source[index + 1] != 'u'
                    ) {
                        fail("Surrogate cao phải theo sau bởi escape surrogate thấp")
                    }

                    index += 2
                    val second = readHexCodeUnit()

                    if (second !in 0xDC00..0xDFFF) {
                        fail("Cặp surrogate không hợp lệ")
                    }

                    out.append(first.toChar())
                    out.append(second.toChar())
                }

                in 0xDC00..0xDFFF ->
                    fail("Surrogate thấp đứng riêng")

                else -> out.append(first.toChar())
            }
        }

        private fun readHexCodeUnit(): Int {
            if (index + 4 > source.length) {
                fail("Escape Unicode thiếu 4 chữ số hex")
            }

            var value = 0
            repeat(4) {
                val digit = hexValue(source[index++])
                    ?: fail("Escape Unicode có ký tự hex không hợp lệ")
                value = (value shl 4) or digit
            }
            return value
        }

        private fun hexValue(c: Char): Int? = when (c) {
            in '0'..'9' -> c.code - '0'.code
            in 'a'..'f' -> c.code - 'a'.code + 10
            in 'A'..'F' -> c.code - 'A'.code + 10
            else -> null
        }

        private fun numberValue(): StrictJsonValue.NumberValue {
            val start = index

            if (take('-') && index >= source.length) {
                fail("Số thiếu phần nguyên")
            }

            when {
                take('0') -> {
                    if (index < source.length && source[index] in '0'..'9') {
                        fail("Số không được có số 0 đứng đầu")
                    }
                }

                index < source.length && source[index] in '1'..'9' -> {
                    index++
                    while (index < source.length && source[index] in '0'..'9') {
                        index++
                    }
                }

                else -> fail("Phần nguyên không hợp lệ")
            }

            if (take('.')) {
                val fractionStart = index
                while (index < source.length && source[index] in '0'..'9') {
                    index++
                }
                if (fractionStart == index) {
                    fail("Phần thập phân phải có ít nhất một chữ số")
                }
            }

            if (index < source.length && source[index] in 'e'..'e' ||
                index < source.length && source[index] == 'E'
            ) {
                index++
                if (index < source.length &&
                    (source[index] == '+' || source[index] == '-')
                ) {
                    index++
                }

                val exponentStart = index
                while (index < source.length && source[index] in '0'..'9') {
                    index++
                }
                if (exponentStart == index) {
                    fail("Số mũ phải có ít nhất một chữ số")
                }
            }

            return StrictJsonValue.NumberValue(source.substring(start, index))
        }

        private fun take(expected: Char): Boolean {
            if (index < source.length && source[index] == expected) {
                index++
                return true
            }
            return false
        }

        private fun expect(expected: Char) {
            if (!take(expected)) {
                fail("Mong đợi '$expected'")
            }
        }
    }
}
