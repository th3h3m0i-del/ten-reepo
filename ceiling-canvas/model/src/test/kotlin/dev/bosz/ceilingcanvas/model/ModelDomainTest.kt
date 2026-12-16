package dev.bosz.ceilingcanvas.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

class ModelDomainTest {
    private fun expectFailure(block: () -> Unit) {
        try {
            block()
        } catch (e: IllegalArgumentException) {
            return
        }
        fail("Mong đợi IllegalArgumentException (ModelException)")
    }

    private fun sampleDoc(): Document {
        val tokens = TokenSet()
            .with("color.primary", TokenValue.ColorToken(ColorArgb.fromHex("#1E88E5")))
            .with("space.m", TokenValue.DimensionToken(16f))
        var d = Document(name = "Mẫu", tokens = tokens)
        val (frameId, d1) = d.allocateId()
        d = d1.insert(Frame(frameId, "Màn hình chính", Rect(0f, 0f, 394f, 853f), Paint.Solid(ColorArgb.WHITE)), parent = null)
        val (rectId, d2) = d.allocateId()
        d = d2.insert(
            RectNode(rectId, "Nút", Rect(20.5f, 40f, 200f, 100f), Paint.TokenRef("color.primary"), Dim.Ref("space.m")),
            parent = frameId,
        )
        val (textId, d3) = d.allocateId()
        d = d3.insert(
            TextNode(textId, "Tiêu đề \"A\"\n", Rect(24f, 48f, 120f, 24f), "Xin chào", Paint.Solid(ColorArgb.BLACK), Dim.Fixed(18f)),
            parent = frameId,
        )
        return d
    }

    @Test
    fun rectRejectsInvalidSizes() {
        expectFailure { Rect(0f, 0f, -1f, 10f) }
        expectFailure { Rect(Float.NaN, 0f, 1f, 1f) }
        expectFailure { Dim.Fixed(-1f) }
        expectFailure { NodeId(" ") }
    }

    @Test
    fun colorHexRoundTrip() {
        for (h in listOf("#FF8800", "#1E88E580", "#000000", "#FFFFFF")) {
            assertEquals(h, ColorArgb.fromHex(h).toHex())
        }
        assertEquals("#FFFFFF", ColorArgb.WHITE.toHex())
        assertEquals(ColorArgb.rgb(30, 136, 229), ColorArgb.fromHex("#1E88E5"))
        expectFailure { ColorArgb.fromHex("red") }
        expectFailure { ColorArgb.fromHex("#12345") }
    }

    @Test
    fun allocateIdIsDeterministic() {
        val d = Document(name = "x")
        val (a, d1) = d.allocateId()
        val (b, d2) = d1.allocateId()
        assertEquals(NodeId("n1"), a)
        assertEquals(NodeId("n2"), b)
        assertEquals(1L, d.nextSeq)
        assertEquals(3L, d2.nextSeq)
        assertEquals(a, d.allocateId().first)
    }

    @Test
    fun insertFindUpdateRemove() {
        val d = sampleDoc()
        assertEquals(3, d.allNodes().size)
        assertEquals(2, d.frames.single().children.size)
        val rect = d.find(NodeId("n2")) as RectNode
        assertEquals(Rect(20.5f, 40f, 200f, 100f), rect.bounds)
        assertEquals(NodeId("n1"), d.parentOf(NodeId("n2"))?.id)
        assertNull(d.parentOf(NodeId("n1")))
        val moved = d.update(NodeId("n2")) { n -> (n as RectNode).copy(bounds = n.bounds.movedBy(10f, -5f)) }
        assertEquals(Rect(30.5f, 35f, 200f, 100f), (moved.find(NodeId("n2")) as RectNode).bounds)
        val removed = moved.remove(NodeId("n2"))
        assertNull(removed.find(NodeId("n2")))
        assertEquals(1, removed.frames.single().children.size)
        val inserted = d.insert(RectNode(NodeId("n9"), "đáy", Rect(0f, 0f, 1f, 1f)), NodeId("n1"), 0)
        assertEquals(NodeId("n9"), (inserted.find(NodeId("n1")) as Frame).children.first().id)
    }

    @Test
    fun operationsDoNotMutateOriginal() {
        val before = sampleDoc()
        before.remove(NodeId("n3"))
        before.update(NodeId("n2")) { n -> (n as RectNode).copy(name = "Đổi tên") }
        before.insert(RectNode(NodeId("n9"), "x", Rect(0f, 0f, 1f, 1f)), NodeId("n1"))
        assertEquals(sampleDoc(), before)
    }

    @Test
    fun insertRejectsInvalidRequests() {
        val d = sampleDoc()
        val r = RectNode(NodeId("n9"), "x", Rect(0f, 0f, 1f, 1f))
        expectFailure { d.insert(RectNode(NodeId("n2"), "trùng", Rect(0f, 0f, 1f, 1f)), NodeId("n1")) }
        expectFailure { d.insert(r, null) }
        expectFailure { d.insert(r, NodeId("n2")) }
        expectFailure { d.insert(r, NodeId("n404")) }
        expectFailure { d.insert(r, NodeId("n1"), 99) }
        expectFailure { d.update(NodeId("n2")) { n -> (n as RectNode).copy(id = NodeId("zzz")) } }
        expectFailure { d.remove(NodeId("n404")) }
    }

    @Test
    fun tokenResolution() {
        val d = sampleDoc()
        assertEquals(ColorArgb.fromHex("#1E88E5"), d.resolveColor(Paint.TokenRef("color.primary")))
        assertNull(d.resolveColor(Paint.TokenRef("color.missing")))
        assertNull(d.resolveColor(Paint.TokenRef("space.m")))
        assertNull(d.resolveColor(null))
        assertEquals(16f, d.resolveDim(Dim.Ref("space.m")))
        assertEquals(18f, d.resolveDim(Dim.Fixed(18f)))
        assertNull(d.resolveDim(Dim.Ref("color.primary")))
        expectFailure { TokenSet().with("Color.Primary", TokenValue.DimensionToken(1f)) }
    }

    @Test
    fun validateReportsProblems() {
        assertTrue(sampleDoc().validate().isEmpty())
        val badSeq = sampleDoc().copy(nextSeq = 2L)
        assertTrue(badSeq.validate().any { it.contains("nextSeq") })
        val noTokens = sampleDoc().copy(tokens = TokenSet())
        assertTrue(noTokens.validate().any { it.contains("color.primary") })
        assertTrue(noTokens.validate().any { it.contains("space.m") })
        val f = sampleDoc().frames.single()
        val dup = sampleDoc().copy(frames = listOf(f, f))
        assertTrue(dup.validate().any { it.contains("ID trùng") })
    }

    @Test
    fun jsonIsDeterministic() {
        val a = sampleDoc()
        val reordered = a.copy(
            tokens = TokenSet(
                linkedMapOf<String, TokenValue>(
                    "space.m" to TokenValue.DimensionToken(16f),
                    "color.primary" to TokenValue.ColorToken(ColorArgb.fromHex("#1E88E5")),
                ),
            ),
        )
        assertEquals(DocumentJson.encode(a), DocumentJson.encode(reordered))
        assertEquals(DocumentJson.encode(a), DocumentJson.encode(a))
    }

    @Test
    fun jsonRoundTripPreservesDocument() {
        val a = sampleDoc()
        val json = DocumentJson.encode(a)
        val b = DocumentJson.decode(json)
        assertEquals(a, b)
        assertEquals(json, DocumentJson.encode(b))
        assertTrue(json.contains("Tiêu đề \\\"A\\\"\\n"))
    }

    @Test
    fun jsonNumbersAreCanonical() {
        assertEquals("20", DocumentJson.num(20f))
        assertEquals("0.5", DocumentJson.num(0.5f))
        assertEquals("-3", DocumentJson.num(-3f))
        assertEquals("20.5", DocumentJson.num(20.5f))
        assertEquals(1.0e-5f, DocumentJson.num(1.0e-5f).toFloat(), 0f)
        expectFailure { DocumentJson.num(Float.POSITIVE_INFINITY) }
    }

    @Test
    fun jsonDecodeRejectsBadInput() {
        val json = DocumentJson.encode(sampleDoc())
        expectFailure { DocumentJson.decode("") }
        expectFailure { DocumentJson.decode("[]") }
        expectFailure { DocumentJson.decode("{\"schema\":1") }
        expectFailure { DocumentJson.decode(json + " x") }
        expectFailure { DocumentJson.decode(json.replace("\"schema\":1", "\"schema\":2")) }
        expectFailure { DocumentJson.decode(json.replace("#1E88E5", "xanh")) }
        expectFailure { DocumentJson.decode(json.replace("\"type\":\"rect\"", "\"type\":\"circle\"")) }
        expectFailure { DocumentJson.decode(json.replace("\"token\":\"color.primary\"", "\"token\":\"color.nope\"")) }
    }
}
