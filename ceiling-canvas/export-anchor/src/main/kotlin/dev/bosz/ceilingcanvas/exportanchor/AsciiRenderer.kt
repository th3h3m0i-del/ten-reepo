package dev.bosz.ceilingcanvas.exportanchor

import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.DocumentJson
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Node
import java.lang.Math.ceil

/**
 * ASCII map for visual orientation only.
 *
 * Context JSON remains the authoritative source for exact geometry.
 * Traversal and world-coordinate accumulation follow the Document tree:
 * parent first, then children, without clipping to Frame bounds.
 */
data class AsciiRender(
    val grid: String,
    val legend: String,
    val rows: Int,
    val nodeCount: Int,
) {
    /** Complete UTF-8 payload: ASCII grid followed by its UTF-8 legend. */
    val text: String
        get() = "$grid\n\n$legend"
}

class AsciiRenderException(message: String) : IllegalArgumentException(message)

object AsciiRenderer {
    const val LOGICAL_COLUMNS = 48
    const val LINE_WIDTH = LOGICAL_COLUMNS * 2
    const val MAX_ROWS = 200
    const val MAX_NODES = 500
    const val MAX_FRAME_DEPTH = 8

    private const val CELL_HEIGHT_RATIO = 2.0
    private const val EMPTY_CELL = ".."
    private const val BASE36 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"

    private data class WorldNode(
        val node: Node,
        val type: String,
        val x: Double,
        val y: Double,
        val width: Double,
        val height: Double,
    ) {
        val right: Double get() = x + width
        val bottom: Double get() = y + height
        val centerX: Double get() = x + width / 2.0
        val centerY: Double get() = y + height / 2.0
    }

    fun render(document: Document): AsciiRender {
        val problems = document.validate()
        if (problems.isNotEmpty()) {
            throw AsciiRenderException(
                "Document không hợp lệ: ${problems.joinToString("; ")}"
            )
        }

        val nodes = ArrayList<WorldNode>(document.frames.size)
        fun collect(
            node: Node,
            parentX: Double,
            parentY: Double,
            frameDepth: Int,
        ) {
            if (node is Frame && frameDepth > MAX_FRAME_DEPTH) {
                throw AsciiRenderException(
                    "Frame depth vượt ngưỡng: $frameDepth > $MAX_FRAME_DEPTH"
                )
            }
            if (nodes.size >= MAX_NODES) {
                throw AsciiRenderException(
                    "Node limit vượt ngưỡng: ${nodes.size + 1} > $MAX_NODES"
                )
            }

            val x = parentX + node.bounds.x.toDouble()
            val y = parentY + node.bounds.y.toDouble()
            val width = node.bounds.width.toDouble()
            val height = node.bounds.height.toDouble()
            val right = x + width
            val bottom = y + height

            if (!x.isFinite() || !y.isFinite() ||
                !right.isFinite() || !bottom.isFinite()
            ) {
                throw AsciiRenderException(
                    "Tọa độ thế giới không hữu hạn tại node ${node.id}"
                )
            }

            val type = when (node) {
                is Frame -> "FRAME"
                is dev.bosz.ceilingcanvas.model.RectNode -> "RECT"
                is dev.bosz.ceilingcanvas.model.TextNode -> "TEXT"
            }
            nodes.add(WorldNode(node, type, x, y, width, height))

            if (node is Frame) {
                for (child in node.children) {
                    collect(
                        node = child,
                        parentX = x,
                        parentY = y,
                        frameDepth = if (child is Frame) frameDepth + 1 else frameDepth,
                    )
                }
            }
        }

        for (root in document.frames) {
            collect(root, 0.0, 0.0, 1)
        }

        if (nodes.isEmpty()) {
            return AsciiRender(
                grid = EMPTY_CELL.repeat(LOGICAL_COLUMNS),
                legend = "Tài liệu rỗng: không có nút.",
                rows = 1,
                nodeCount = 0,
            )
        }

        val minX = nodes.minOf { it.x }
        val minY = nodes.minOf { it.y }
        val maxX = nodes.maxOf { it.right }
        val maxY = nodes.maxOf { it.bottom }
        val unionWidth = maxX - minX
        val unionHeight = maxY - minY

        // Fit the complete world-space union to 48 logical columns.
        // A zero-width union uses one world unit per logical cell.
        val cellWidth = if (unionWidth == 0.0) 1.0
        else unionWidth / LOGICAL_COLUMNS.toDouble()
        val cellHeight = cellWidth * CELL_HEIGHT_RATIO

        val requiredRows = ceil(unionHeight / cellHeight).coerceAtLeast(1.0)
        if (!requiredRows.isFinite() || requiredRows > MAX_ROWS.toDouble()) {
            throw AsciiRenderException(
                "ASCII vượt giới hạn hàng: $requiredRows > $MAX_ROWS; không cắt ngầm"
            )
        }
        val rowCount = requiredRows.toInt()

        val cells = Array(rowCount) {
            Array(LOGICAL_COLUMNS) { EMPTY_CELL }
        }

        // Labels follow deterministic pre-order: roots, then each Frame's children.
        nodes.forEachIndexed { nodeIndex, worldNode ->
            val label = labelFor(nodeIndex)
            var coveredAnyCell = false

            for (row in 0 until rowCount) {
                val centerY = minY + (row + 0.5) * cellHeight
                if (centerY < worldNode.y || centerY > worldNode.bottom) continue

                for (column in 0 until LOGICAL_COLUMNS) {
                    val centerX = minX + (column + 0.5) * cellWidth
                    if (centerX >= worldNode.x && centerX <= worldNode.right) {
                        cells[row][column] = label
                        coveredAnyCell = true
                    }
                }
            }

            // A node smaller than the grid resolution must remain visible.
            // Iteration order gives the required tie-break: lower row, then column.
            if (!coveredAnyCell) {
                var bestRow = 0
                var bestColumn = 0
                var bestDistance = Double.POSITIVE_INFINITY

                for (row in 0 until rowCount) {
                    val centerY = minY + (row + 0.5) * cellHeight
                    for (column in 0 until LOGICAL_COLUMNS) {
                        val centerX = minX + (column + 0.5) * cellWidth
                        val dx = centerX - worldNode.centerX
                        val dy = centerY - worldNode.centerY
                        val distance = dx * dx + dy * dy
                        if (distance < bestDistance) {
                            bestDistance = distance
                            bestRow = row
                            bestColumn = column
                        }
                    }
                }
                cells[bestRow][bestColumn] = label
            }
        }

        val grid = cells.joinToString("\n") { row -> row.joinToString("") }
        val legend = buildString {
            append("NHÃN\tLOẠI\tID\tTÊN\tBOUNDS(x,y,width,height)\n")
            nodes.forEachIndexed { index, worldNode ->
                append(labelFor(index))
                append('\t')
                append(worldNode.type)
                append('\t')
                append(DocumentJson.quote(worldNode.node.id.value))
                append('\t')
                append(DocumentJson.quote(worldNode.node.name))
                append('\t')
                append('[')
                append(worldNode.x)
                append(',')
                append(worldNode.y)
                append(',')
                append(worldNode.width)
                append(',')
                append(worldNode.height)
                append(']')
                if (index != nodes.lastIndex) append('\n')
            }
        }

        return AsciiRender(
            grid = grid,
            legend = legend,
            rows = rowCount,
            nodeCount = nodes.size,
        )
    }

    private fun labelFor(index: Int): String {
        if (index !in 0 until 36 * 36) {
            throw AsciiRenderException("Không thể cấp nhãn base36 cho node index=$index")
        }
        return buildString(2) {
            append(BASE36[index / 36])
            append(BASE36[index % 36])
        }
    }
}
