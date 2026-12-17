package dev.bosz.ceilingcanvas.proposal

import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Paint
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

class ScenarioParserTest {
    private fun validScenario(): String = """
        {
          "schema": "ceiling-canvas.scenario",
          "version": 1,
          "base": {
            "contextId": "ctx-sha256:abc",
            "documentFingerprint": "sha256:def"
          },
          "operations": [
            {
              "name": "create",
              "arguments": {
                "alias": "root",
                "type": "frame",
                "name": "Root",
                "parent": null,
                "bounds": {"x": 0, "y": 0, "width": 500, "height": 400},
                "fill": {"solid": "#112233"}
              }
            },
            {
              "name": "create",
              "arguments": {
                "alias": "card",
                "type": "rect",
                "name": "Card",
                "parent": {"alias": "root"},
                "bounds": {"x": 12, "y": 16, "width": 280, "height": 120},
                "fill": null,
                "cornerRadius": {"dp": 12}
              }
            },
            {
              "name": "create",
              "arguments": {
                "alias": "label",
                "type": "text",
                "name": "Label",
                "parent": {"alias": "root"},
                "bounds": {"x": 20, "y": 24, "width": 100, "height": 32},
                "text": "Hello",
                "color": {"solid": "#AABBCCFF"},
                "fontSize": {"dp": 16}
              }
            },
            {"name": "move", "arguments": {"target": {"alias": "card"}, "x": 32, "y": 40}},
            {"name": "resize", "arguments": {"target": {"id": "n1"}, "width": 300, "height": 140}},
            {"name": "paint", "arguments": {"target": {"id": "n1"}, "paint": {"solid": "#3366CC"}}},
            {"name": "delete", "arguments": {"target": {"alias": "label"}}}
          ]
        }
    """.trimIndent()

    private fun rejects(input: String) {
        try {
            ScenarioParser.parse(input)
        } catch (_: ScenarioParseException) {
            return
        }
        fail("Scenario đáng lẽ phải bị từ chối")
    }

    @Test
    fun parsesAllFiveOperationKindsAndThreeCreateNodeKinds() {
        val proposal = ScenarioParser.parse(validScenario())

        assertEquals("ctx-sha256:abc", proposal.base.contextId)
        assertEquals("sha256:def", proposal.base.documentFingerprint)
        assertEquals(7, proposal.operations.size)
        assertTrue(proposal.operations[0] is CreateOperation)
        assertTrue(proposal.operations[1] is CreateOperation)
        assertTrue(proposal.operations[2] is CreateOperation)
        assertTrue(proposal.operations[3] is MoveOperation)
        assertTrue(proposal.operations[4] is ResizeOperation)
        assertTrue(proposal.operations[5] is PaintOperation)
        assertTrue(proposal.operations[6] is DeleteOperation)

        val frame = (proposal.operations[0] as CreateOperation).node as ProposedFrame
        assertEquals("#112233", (frame.fill as Paint.Solid).color.toHex())

        val rect = (proposal.operations[1] as CreateOperation).node as ProposedRect
        assertEquals(12f, rect.cornerRadius.let { (it as dev.bosz.ceilingcanvas.model.Dim.Fixed).dp })

        val text = (proposal.operations[2] as CreateOperation).node as ProposedText
        assertEquals("Hello", text.text)
        assertEquals(ColorArgb.fromHex("#AABBCCFF"), (text.color as Paint.Solid).color)
    }

    @Test
    fun parsesTokenPaintAndDimensionReferencesWithoutResolvingThem() {
        val input = validScenario()
            .replace("\"fill\": null", "\"fill\": {\"token\": \"color.primary\"}")
            .replace("\"cornerRadius\": {\"dp\": 12}", "\"cornerRadius\": {\"token\": \"radius.medium\"}")
        val proposal = ScenarioParser.parse(input)
        val rect = (proposal.operations[1] as CreateOperation).node as ProposedRect

        assertTrue(rect.fill is Paint.TokenRef)
        assertTrue(rect.cornerRadius is dev.bosz.ceilingcanvas.model.Dim.Ref)
    }

    @Test
    fun rejectsUnknownRootField() {
        rejects(validScenario().replace(
            "\"version\": 1,",
            "\"version\": 1,\n  \"unexpected\": true,",
        ))
    }

    @Test
    fun rejectsUnknownNestedField() {
        rejects(validScenario().replace(
            "\"contextId\": \"ctx-sha256:abc\",",
            "\"contextId\": \"ctx-sha256:abc\",\n    \"extra\": 1,",
        ))
    }

    @Test
    fun rejectsMissingRequiredArgument() {
        rejects(validScenario().replace(
            "\"x\": 32, \"y\": 40",
            "\"x\": 32",
        ))
    }

    @Test
    fun rejectsUnsupportedVersionAndOperation() {
        rejects(validScenario().replace("\"version\": 1", "\"version\": 2"))
        rejects(validScenario().replace("\"name\": \"move\"", "\"name\": \"duplicate\""))
    }

    @Test
    fun rejectsInvalidNodeReferenceShape() {
        rejects(validScenario().replace(
            "\"parent\": null",
            "\"parent\": {\"id\": \"n1\", \"alias\": \"root\"}",
        ))
    }

    @Test
    fun rejectsFloatOverflowAndTextLimit() {
        rejects(validScenario().replace("\"x\": 0", "\"x\": 1e1000"))
        rejects(validScenario().replace(
            "\"text\": \"Hello\"",
            "\"text\": \"${"a".repeat(2_001)}\"",
        ))
    }

    @Test
    fun rejectsInvalidColorAndNegativeDimension() {
        rejects(validScenario().replace("#112233", "#12"))
        rejects(validScenario().replace("\"dp\": 12", "\"dp\": -1"))
    }

    @Test
    fun rejectsDuplicateJsonKeysAndTooManyOperations() {
        rejects(
            """{"schema":"ceiling-canvas.scenario","schema":"ceiling-canvas.scenario","version":1,"base":{"contextId":"ctx","documentFingerprint":"sha256:x"},"operations":[{"name":"delete","arguments":{"target":{"id":"n1"}}}]}"""
        )

        val operation = """{"name":"delete","arguments":{"target":{"id":"n1"}}}"""
        val many = List(101) { operation }.joinToString(",")
        rejects(
            """{"schema":"ceiling-canvas.scenario","version":1,"base":{"contextId":"ctx","documentFingerprint":"sha256:x"},"operations":[$many]}"""
        )
    }

    @Test
    fun rejectsScenarioOverUtf8ByteLimit() {
        rejects(" ".repeat(StrictJson.MAX_SCENARIO_BYTES + 1))
    }

    @Test
    fun preservesExistingIdAndAliasAsDifferentReferenceKinds() {
        val proposal = ScenarioParser.parse(validScenario())
        val move = proposal.operations[3] as MoveOperation
        val resize = proposal.operations[4] as ResizeOperation

        assertTrue(move.target is NodeRef.ScenarioAlias)
        assertEquals("card", (move.target as NodeRef.ScenarioAlias).alias)
        assertTrue(resize.target is NodeRef.ExistingId)
        assertEquals(NodeId("n1"), (resize.target as NodeRef.ExistingId).id)
    }
}
