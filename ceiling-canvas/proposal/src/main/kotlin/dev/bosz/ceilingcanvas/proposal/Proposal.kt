package dev.bosz.ceilingcanvas.proposal

import dev.bosz.ceilingcanvas.model.Dim
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect

/**
 * Mô hình trung gian nội bộ của MC-TEXT-ASCII-v1.
 * Không phải Scenario JSON và không phải CommandJson.
 */
data class ProposalV1(
    val base: ProposalBase,
    val operations: List<ProposalOperation>,
)

data class ProposalBase(
    val contextId: String,
    val documentFingerprint: String,
)

sealed interface NodeRef {
    data class ExistingId(val id: NodeId) : NodeRef
    data class ScenarioAlias(val alias: String) : NodeRef
}

sealed interface ProposedNode {
    val name: String
    val bounds: Rect
}

data class ProposedFrame(
    override val name: String,
    override val bounds: Rect,
    val fill: Paint?,
) : ProposedNode

data class ProposedRect(
    override val name: String,
    override val bounds: Rect,
    val fill: Paint?,
    val cornerRadius: Dim,
) : ProposedNode

data class ProposedText(
    override val name: String,
    override val bounds: Rect,
    val text: String,
    val color: Paint,
    val fontSize: Dim,
) : ProposedNode

sealed interface ProposalOperation

data class CreateOperation(
    val alias: String,
    val node: ProposedNode,
    val parent: NodeRef?,
    val index: Int?,
) : ProposalOperation

data class MoveOperation(
    val target: NodeRef,
    val x: Float,
    val y: Float,
) : ProposalOperation

data class ResizeOperation(
    val target: NodeRef,
    val width: Float,
    val height: Float,
) : ProposalOperation

data class PaintOperation(
    val target: NodeRef,
    val paint: Paint?,
) : ProposalOperation

data class DeleteOperation(
    val target: NodeRef,
) : ProposalOperation
