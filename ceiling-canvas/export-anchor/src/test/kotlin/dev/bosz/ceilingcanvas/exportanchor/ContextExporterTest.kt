package dev.bosz.ceilingcanvas.exportanchor

import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TokenSet
import dev.bosz.ceilingcanvas.model.TokenValue
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.nio.charset.StandardCharsets
import java.security.MessageDigest

class ContextExporterTest {
    private fun baseDocument(
        name: String = "Context test",
        frames: List<Frame> = emptyList(),
        tokens: TokenSet = TokenSet(),
    ) = Document(
        name = name,
        frames = frames,
        tokens = tokens,
        nextSeq = 1000L,
    )

    private fun frame(
        id: String = "root",
        name: String = "Root",
        bounds: Rect = Rect(0f, 0f, 100f, 100f),
        children: List<dev.bosz.ceilingcanvas.model.Node> = emptyList(),
    ) = Frame(NodeId(id), name, bounds, children = children)

    private fun expectExportFailure(block: () -> Unit) {
        try {
            block()
            throw AssertionError("Expected ContextExportException")
        } catch (_: ContextExportException) {
            // Expected rejection.
        }
    }

    private fun sha256(value: String): String {
        val digest = MessageDigest.getInstance("SHA-256")
            .digest(value.toByteArray(StandardCharsets.UTF_8))
        return digest.joinToString("") { "%02x".format(it.toInt() and 0xff) }
    }

    @Test
    fun exportIsDeterministicAndUsesContractIdentity() {
        val document = baseDocument(
            frames = listOf(frame()),
        )

        val first = ContextExporter.export("project-123", document)
        val second = ContextExporter.export("project-123", document)

        assertEquals(first.json, second.json)
        assertEquals(first.contextId, second.contextId)
        assertEquals(first.documentFingerprint, second.documentFingerprint)

        val documentJson = dev.bosz.ceilingcanvas.model.DocumentJson.encode(document)
        assertEquals("sha256:${sha256(documentJson)}", first.documentFingerprint)

        val expectedContextId = "ctx-sha256:" + sha256(
            "ceiling-canvas.context.v1\nproject-123\n${first.documentFingerprint}"
        )
        assertEquals(expectedContextId, first.contextId)
        assertTrue(first.json.startsWith("{\"schema\":\"ceiling-canvas.context\",\"version\":1,"))
        assertTrue(first.json.contains("\"document\":$documentJson}"))
        assertEquals(first.json.toByteArray(StandardCharsets.UTF_8).size, first.utf8Bytes)
    }

    @Test
    fun projectIdMustNotBeBlank() {
        expectExportFailure {
            ContextExporter.export(" \n\t ", baseDocument())
        }
    }

    @Test
    fun fullDocumentAndTokensArePreserved() {
        val tokens = TokenSet(
            mapOf(
                "color.primary" to TokenValue.ColorToken(
                    dev.bosz.ceilingcanvas.model.ColorArgb.fromHex("#3366CC")
                ),
                "space.medium" to TokenValue.DimensionToken(12f),
            )
        )
        val child = RectNode(
            id = NodeId("child"),
            name = "Card",
            bounds = Rect(4f, 5f, 60f, 30f),
        )
        val document = baseDocument(
            name = "Full document",
            frames = listOf(frame(children = listOf(child))),
            tokens = tokens,
        )

        val exported = ContextExporter.export("project-1", document)

        assertTrue(exported.json.contains("\"name\":\"Full document\""))
        assertTrue(exported.json.contains("\"id\":\"child\""))
        assertTrue(exported.json.contains("\"color.primary\""))
        assertTrue(exported.json.contains("\"space.medium\""))
    }

    @Test
    fun rejectsMoreThanFiveHundredNodes() {
        val children = (1..500).map { index ->
            RectNode(
                id = NodeId("child-$index"),
                name = "Child $index",
                bounds = Rect(0f, 0f, 1f, 1f),
            )
        }
        val document = baseDocument(
            frames = listOf(frame(children = children)),
        )

        expectExportFailure {
            ContextExporter.export("project-1", document)
        }
    }

    @Test
    fun rejectsMoreThanTwoHundredFiftySixTokens() {
        val entries = (1..257).associate { index ->
            "space.t$index" to TokenValue.DimensionToken(index.toFloat())
        }
        val document = baseDocument(tokens = TokenSet(entries))

        expectExportFailure {
            ContextExporter.export("project-1", document)
        }
    }

    @Test
    fun rejectsFrameDepthGreaterThanEight() {
        var nested: dev.bosz.ceilingcanvas.model.Node =
            RectNode(NodeId("leaf"), "Leaf", Rect(0f, 0f, 1f, 1f))

        for (index in 9 downTo 1) {
            nested = Frame(
                id = NodeId("frame-$index"),
                name = "Frame $index",
                bounds = Rect(0f, 0f, 10f, 10f),
                children = listOf(nested),
            )
        }

        val document = baseDocument(frames = listOf(nested as Frame))

        expectExportFailure {
            ContextExporter.export("project-1", document)
        }
    }

    @Test
    fun rejectsPayloadLargerThanOneMebibyteWithoutTruncation() {
        val document = baseDocument(name = "x".repeat(1_100_000))

        expectExportFailure {
            ContextExporter.export("project-1", document)
        }
    }

    @Test
    fun rejectsInvalidDocument() {
        val duplicate = frame(
            id = "same",
            children = listOf(
                RectNode(NodeId("same"), "Duplicate", Rect(0f, 0f, 1f, 1f))
            ),
        )
        val document = baseDocument(frames = listOf(duplicate))

        expectExportFailure {
            ContextExporter.export("project-1", document)
        }
    }

    @Test
    fun fingerprintChangesWhenDocumentChanges() {
        val first = ContextExporter.export(
            "project-1",
            baseDocument(name = "A"),
        )
        val second = ContextExporter.export(
            "project-1",
            baseDocument(name = "B"),
        )

        assertFalse(first.documentFingerprint == second.documentFingerprint)
        assertFalse(first.contextId == second.contextId)
    }
}
