package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.contracts.build.VisionAnalyzer
import dev.bosz.ctrlui.core.contracts.build.VisionAnalysisResult
import dev.bosz.ctrlui.core.model.AnalysisSource
import dev.bosz.ctrlui.core.model.Bounds
import dev.bosz.ctrlui.core.model.Node
import dev.bosz.ctrlui.core.model.NodeId
import dev.bosz.ctrlui.core.model.NodeProvenance
import dev.bosz.ctrlui.core.model.ObservationId
import dev.bosz.ctrlui.core.model.Screen
import dev.bosz.ctrlui.core.model.ScreenId
import java.util.UUID

object VisionObservationMapper {
    fun toScreen(result: VisionAnalysisResult): Screen {
        require(result.sourceWidthPx > 0) { "Source width must be positive" }
        require(result.sourceHeightPx > 0) { "Source height must be positive" }

        val nodes = result.observations.mapNotNull { observation ->
            val left = observation.leftPx.coerceIn(0, result.sourceWidthPx)
            val top = observation.topPx.coerceIn(0, result.sourceHeightPx)
            val right = (observation.leftPx.toLong() + observation.widthPx)
                .coerceIn(0L, result.sourceWidthPx.toLong()).toInt()
            val bottom = (observation.topPx.toLong() + observation.heightPx)
                .coerceIn(0L, result.sourceHeightPx.toLong()).toInt()

            val width = right - left
            val height = bottom - top

            if (width <= 0 || height <= 0 || observation.text.isBlank()) {
                return@mapNotNull null
            }

            val observationId = ObservationId(UUID.randomUUID().toString())

            Node(
                id = NodeId(UUID.randomUUID().toString()),
                bounds = Bounds(
                    leftPx = left,
                    topPx = top,
                    widthPx = width,
                    heightPx = height
                ),
                attributes = mapOf(
                    "text" to observation.text,
                    "elementType" to "OCR_TEXT"
                ),
                provenance = listOf(
                    NodeProvenance(
                        source = AnalysisSource.VISION,
                        providerId = "google_mlkit_text_recognition_latin",
                        observationId = observationId
                    )
                )
            )
        }

        return Screen(
            id = ScreenId(UUID.randomUUID().toString()),
            sourceWidthPx = result.sourceWidthPx,
            sourceHeightPx = result.sourceHeightPx,
            nodes = nodes
        )
    }
}

class AnalyzeStaticImageUseCase(
    private val analyzer: VisionAnalyzer
) {
    suspend fun execute(uri: String): Screen {
        require(uri.isNotBlank()) { "Image URI must not be blank" }
        return VisionObservationMapper.toScreen(analyzer.analyze(uri))
    }
}
