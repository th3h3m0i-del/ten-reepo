package dev.bosz.ctrlui.core.contracts.build

data class VisionObservation(
    val text: String,
    val leftPx: Int,
    val topPx: Int,
    val widthPx: Int,
    val heightPx: Int
)

data class VisionAnalysisResult(
    val sourceWidthPx: Int,
    val sourceHeightPx: Int,
    val observations: List<VisionObservation>
)

fun interface VisionAnalyzer {
    suspend fun analyze(uri: String): VisionAnalysisResult
}
