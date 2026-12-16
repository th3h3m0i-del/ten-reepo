package dev.bosz.ceilingcanvas.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

class JsonApiTest {
    private fun expectFailure(block: () -> Unit) {
        try {
            block()
        } catch (e: IllegalArgumentException) {
            return
        }
        fail("Mong đợi IllegalArgumentException (ModelException)")
    }

    private fun sampleFrame(): Frame = Frame(
        NodeId("n1"),
        "Màn hình",
        Rect(0f, 0f, 394f, 853f),
        Paint.Solid(ColorArgb.WHITE),
        listOf(
            RectNode(NodeId("n2"), "Nút", Rect(20.5f, 40f, 200f, 100f), Paint.TokenRef("color.primary"), Dim.Ref("space.m")),
            TextNode(NodeId("n3"), "Tiêu đề", Rect(24f, 48f, 120f, 24f), "Xin \"chào\"\n", Paint.Solid(ColorArgb.BLACK), Dim.Fixed(18f)),
        ),
    )

    @Test
    fun nodeRoundTripKeepsNodeAndIsDeterministic() {
        val frame = sampleFrame()
        val json = DocumentJson.encodeNode(frame)
        val back = DocumentJson.decodeNode(DocumentJson.parseObject(json))
        assertEquals(frame, back)
        assertEquals(json, DocumentJson.encodeNode(back))
    }

    @Test
    fun leafNodesRoundTrip() {
        val rect = RectNode(NodeId("n9"), "Nút", Rect(1.5f, 2f, 3f, 4f), null, Dim.Fixed(8f))
        val text = TextNode(NodeId("n10"), "Chữ", Rect(0f, 0f, 10f, 10f), "A", Paint.TokenRef("color.primary"), Dim.Ref("space.m"))
        for (n in listOf(rect, text)) {
            val back = DocumentJson.decodeNode(DocumentJson.parseObject(DocumentJson.encodeNode(n)))
            assertEquals(n, back)
        }
    }

    @Test
    fun paintRoundTrip() {
        val paints = listOf<Paint?>(
            null,
            Paint.Solid(ColorArgb.fromHex("#1E88E5")),
            Paint.Solid(ColorArgb.fromHex("#11223344")),
            Paint.TokenRef("color.primary"),
        )
        for (p in paints) {
            val wrapped = DocumentJson.parseObject("{\"p\":" + DocumentJson.encodePaint(p) + "}")
            assertEquals(p, DocumentJson.decodePaint(wrapped.raw("p")))
        }
    }

    @Test
    fun nodeJsonIsEmbeddedInDocumentJson() {
        val frame = sampleFrame()
        val doc = Document(name = "x", frames = listOf(frame))
        assertTrue(DocumentJson.encode(doc).contains(DocumentJson.encodeNode(frame)))
    }

    @Test
    fun quoteEscapesSpecialCharacters() {
        assertEquals("\"a\\\"b\\\\c\\n\\t\"", DocumentJson.quote("a\"b\\c\n\t"))
    }

    @Test
    fun numberFormatting() {
        assertEquals("20", DocumentJson.number(20f))
        assertEquals("20.5", DocumentJson.number(20.5f))
        assertEquals("0", DocumentJson.number(-0f))
        assertEquals("1.0E7", DocumentJson.number(1.0e7f))
        expectFailure { DocumentJson.number(Float.NaN) }
    }

    @Test
    fun parseErrors() {
        expectFailure { DocumentJson.parseObject("[]") }
        expectFailure { DocumentJson.parseObject("") }
        expectFailure { DocumentJson.parseObject("{") }
        expectFailure { DocumentJson.parseObject("{\"a\":1} x") }
        expectFailure { DocumentJson.parseArray("{}") }
        expectFailure { DocumentJson.parseArray("[1]") }
    }

    @Test
    fun decodeNodeErrors() {
        expectFailure {
            DocumentJson.decodeNode(
                DocumentJson.parseObject("{\"type\":\"circle\",\"id\":\"n1\",\"name\":\"x\",\"x\":0,\"y\":0,\"w\":1,\"h\":1}"),
            )
        }
        expectFailure { DocumentJson.decodeNode(DocumentJson.parseObject("{\"type\":\"rect\",\"name\":\"x\"}")) }
    }

    @Test
    fun jsonObjectOptionalAccessors() {
        val o = DocumentJson.parseObject("{\"a\":null,\"b\":5,\"c\":\"s\"}")
        assertNull(o.strOrNull("a"))
        assertNull(o.longOrNull("a"))
        assertEquals(5L, o.longOrNull("b"))
        assertEquals("s", o.strOrNull("c"))
        assertNull(o.strOrNull("zzz"))
        assertTrue(o.has("a"))
        assertFalse(o.has("zzz"))
    }
}
