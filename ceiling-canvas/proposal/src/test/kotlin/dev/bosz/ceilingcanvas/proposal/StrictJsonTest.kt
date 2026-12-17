package dev.bosz.ceilingcanvas.proposal

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

class StrictJsonTest {
    private fun rejects(input: String, maxBytes: Int = StrictJson.MAX_SCENARIO_BYTES) {
        try {
            StrictJson.parse(input, maxBytes)
        } catch (_: StrictJsonException) {
            return
        }
        fail("JSON đáng lẽ phải bị từ chối: ${input.take(100)}")
    }

    @Test
    fun parsesObjectsArraysLiteralsAndNumbers() {
        val parsed = StrictJson.parse(
            """{"a":[true,false,null,-0,12,-12.5,1e2,1E-2,1.0e+3]}"""
        ) as StrictJsonValue.ObjectValue

        val array = parsed.members["a"] as StrictJsonValue.ArrayValue
        assertEquals(9, array.elements.size)
        assertEquals(
            "-12.5",
            (array.elements[5] as StrictJsonValue.NumberValue).lexeme
        )
        assertEquals(
            "1.0e+3",
            (array.elements[8] as StrictJsonValue.NumberValue).lexeme
        )
    }

    @Test
    fun acceptsOnlyJsonWhitespace() {
        StrictJson.parse(" \t\r\n{\"a\":1}\n ")
        rejects(0x00A0.toChar() + """{"a":1}""")
        rejects(0x2003.toChar() + """{"a":1}""")
    }

    @Test
    fun rejectsDuplicateKeysAfterUnicodeDecoding() {
        rejects("""{"a":1,"a":2}""")
        rejects("""{"a":1,"\u0061":2}""")
    }

    @Test
    fun rejectsTrailingDataAndTrailingCommas() {
        rejects("""{"a":1} x""")
        rejects("""{"a":1,}""")
        rejects("""[1,]""")
        rejects("""true false""")
    }

    @Test
    fun enforcesStrictJsonNumberGrammar() {
        val invalid = listOf(
            "+1", "01", "-01", "-", ".1", "1.",
            "1e", "1e+", "1e-", "--1", "NaN",
            "Infinity", "-Infinity", "0x10"
        )
        invalid.forEach { rejects(it) }
    }

    @Test
    fun rejectsInvalidEscapesAndRawControlCharacters() {
        rejects("\"bad\nline\"")
        rejects("\"bad\rline\"")
        rejects("\"\\x\"")
        rejects("\"\\u12G4\"")
        rejects("\"\\u123\"")
    }

    @Test
    fun validatesSurrogatePairs() {
        rejects("\"" + "\\uD800" + "\"")
        rejects("\"" + "\\uDC00" + "\"")
        rejects("\"" + "\\uD800" + "\\u0041" + "\"")

        val valid = "\"" + "\\uD83C" + "\\uDF0D" + "\""
        val parsed = StrictJson.parse(valid) as StrictJsonValue.StringValue
        assertEquals("🌍", parsed.value)
    }

    @Test
    fun acceptsEscapedControlCharacters() {
        val parsed = StrictJson.parse(""""a\nb\tc"""") as StrictJsonValue.StringValue
        assertEquals("a\nb\tc", parsed.value)
    }

    @Test
    fun enforcesUtf8ByteLimit() {
        rejects("""{"a":1}""", maxBytes = 6)
        val parsed = StrictJson.parse(
            """{"a":1}""",
            maxBytes = 7
        ) as StrictJsonValue.ObjectValue
        assertTrue(parsed.members.containsKey("a"))
    }

    @Test
    fun rejectsEmptyAndIncompleteInput() {
        rejects("")
        rejects("{")
        rejects("[")
        rejects("\"unfinished")
        rejects("tru")
    }
}
