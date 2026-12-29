package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.contracts.build.VisionAnalysisResult
import dev.bosz.ctrlui.core.contracts.build.VisionObservation
import dev.bosz.ctrlui.core.model.AnalysisSource
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class VisionObservationMapperTest {

    @Test
    fun mapsObservationToCanonicalScreenAndNode() {
        val screen = VisionObservationMapper.toScreen(
            VisionAnalysisResult(
                sourceWidthPx = 1080,
                sourceHeightPx = 1920,
                observations = listOf(
                    VisionObservation(
                        text = "Continue",
                        leftPx = 100,
                        topPx = 200,
                        widthPx = 300,
                        heightPx = 80
                    )
                )
            )
        )

        assertEquals(1080, screen.sourceWidthPx)
        assertEquals(1920, screen.sourceHeightPx)
        assertEquals(1, screen.nodes.size)

        val node = screen.nodes.single()
        assertEquals(100, node.bounds.leftPx)
        assertEquals(200, node.bounds.topPx)
        assertEquals(300, node.bounds.widthPx)
        assertEquals(80, node.bounds.heightPx)
        assertEquals("Continue", node.attributes["text"])
        assertEquals("OCR_TEXT", node.attributes["elementType"])
        assertEquals(AnalysisSource.VISION, node.provenance.single().source)
        assertEquals(
            "google_mlkit_text_recognition_latin",
            node.provenance.single().providerId
        )
    }

    @Test
    fun clipsObservationBoundsToSourceImage() {
        val screen = VisionObservationMapper.toScreen(
            VisionAnalysisResult(
                sourceWidthPx = 100,
                sourceHeightPx = 100,
                observations = listOf(
                    VisionObservation(
                        text = "Edge",
                        leftPx = 90,
                        topPx = 90,
                        widthPx = 30,
                        heightPx = 30
                    )
                )
            )
        )

        val bounds = screen.nodes.single().bounds
        assertEquals(90, bounds.leftPx)
        assertEquals(90, bounds.topPx)
        assertEquals(10, bounds.widthPx)
        assertEquals(10, bounds.heightPx)
    }

    @Test
    fun ignoresBlankAndOutOfImageObservations() {
        val screen = VisionObservationMapper.toScreen(
            VisionAnalysisResult(
                sourceWidthPx = 100,
                sourceHeightPx = 100,
                observations = listOf(
                    VisionObservation("", 1, 1, 10, 10),
                    VisionObservation("Outside", 120, 120, 10, 10)
                )
            )
        )

        assertTrue(screen.nodes.isEmpty())
    }

    @Test
    fun createsEmptyScreenWhenNoTextIsDetected() {
        val screen = VisionObservationMapper.toScreen(
            VisionAnalysisResult(
                sourceWidthPx = 320,
                sourceHeightPx = 640,
                observations = emptyList()
            )
        )

        assertEquals(320, screen.sourceWidthPx)
        assertEquals(640, screen.sourceHeightPx)
        assertTrue(screen.nodes.isEmpty())
    }
}
