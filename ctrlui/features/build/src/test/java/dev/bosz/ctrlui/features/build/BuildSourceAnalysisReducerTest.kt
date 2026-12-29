package dev.bosz.ctrlui.features.build

import dev.bosz.ctrlui.core.model.Screen
import dev.bosz.ctrlui.core.model.ScreenId
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class BuildSourceAnalysisReducerTest {

    private fun readyState() = BuildSourceUiState(
        selection = BuildSourceSelection.Image(
            uri = "content://images/source",
            mimeType = "image/png"
        )
    )

    private fun screen() = Screen(
        id = ScreenId("screen-test"),
        sourceWidthPx = 1080,
        sourceHeightPx = 1920
    )

    @Test
    fun continueOpensPreparationBeforeAnalysisStarts() {
        val state = reduceBuildSourceState(
            readyState(),
            BuildSourceEvent.ContinueToPreparation
        )
        assertTrue(state.isPreparing)
        assertFalse(state.isAnalyzing)
    }

    @Test
    fun analysisSuccessPublishesCanonicalScreen() {
        val started = reduceBuildSourceState(
            reduceBuildSourceState(
                readyState(),
                BuildSourceEvent.ContinueToPreparation
            ),
            BuildSourceEvent.AnalysisStarted("request-1")
        )
        val completed = reduceBuildSourceState(
            started,
            BuildSourceEvent.AnalysisSucceeded("request-1", screen())
        )

        assertFalse(completed.isAnalyzing)
        assertEquals(screen(), completed.screen)
        assertNull(completed.analysisError)
    }

    @Test
    fun staleAnalysisResultCannotReplaceCurrentRequest() {
        val first = reduceBuildSourceState(
            reduceBuildSourceState(
                readyState(),
                BuildSourceEvent.ContinueToPreparation
            ),
            BuildSourceEvent.AnalysisStarted("request-1")
        )
        val second = reduceBuildSourceState(
            first,
            BuildSourceEvent.AnalysisStarted("request-2")
        )
        val stale = reduceBuildSourceState(
            second,
            BuildSourceEvent.AnalysisSucceeded("request-1", screen())
        )

        assertTrue(stale.isAnalyzing)
        assertEquals("request-2", stale.activeAnalysisId)
        assertNull(stale.screen)
    }

    @Test
    fun analysisFailureCanBeRetriedWithoutLeavingPreparation() {
        val started = reduceBuildSourceState(
            reduceBuildSourceState(
                readyState(),
                BuildSourceEvent.ContinueToPreparation
            ),
            BuildSourceEvent.AnalysisStarted("request-1")
        )
        val failed = reduceBuildSourceState(
            started,
            BuildSourceEvent.AnalysisFailed("request-1", "OCR failed")
        )

        assertFalse(failed.isAnalyzing)
        assertEquals("OCR failed", failed.analysisError)
        assertTrue(failed.isPreparing)
    }

    @Test
    fun backToSourceClearsTransientAnalysisAndWorkspaceState() {
        val started = reduceBuildSourceState(
            reduceBuildSourceState(
                readyState(),
                BuildSourceEvent.ContinueToPreparation
            ),
            BuildSourceEvent.AnalysisStarted("request-1")
        )
        val returned = reduceBuildSourceState(
            started,
            BuildSourceEvent.BackToSource
        )

        assertFalse(returned.isPreparing)
        assertFalse(returned.isAnalyzing)
        assertNull(returned.activeAnalysisId)
        assertNull(returned.screen)
        assertNull(returned.analysisError)
    }

    @Test
    fun emptyScreenIsStillAValidWorkspaceResult() {
        val started = reduceBuildSourceState(
            reduceBuildSourceState(
                readyState(),
                BuildSourceEvent.ContinueToPreparation
            ),
            BuildSourceEvent.AnalysisStarted("request-1")
        )
        val completed = reduceBuildSourceState(
            started,
            BuildSourceEvent.AnalysisSucceeded("request-1", screen())
        )

        assertTrue(completed.isPreparing)
        assertTrue(completed.screen!!.nodes.isEmpty())
    }
}
