package dev.bosz.ctrlui.core.model

data class Bounds(
    val leftPx: Int,
    val topPx: Int,
    val widthPx: Int,
    val heightPx: Int,
    val rotationDegrees: Int = 0
) {
    init {
        require(widthPx > 0) { "Bounds width must be positive" }
        require(heightPx > 0) { "Bounds height must be positive" }
        require(rotationDegrees in 0..359) { "Rotation must be between 0 and 359 degrees" }
    }
}

enum class AnalysisSource {
    DUMP,
    VISION
}

data class NodeProvenance(
    val source: AnalysisSource,
    val providerId: String,
    val observationId: ObservationId,
    val confidence: Double? = null
) {
    init {
        require(providerId.isNotBlank()) { "Provider ID must not be blank" }
        require(confidence == null || confidence in 0.0..1.0) {
            "Confidence must be between 0.0 and 1.0"
        }
    }
}

data class Node(
    val id: NodeId,
    val bounds: Bounds,
    val attributes: Map<String, String> = emptyMap(),
    val provenance: List<NodeProvenance> = emptyList()
)

data class Screen(
    val id: ScreenId,
    val sourceWidthPx: Int,
    val sourceHeightPx: Int,
    val nodes: List<Node> = emptyList()
) {
    init {
        require(sourceWidthPx > 0) { "Source width must be positive" }
        require(sourceHeightPx > 0) { "Source height must be positive" }
        require(nodes.map { it.id }.distinct().size == nodes.size) {
            "Node IDs must be unique within a Screen"
        }
    }
}
