package dev.bosz.ceilingcanvas.render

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
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.fail
import org.junit.Test

class RenderTest {
    private fun expectFailure(block: () -> Unit) {
        try {
            block()
        } catch (e: IllegalArgumentException) {
            return
        }
        fail("Mong đợi IllegalArgumentException")
    }

    private fun sample(): Document {
        val tokens = TokenSet()
            .with("color.primary", TokenValue.ColorToken(ColorArgb.fromHex("#1E88E5")))
            .with("space.m", TokenValue.DimensionToken(16f))
        val rect = RectNode(NodeId("n2"), "Nút", Rect(20f, 40f, 200f, 100f), Paint.TokenRef("color.primary"), Dim.Ref("space.m"))
        val text = TextNode(NodeId("n3"), "Tiêu đề", Rect(24f, 48f, 120f, 24f), "Xin chào", Paint.Solid(ColorArgb.BLACK), Dim.Fixed(18f))
        val frame = Frame(NodeId("n1"), "Màn hình", Rect(100f, 200f, 394f, 853f), Paint.Solid(ColorArgb.WHITE), listOf(rect, text))
        return Document(name = "R", frames = listOf(frame), tokens = tokens, nextSeq = 4L)
    }

    @Test
    fun viewportRoundTrip() {
        val vp = Viewport(2.5f, 30f, -12f)
        assertEquals(7.25f, vp.screenToWorldX(vp.worldToScreenX(7.25f)), 1e-4f)
        assertEquals(-3.5f, vp.screenToWorldY(vp.worldToScreenY(-3.5f)), 1e-4f)
    }

    @Test
    fun zoomKeepsFocalPointFixed() {
        val vp = Viewport(1.3f, 15f, 40f)
        val wx = vp.screenToWorldX(200f)
        val wy = vp.screenToWorldY(300f)
        val z = vp.zoomAt(2f, 200f, 300f)
        assertEquals(2.6f, z.scale, 1e-4f)
        assertEquals(200f, z.worldToScreenX(wx), 1e-3f)
        assertEquals(300f, z.worldToScreenY(wy), 1e-3f)
    }

    @Test
    fun zoomClampsScale() {
        assertEquals(Viewport.MAX_SCALE, Viewport().zoomAt(1000f, 0f, 0f).scale, 0f)
        assertEquals(Viewport.MIN_SCALE, Viewport().zoomAt(1e-6f, 0f, 0f).scale, 0f)
    }

    @Test
    fun viewportRejectsInvalidInput() {
        expectFailure { Viewport(0f) }
        expectFailure { Viewport(Float.NaN) }
        expectFailure { Viewport(100f) }
        expectFailure { Viewport().zoomAt(0f, 0f, 0f) }
        expectFailure { Viewport().zoomAt(-1f, 0f, 0f) }
        expectFailure { Viewport().panBy(Float.NaN, 0f) }
    }

    @Test
    fun panByMovesOffsetOnly() {
        val v = Viewport(2f).panBy(5f, -3f)
        assertEquals(2f, v.scale, 0f)
        assertEquals(5f, v.offsetX, 0f)
        assertEquals(-3f, v.offsetY, 0f)
    }

    @Test
    fun drawListOrderAndAbsoluteCoordinates() {
        val ops = buildDrawList(sample())
        assertEquals(listOf(NodeId("n1"), NodeId("n2"), NodeId("n3")), ops.map { it.id })
        val f = ops[0] as DrawOp.FillRect
        assertEquals(100f, f.x, 0f)
        assertEquals(200f, f.y, 0f)
        assertEquals(394f, f.width, 0f)
        assertEquals(853f, f.height, 0f)
        val r = ops[1] as DrawOp.FillRect
        assertEquals(120f, r.x, 0f)
        assertEquals(240f, r.y, 0f)
        val t = ops[2] as DrawOp.Text
        assertEquals(124f, t.x, 0f)
        assertEquals(248f, t.y, 0f)
    }

    @Test
    fun drawListResolvesTokens() {
        val ops = buildDrawList(sample())
        val r = ops[1] as DrawOp.FillRect
        assertEquals(ColorArgb.fromHex("#1E88E5"), r.color)
        assertEquals(16f, r.cornerRadius, 0f)
        val t = ops[2] as DrawOp.Text
        assertEquals(18f, t.fontSize, 0f)
        assertEquals("Xin chào", t.text)
        assertEquals(ColorArgb.BLACK, t.color)
    }

    @Test
    fun unresolvedTokensUseFallbacksAndNullFillIsSkipped() {
        val d = sample().copy(tokens = TokenSet())
        val r = buildDrawList(d)[1] as DrawOp.FillRect
        assertEquals(MISSING_COLOR, r.color)
        assertEquals(0f, r.cornerRadius, 0f)
        val text = TextNode(NodeId("n3"), "t", Rect(0f, 0f, 10f, 10f), "a", Paint.Solid(ColorArgb.BLACK), Dim.Ref("nope"))
        val rect = RectNode(NodeId("n2"), "r", Rect(0f, 0f, 10f, 10f), Paint.Solid(ColorArgb.WHITE))
        val frame = Frame(NodeId("n1"), "f", Rect(0f, 0f, 50f, 50f), null, listOf(rect, text))
        val ops = buildDrawList(Document(name = "x", frames = listOf(frame), nextSeq = 4L))
        assertEquals(listOf(NodeId("n2"), NodeId("n3")), ops.map { it.id })
        assertEquals(DEFAULT_FONT_SIZE, (ops[1] as DrawOp.Text).fontSize, 0f)
    }

    @Test
    fun absoluteBoundsOfNestedNodes() {
        val d = sample()
        assertEquals(Rect(120f, 240f, 200f, 100f), absoluteBounds(d, NodeId("n2")))
        assertEquals(Rect(100f, 200f, 394f, 853f), absoluteBounds(d, NodeId("n1")))
        assertNull(absoluteBounds(d, NodeId("n404")))
    }

    @Test
    fun hitTestReturnsTopmostNode() {
        val d = sample()
        assertEquals(NodeId("n3"), hitTest(d, 130f, 250f))
        assertEquals(NodeId("n2"), hitTest(d, 300f, 300f))
        assertEquals(NodeId("n1"), hitTest(d, 110f, 210f))
        assertNull(hitTest(d, 50f, 50f))
    }

    @Test
    fun hitTestBoundaryIsInclusive() {
        val d = sample()
        assertEquals(NodeId("n1"), hitTest(d, 100f, 200f))
        assertEquals(NodeId("n1"), hitTest(d, 494f, 1053f))
        assertNull(hitTest(d, 494.1f, 1053f))
    }

    @Test
    fun hitTestScreenAppliesViewport() {
        val d = sample()
        val vp = Viewport(2f, 10f, 20f)
        assertEquals(NodeId("n2"), hitTestScreen(d, vp, 610f, 620f))
        assertNull(hitTestScreen(d, vp, 5f, 5f))
    }
}
