package dev.bosz.ceilingcanvas.model

sealed interface Node {
    val id: NodeId
    val name: String
    val bounds: Rect
}

data class Frame(
    override val id: NodeId,
    override val name: String,
    override val bounds: Rect,
    val fill: Paint? = null,
    val children: List<Node> = emptyList(),
) : Node

data class RectNode(
    override val id: NodeId,
    override val name: String,
    override val bounds: Rect,
    val fill: Paint? = null,
    val cornerRadius: Dim = Dim.Fixed(0f),
) : Node

data class TextNode(
    override val id: NodeId,
    override val name: String,
    override val bounds: Rect,
    val text: String,
    val color: Paint = Paint.Solid(ColorArgb.BLACK),
    val fontSize: Dim = Dim.Fixed(14f),
) : Node
