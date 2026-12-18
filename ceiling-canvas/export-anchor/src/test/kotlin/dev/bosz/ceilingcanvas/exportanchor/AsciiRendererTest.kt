package dev.bosz.ceilingcanvas.exportanchor

import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Node
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TextNode
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AsciiRendererTest {
    private fun document(
        frames: List<Frame> = emptyList(),
        name: String = "ASCII test",
    ) = Document(
        name = name,
        frames = frames,
        nextSeq = 10_000L,
    )

    private fun frame(
        id: String = "root",
        bounds: Rect = Rect(0f, 0f, 48f, 96f),
        children: List<Node> = emptyList(),
    ) = Frame(
        id = NodeId(id),
        name = "Frame $id",
        bounds = bounds,
        children = children,
    )

    private fun rect(
        id: String,
        bounds: Rect,
        name: String = "Rect $id",
    ) = RectNode(
        id = NodeId(id),
        name = name,
        bounds = bounds,
    )

    private fun expectRenderFailure(block: () -> Unit) {
        try {
            block()
            throw AssertionError("Expected AsciiRenderException")
        } catch (_: AsciiRenderException) {
            // Expected rejection.
        }
    }

    @Test
    fun emptyDocumentProducesEmptyMapAndNotice() {
        val result = AsciiRenderer.render(document())

        assertEquals(1, result.rows)
        assertEquals(0, result.nodeCount)
        assertEquals(96, result.grid.length)
        assertEquals("..".repeat(48), result.grid)
        assertTrue(result.legend.contains("Tài liệu rỗng"))
    }

    @Test
    fun outputIsDeterministicAndGridHasNinetySixAsciiColumns() {
        val doc = document(frames = listOf(frame()))
        val first = AsciiRenderer.render(doc)
        val second = AsciiRenderer.render(doc)

        assertEquals(first, second)
        assertEquals(48, first.rows)
        assertEquals(1, first.nodeCount)
        assertEquals(96, first.grid.substringBefore('\n').length)
        assertTrue(first.grid.all { it.code < 128 })
        assertEquals("00", first.grid.substring(48, 50))
    }

    @Test
    fun nestedChildUsesAccumulatedWorldCoordinates() {
        val child = rect("child", Rect(5f, 6f, 10f, 10f))
        val parent = frame(
            bounds = Rect(100f, 200f, 40f, 40f),
            children = listOf(child),
        )

        val result = AsciiRenderer.render(document(frames = listOf(parent)))

        assertTrue(
            result.legend.contains(
                "01\tRECT\t\"child\"\t\"Rect child\"\t[105.0,206.0,10.0,10.0]"
            )
        )
    }

    @Test
    fun childOutsideFrameIsIncludedInUnionAndLegend() {
        val child = rect("outside", Rect(100f, 0f, 10f, 10f))
        val parent = frame(
            bounds = Rect(0f, 0f, 10f, 10f),
            children = listOf(child),
        )

        val result = AsciiRenderer.render(document(frames = listOf(parent)))

        assertTrue(result.legend.contains("\"outside\""))
        assertTrue(result.legend.contains("[100.0,0.0,10.0,10.0]"))
        assertTrue(result.rows >= 1)
    }

    @Test
    fun laterNodesOverwriteEarlierNodes() {
        val first = rect("first", Rect(0f, 0f, 48f, 96f))
        val second = rect("second", Rect(0f, 0f, 48f, 96f))
        val parent = frame(children = listOf(first, second))

        val result = AsciiRenderer.render(document(frames = listOf(parent)))

        // Root=00, first child=01, later child=02.
        val centerRow = 24
        val centerColumn = 24
        val offset = centerColumn * 2
        assertEquals("02", result.grid.lines()[centerRow].substring(offset, offset + 2))
    }

    @Test
    fun tinyNodeUsesNearestCellAndTieBreaksByLowerRowThenColumn() {
        val tiny = rect("tiny", Rect(24f, 48f, 0f, 0f))
        val parent = frame(children = listOf(tiny))

        val result = AsciiRenderer.render(document(frames = listOf(parent)))

        // Four centers are equally distant. Lower row and then lower column wins.
        val chosen = result.grid.lines()[23].substring(23 * 2, 23 * 2 + 2)
        assertEquals("01", chosen)
    }

    @Test
    fun textContentIsNotRenderedIntoGridOrLegend() {
        val text = TextNode(
            id = NodeId("text"),
            name = "Caption",
            bounds = Rect(2f, 2f, 20f, 10f),
            text = "SECRET_TEXT_CONTENT",
        )
        val parent = frame(children = listOf(text))

        val result = AsciiRenderer.render(document(frames = listOf(parent)))

        assertFalse(result.grid.contains("SECRET_TEXT_CONTENT"))
        assertFalse(result.legend.contains("SECRET_TEXT_CONTENT"))
        assertTrue(result.legend.contains("\"Caption\""))
        assertTrue(result.legend.contains("\"text\""))
    }

    @Test
    fun zeroWidthAndHeightUnionUsesOneRowAndStableFallback() {
        val zero = frame(bounds = Rect(5f, 7f, 0f, 0f))

        val result = AsciiRenderer.render(document(frames = listOf(zero)))

        assertEquals(1, result.rows)
        assertEquals(96, result.grid.length)
        assertEquals("00", result.grid.substring(0, 2))
    }

    @Test
    fun rejectsMoreThanTwoHundredRowsWithoutTruncation() {
        val tall = frame(bounds = Rect(0f, 0f, 48f, 802f))

        expectRenderFailure {
            AsciiRenderer.render(document(frames = listOf(tall)))
        }
    }

    @Test
    fun rejectsMoreThanFiveHundredNodes() {
        val children = (1..500).map { index ->
            rect("child-$index", Rect(0f, 0f, 1f, 1f))
        }
        val parent = frame(children = children)

        expectRenderFailure {
            AsciiRenderer.render(document(frames = listOf(parent)))
        }
    }

    @Test
    fun rejectsFrameDepthGreaterThanEight() {
        var nested: Node = rect("leaf", Rect(0f, 0f, 1f, 1f))
        for (index in 9 downTo 1) {
            nested = Frame(
                id = NodeId("frame-$index"),
                name = "Frame $index",
                bounds = Rect(0f, 0f, 10f, 10f),
                children = listOf(nested),
            )
        }

        expectRenderFailure {
            AsciiRenderer.render(document(frames = listOf(nested as Frame)))
        }
    }

    @Test
    fun labelsAreUniqueAndContinueInBase36() {
        val children = (1..40).map { index ->
            rect("child-$index", Rect(0f, 0f, 1f, 1f))
        }
        val result = AsciiRenderer.render(
            document(frames = listOf(frame(children = children)))
        )

        assertEquals(41, result.nodeCount)
        assertTrue(result.legend.contains("\n10\tRECT\t"))
        assertTrue(result.legend.contains("\n12\tRECT\t"))
    }

    @Test
    fun legendEscapesNamesAndKeepsUtf8() {
        val named = Frame(
            id = NodeId("vn"),
            name = "Khung \"chính\"\nViệt",
            bounds = Rect(0f, 0f, 48f, 96f),
        )

        val result = AsciiRenderer.render(document(frames = listOf(named)))

        assertTrue(result.legend.contains("Khung"))
        assertTrue(result.legend.contains("\\\"chính\\\""))
        assertTrue(result.legend.contains("\\nViệt"))
        assertTrue(result.text.contains("NHÃN"))
    }
}
