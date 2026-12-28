package dev.bosz.ctrlui.core.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Test

class CanonicalModelTest {
    @Test
    fun typedIdsKeepDistinctValueTypes() {
        val screenId = ScreenId("same")
        val nodeId = NodeId("same")

        assertEquals("same", screenId.value)
        assertEquals("same", nodeId.value)
        assertNotEquals(screenId::class, nodeId::class)
    }

    @Test(expected = IllegalArgumentException::class)
    fun blankTypedIdIsRejected() {
        ScreenId(" ")
    }

    @Test(expected = IllegalArgumentException::class)
    fun boundsRejectNonPositiveDimensions() {
        Bounds(leftPx = 0, topPx = 0, widthPx = 0, heightPx = 20)
    }

    @Test(expected = IllegalArgumentException::class)
    fun boundsRejectInvalidRotation() {
        Bounds(leftPx = 0, topPx = 0, widthPx = 20, heightPx = 20, rotationDegrees = 360)
    }

    @Test(expected = IllegalArgumentException::class)
    fun screenRejectsDuplicateNodeIds() {
        val node = Node(NodeId("node-1"), Bounds(0, 0, 10, 10))
        Screen(
            id = ScreenId("screen-1"),
            sourceWidthPx = 100,
            sourceHeightPx = 200,
            nodes = listOf(node, node)
        )
    }

    @Test(expected = IllegalArgumentException::class)
    fun provenanceRejectsOutOfRangeConfidence() {
        NodeProvenance(
            source = AnalysisSource.VISION,
            providerId = "vision",
            observationId = ObservationId("observation-1"),
            confidence = 1.5
        )
    }

    @Test(expected = IllegalArgumentException::class)
    fun templateRejectsDuplicateScreenIds() {
        Template(
            id = TemplateId("template-1"),
            name = "Login",
            screenIds = listOf(ScreenId("screen-1"), ScreenId("screen-1"))
        )
    }

    @Test(expected = IllegalArgumentException::class)
    fun simulationRejectsNegativeDuration() {
        SimulationResult(
            id = SimulationId("simulation-1"),
            templateId = TemplateId("template-1"),
            status = SimulationStatus.FAILED,
            steps = emptyList(),
            durationMillis = -1
        )
    }
}
