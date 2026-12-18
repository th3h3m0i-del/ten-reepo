package dev.bosz.ceilingcanvas.proposal

import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Dim
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.DocumentJson
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Node
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TextNode
import dev.bosz.ceilingcanvas.model.TokenSet
import dev.bosz.ceilingcanvas.model.TokenValue
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.nio.charset.StandardCharsets
import java.security.MessageDigest

class ProposalValidatorTest {
    private val projectId = "project-test"

    private fun state(): EditorState {
        val root = Frame(
            id = NodeId("n1"),
            name = "Root",
            bounds = Rect(0f, 0f, 500f, 400f),
            children = listOf(
                RectNode(
                    id = NodeId("n2"),
                    name = "Existing rect",
                    bounds = Rect(10f, 10f, 100f, 80f),
                    fill = null,
                    cornerRadius = Dim.Fixed(4f),
                ),
                TextNode(
                    id = NodeId("n3"),
                    name = "Existing text",
                    bounds = Rect(20f, 20f, 100f, 30f),
                    text = "Original",
                    color = Paint.Solid(ColorArgb.BLACK),
                    fontSize = Dim.Fixed(14f),
                ),
            ),
        )
        val tokens = TokenSet(
            mapOf(
                "color.primary" to TokenValue.ColorToken(ColorArgb.fromHex("#3366CC")),
                "radius.negative" to TokenValue.DimensionToken(-2f),
            ),
        )
        return EditorState(
            Document(
                name = "Validator test",
                frames = listOf(root),
                tokens = tokens,
                nextSeq = 4L,
            ),
        )
    }

    private fun proposal(
        state: EditorState,
        operations: List<ProposalOperation>,
        projectId: String = this.projectId,
    ): ProposalV1 {
        val fingerprint = "sha256:" + sha256(DocumentJson.encode(state.document))
        val contextId = "ctx-sha256:" + sha256(
            "ceiling-canvas.context.v1\n$projectId\n$fingerprint",
        )
        return ProposalV1(
            base = ProposalBase(contextId, fingerprint),
            operations = operations,
        )
    }

    private fun sha256(value: String): String {
        val bytes = MessageDigest.getInstance("SHA-256")
            .digest(value.toByteArray(StandardCharsets.UTF_8))
        val digits = "0123456789abcdef"
        return buildString(bytes.size * 2) {
            bytes.forEach {
                val b = it.toInt() and 0xff
                append(digits[b ushr 4])
                append(digits[b and 0x0f])
            }
        }
    }

    private fun rejected(result: ValidationResult): ValidationResult.Rejected {
        assertTrue("Kết quả phải bị từ chối", result is ValidationResult.Rejected)
        return result as ValidationResult.Rejected
    }

    @Test
    fun validatesOrderedCommandsAndKeepsOriginalStateImmutable() {
        val original = state()
        val originalDocument = original.document
        val operations = listOf(
            CreateOperation(
                alias = "card",
                node = ProposedRect(
                    name = "Card",
                    bounds = Rect(30f, 40f, 180f, 90f),
                    fill = Paint.TokenRef("color.primary"),
                    cornerRadius = Dim.Fixed(8f),
                ),
                parent = NodeRef.ExistingId(NodeId("n1")),
                index = null,
            ),
            MoveOperation(NodeRef.ScenarioAlias("card"), 36f, 44f),
            ResizeOperation(NodeRef.ScenarioAlias("card"), 200f, 100f),
            PaintOperation(
                NodeRef.ScenarioAlias("card"),
                Paint.Solid(ColorArgb.fromHex("#AABBCC")),
            ),
            DeleteOperation(NodeRef.ScenarioAlias("card")),
        )

        val result = ProposalValidator.validate(
            projectId,
            original,
            proposal(original, operations),
        )

        assertTrue("Proposal hợp lệ phải được chấp nhận", result is ValidationResult.Validated)
        val validated = result as ValidationResult.Validated
        assertEquals(5, validated.commands.size)
        assertEquals(original, validated.baseState)
        assertEquals(originalDocument, original.document)
        assertEquals(NodeId("n4"), validated.aliases["card"])
        assertFalse(validated.candidateState.document.allNodes().any { it.id == NodeId("n4") })
        assertEquals(4L, original.document.nextSeq)
        assertEquals(5L, validated.candidateState.document.nextSeq)
    }

    @Test
    fun rejectsStaleFingerprintAndContextId() {
        val original = state()
        val valid = proposal(
            original,
            listOf(MoveOperation(NodeRef.ExistingId(NodeId("n2")), 12f, 12f)),
        )
        val stale = valid.copy(
            base = valid.base.copy(documentFingerprint = "sha256:stale"),
        )

        val result = rejected(ProposalValidator.validate(projectId, original, stale))

        assertEquals("$.base.documentFingerprint", result.path)
        assertEquals(null, result.operationIndex)
        assertEquals(original, state())
    }

    @Test
    fun rejectsExistingIdThatWasNotInOriginalContext() {
        val original = state()
        val input = proposal(
            original,
            listOf(MoveOperation(NodeRef.ExistingId(NodeId("n999")), 1f, 1f)),
        )

        val result = rejected(ProposalValidator.validate(projectId, original, input))

        assertEquals(0, result.operationIndex)
        assertTrue(result.message.contains("Context gốc"))
    }

    @Test
    fun rejectsForwardAliasReference() {
        val original = state()
        val input = proposal(
            original,
            listOf(
                MoveOperation(NodeRef.ScenarioAlias("later"), 1f, 1f),
                CreateOperation(
                    "later",
                    ProposedRect("Later", Rect(0f, 0f, 10f, 10f), null, Dim.Fixed(0f)),
                    NodeRef.ExistingId(NodeId("n1")),
                    null,
                ),
            ),
        )

        val result = rejected(ProposalValidator.validate(projectId, original, input))

        assertEquals(0, result.operationIndex)
        assertTrue(result.message.contains("chưa được create"))
        assertEquals(original, state())
    }

    @Test
    fun rejectsReferenceAfterAliasSubtreeWasDeleted() {
        val original = state()
        val input = proposal(
            original,
            listOf(
                CreateOperation(
                    "temporary",
                    ProposedFrame("Temporary", Rect(0f, 0f, 100f, 100f), null),
                    null,
                    null,
                ),
                DeleteOperation(NodeRef.ScenarioAlias("temporary")),
                MoveOperation(NodeRef.ScenarioAlias("temporary"), 2f, 2f),
            ),
        )

        val result = rejected(ProposalValidator.validate(projectId, original, input))

        assertEquals(2, result.operationIndex)
        assertTrue(result.message.contains("không còn tồn tại"))
        assertEquals(original, state())
    }

    @Test
    fun rejectsNonFrameParentAndInvalidAlias() {
        val original = state()
        val nonFrameParent = proposal(
            original,
            listOf(
                CreateOperation(
                    "child",
                    ProposedRect("Child", Rect(0f, 0f, 10f, 10f), null, Dim.Fixed(0f)),
                    NodeRef.ExistingId(NodeId("n2")),
                    null,
                ),
            ),
        )
        val invalidAlias = proposal(
            original,
            listOf(
                CreateOperation(
                    "Bad Alias",
                    ProposedRect("Child", Rect(0f, 0f, 10f, 10f), null, Dim.Fixed(0f)),
                    NodeRef.ExistingId(NodeId("n1")),
                    null,
                ),
            ),
        )

        assertTrue(
            rejected(ProposalValidator.validate(projectId, original, nonFrameParent))
                .message.contains("Frame"),
        )
        assertTrue(
            rejected(ProposalValidator.validate(projectId, original, invalidAlias))
                .message.contains("regex"),
        )
    }

    @Test
    fun rejectsNegativeResolvedDimensionToken() {
        val original = state()
        val input = proposal(
            original,
            listOf(
                CreateOperation(
                    "bad-radius",
                    ProposedRect(
                        "Bad radius",
                        Rect(0f, 0f, 20f, 20f),
                        null,
                        Dim.Ref("radius.negative"),
                    ),
                    NodeRef.ExistingId(NodeId("n1")),
                    null,
                ),
            ),
        )

        val result = rejected(ProposalValidator.validate(projectId, original, input))

        assertEquals(0, result.operationIndex)
        assertTrue(result.message.contains("0..1000"))
    }

    @Test
    fun rejectsNullPaintForText() {
        val original = state()
        val input = proposal(
            original,
            listOf(PaintOperation(NodeRef.ExistingId(NodeId("n3")), null)),
        )

        val result = rejected(ProposalValidator.validate(projectId, original, input))

        assertEquals(0, result.operationIndex)
        assertTrue(result.message.contains("Text"))
    }

    @Test
    fun rejectsBoundsBeyondContractLimits() {
        val original = state()
        val input = proposal(
            original,
            listOf(
                CreateOperation(
                    "too-far",
                    ProposedRect(
                        "Too far",
                        Rect(1_000_001f, 0f, 10f, 10f),
                        null,
                        Dim.Fixed(0f),
                    ),
                    NodeRef.ExistingId(NodeId("n1")),
                    null,
                ),
            ),
        )

        val result = rejected(ProposalValidator.validate(projectId, original, input))

        assertEquals(0, result.operationIndex)
        assertTrue(result.message.lowercase().contains("tọa độ"))
    }

    @Test
    fun rejectsCandidateAboveNodeLimit() {
        val root = Frame(
            id = NodeId("n1"),
            name = "Root",
            bounds = Rect(0f, 0f, 100f, 100f),
            children = (2..500).map { id ->
                RectNode(
                    id = NodeId("n$id"),
                    name = "Node $id",
                    bounds = Rect(0f, 0f, 1f, 1f),
                    fill = null,
                    cornerRadius = Dim.Fixed(0f),
                )
            },
        )
        val original = EditorState(
            Document(
                name = "At node limit",
                frames = listOf(root),
                tokens = TokenSet(emptyMap()),
                nextSeq = 501L,
            ),
        )
        val originalDocument = original.document
        val input = proposal(
            original,
            listOf(
                CreateOperation(
                    "overflow",
                    ProposedRect("Overflow", Rect(0f, 0f, 1f, 1f), null, Dim.Fixed(0f)),
                    NodeRef.ExistingId(NodeId("n1")),
                    null,
                ),
            ),
        )

        val result = rejected(ProposalValidator.validate(projectId, original, input))

        assertEquals(0, result.operationIndex)
        assertTrue(result.message.contains("500"))
        assertEquals(originalDocument, original.document)
    }

    @Test
    fun rejectsCandidateAboveFrameDepthLimit() {
        val original = state()
        val originalDocument = original.document
        val operations = (1..8).map { depth ->
            CreateOperation(
                alias = "frame$depth",
                node = ProposedFrame(
                    name = "Frame $depth",
                    bounds = Rect(0f, 0f, 100f, 100f),
                    fill = null,
                ),
                parent = if (depth == 1) {
                    NodeRef.ExistingId(NodeId("n1"))
                } else {
                    NodeRef.ScenarioAlias("frame${depth - 1}")
                },
                index = null,
            )
        }
        val input = proposal(original, operations)

        val result = rejected(ProposalValidator.validate(projectId, original, input))

        assertEquals(7, result.operationIndex)
        assertTrue(result.message.contains("8"))
        assertEquals(originalDocument, original.document)
    }

    @Test
    fun rejectsCandidateAboveContextJsonByteLimit() {
        val original = state()
        val originalDocument = original.document
        val oversizedName = "x".repeat(1024 * 1024)
        val input = proposal(
            original,
            listOf(
                CreateOperation(
                    "oversized",
                    ProposedFrame(
                        name = oversizedName,
                        bounds = Rect(0f, 0f, 10f, 10f),
                        fill = null,
                    ),
                    NodeRef.ExistingId(NodeId("n1")),
                    null,
                ),
            ),
        )

        val result = rejected(ProposalValidator.validate(projectId, original, input))

        assertEquals(0, result.operationIndex)
        assertTrue(result.message.contains("1048576"))
        assertEquals(originalDocument, original.document)
    }

    @Test
    fun rejectsDuplicateAliasesEvenIfTheFirstNodeWasDeleted() {
        val original = state()
        val input = proposal(
            original,
            listOf(
                CreateOperation(
                    "same",
                    ProposedRect("One", Rect(0f, 0f, 10f, 10f), null, Dim.Fixed(0f)),
                    NodeRef.ExistingId(NodeId("n1")),
                    null,
                ),
                DeleteOperation(NodeRef.ScenarioAlias("same")),
                CreateOperation(
                    "same",
                    ProposedRect("Two", Rect(0f, 0f, 10f, 10f), null, Dim.Fixed(0f)),
                    NodeRef.ExistingId(NodeId("n1")),
                    null,
                ),
            ),
        )

        val result = rejected(ProposalValidator.validate(projectId, original, input))

        assertEquals(2, result.operationIndex)
        assertTrue(result.message.contains("đã được khai báo"))
    }

    @Test
    fun rejectsEmptyOrOversizedOperationList() {
        val original = state()
        val empty = proposal(original, emptyList())
        val tooMany = proposal(
            original,
            List(101) {
                MoveOperation(NodeRef.ExistingId(NodeId("n2")), 1f, 1f)
            },
        )

        assertTrue(rejected(ProposalValidator.validate(projectId, original, empty))
            .message.contains("1..100"))
        assertTrue(rejected(ProposalValidator.validate(projectId, original, tooMany))
            .message.contains("1..100"))
    }

    @Test
    fun validatorSnapshotsMutableInputAtEntry() {
        val mutableChildren = mutableListOf<Node>(
            RectNode(
                id = NodeId("n2"),
                name = "Mutable child",
                bounds = Rect(1f, 2f, 30f, 40f),
            ),
        )
        val mutableFrames = mutableListOf(
            Frame(
                id = NodeId("n1"),
                name = "Mutable root",
                bounds = Rect(0f, 0f, 100f, 100f),
                children = mutableChildren,
            ),
        )
        val original = EditorState(
            Document(
                name = "Mutable validator input",
                frames = mutableFrames,
                nextSeq = 3L,
            ),
        )
        val input = proposal(
            original,
            listOf(
                MoveOperation(
                    NodeRef.ExistingId(NodeId("n2")),
                    12f,
                    14f,
                ),
            ),
        )

        val result = ProposalValidator.validate(projectId, original, input)
        assertTrue(result is ValidationResult.Validated)
        val validated = result as ValidationResult.Validated

        mutableChildren.clear()
        mutableFrames.clear()

        assertEquals(1, validated.baseState.document.frames.size)
        assertEquals(
            1,
            validated.baseState.document.frames.single().children.size,
        )
        assertEquals(1, validated.candidateState.document.frames.size)
        assertEquals(
            1,
            validated.candidateState.document.frames.single().children.size,
        )
    }
}
