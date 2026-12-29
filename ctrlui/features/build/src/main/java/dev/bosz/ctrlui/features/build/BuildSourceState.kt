package dev.bosz.ctrlui.features.build

import dev.bosz.ctrlui.core.model.Screen

data class TemplateOption(
    val id: String,
    val displayName: String
)

sealed interface BuildSourceSelection {
    data class Image(
        val uri: String,
        val mimeType: String
    ) : BuildSourceSelection

    data class Template(
        val option: TemplateOption
    ) : BuildSourceSelection
}

sealed interface TemplateLoadState {
    data object Idle : TemplateLoadState
    data object Loading : TemplateLoadState
    data object Empty : TemplateLoadState
    data class Ready(val options: List<TemplateOption>) : TemplateLoadState
    data object Unavailable : TemplateLoadState
    data class Failed(val message: String) : TemplateLoadState
}

data class BuildSourceUiState(
    val selection: BuildSourceSelection? = null,
    val isImagePickerOpen: Boolean = false,
    val isValidatingImage: Boolean = false,
    val activeImageValidationId: String? = null,
    val templateLoadState: TemplateLoadState = TemplateLoadState.Idle,
    val errorMessage: String? = null,
    val isPreparing: Boolean = false,
    val isAnalyzing: Boolean = false,
    val activeAnalysisId: String? = null,
    val analysisError: String? = null,
    val screen: Screen? = null,
    val selectedNodeId: String? = null
) {
    val canContinue: Boolean
        get() = selection != null &&
            !isImagePickerOpen &&
            !isValidatingImage &&
            !isPreparing
}

sealed interface BuildSourceEvent {
    data object ImagePickerOpened : BuildSourceEvent
    data object ImagePickerCancelled : BuildSourceEvent
    data class ImagePicked(val requestId: String, val uri: String) : BuildSourceEvent
    data class ImageValidated(val requestId: String, val uri: String, val mimeType: String) : BuildSourceEvent
    data class ImageRejected(val requestId: String, val message: String) : BuildSourceEvent

    data object TemplatesRequested : BuildSourceEvent
    data class TemplatesLoaded(val options: List<TemplateOption>) : BuildSourceEvent
    data object TemplatesUnavailable : BuildSourceEvent
    data class TemplatesFailed(val message: String) : BuildSourceEvent
    data class TemplateSelected(val option: TemplateOption) : BuildSourceEvent

    data object SelectionCleared : BuildSourceEvent
    data object ContinueToPreparation : BuildSourceEvent
    data class AnalysisStarted(val requestId: String) : BuildSourceEvent
    data class AnalysisSucceeded(val requestId: String, val screen: Screen) : BuildSourceEvent
    data class AnalysisFailed(val requestId: String, val message: String) : BuildSourceEvent
    data class NodeSelected(val nodeId: String?) : BuildSourceEvent
    data class NodeCreated(val node: dev.bosz.ctrlui.core.model.Node) : BuildSourceEvent
    data class NodeUpdated(val node: dev.bosz.ctrlui.core.model.Node) : BuildSourceEvent
    data class NodeDeleted(val nodeId: String) : BuildSourceEvent
    data object BackToSource : BuildSourceEvent
}

fun reduceBuildSourceState(
    state: BuildSourceUiState,
    event: BuildSourceEvent
): BuildSourceUiState = when (event) {
    BuildSourceEvent.ImagePickerOpened -> state.copy(
        isImagePickerOpen = true,
        isPreparing = false,
        isAnalyzing = false,
        activeAnalysisId = null,
        screen = null,
        selectedNodeId = null,
        analysisError = null,
        errorMessage = null
    )

    BuildSourceEvent.ImagePickerCancelled -> state.copy(
        isImagePickerOpen = false
    )

    is BuildSourceEvent.ImagePicked -> state.copy(
        isImagePickerOpen = false,
        isValidatingImage = true,
        activeImageValidationId = event.requestId,
        isPreparing = false,
        isAnalyzing = false,
        activeAnalysisId = null,
        screen = null,
        selectedNodeId = null,
        analysisError = null,
        errorMessage = null
    )

    is BuildSourceEvent.ImageValidated ->
        if (state.activeImageValidationId != event.requestId) state
        else state.copy(
            selection = BuildSourceSelection.Image(event.uri, event.mimeType),
            isImagePickerOpen = false,
            isValidatingImage = false,
            activeImageValidationId = null,
            templateLoadState = TemplateLoadState.Idle,
            errorMessage = null,
            isPreparing = false,
            isAnalyzing = false,
            activeAnalysisId = null,
            screen = null,
            selectedNodeId = null,
            analysisError = null
        )

    is BuildSourceEvent.ImageRejected ->
        if (state.activeImageValidationId != event.requestId) state
        else state.copy(
            isImagePickerOpen = false,
            isValidatingImage = false,
            activeImageValidationId = null,
            errorMessage = event.message
        )

    BuildSourceEvent.TemplatesRequested -> state.copy(
        templateLoadState = TemplateLoadState.Loading,
        errorMessage = null,
        isPreparing = false
    )

    is BuildSourceEvent.TemplatesLoaded -> state.copy(
        templateLoadState = if (event.options.isEmpty()) {
            TemplateLoadState.Empty
        } else {
            TemplateLoadState.Ready(event.options)
        },
        errorMessage = null
    )

    BuildSourceEvent.TemplatesUnavailable -> state.copy(
        templateLoadState = TemplateLoadState.Unavailable
    )

    is BuildSourceEvent.TemplatesFailed -> state.copy(
        templateLoadState = TemplateLoadState.Failed(event.message)
    )

    is BuildSourceEvent.TemplateSelected -> state.copy(
        selection = BuildSourceSelection.Template(event.option),
        isValidatingImage = false,
        activeImageValidationId = null,
        isImagePickerOpen = false,
        errorMessage = null,
        isPreparing = false,
        isAnalyzing = false,
        activeAnalysisId = null,
        screen = null,
        selectedNodeId = null,
        analysisError = null
    )

    BuildSourceEvent.SelectionCleared -> state.copy(
        selection = null,
        isValidatingImage = false,
        activeImageValidationId = null,
        errorMessage = null,
        isPreparing = false,
        isAnalyzing = false,
        activeAnalysisId = null,
        screen = null,
        selectedNodeId = null,
        analysisError = null
    )

    BuildSourceEvent.ContinueToPreparation ->
        if (state.canContinue) state.copy(
            isPreparing = true,
            analysisError = null,
            isAnalyzing = false,
            activeAnalysisId = null,
            screen = null,
            selectedNodeId = null
        ) else state

    is BuildSourceEvent.AnalysisStarted ->
        if (!state.isPreparing) state
        else state.copy(
            isAnalyzing = true,
            activeAnalysisId = event.requestId,
            analysisError = null,
            screen = null,
            selectedNodeId = null
        )

    is BuildSourceEvent.AnalysisSucceeded ->
        if (state.activeAnalysisId != event.requestId) state
        else state.copy(
            isAnalyzing = false,
            activeAnalysisId = null,
            screen = event.screen,
            selectedNodeId = null,
            analysisError = null
        )

    is BuildSourceEvent.AnalysisFailed ->
        if (state.activeAnalysisId != event.requestId) state
        else state.copy(
            isAnalyzing = false,
            activeAnalysisId = null,
            analysisError = event.message
        )

    is BuildSourceEvent.NodeSelected ->
        if (state.screen?.nodes?.any { it.id.value == event.nodeId } == true ||
            event.nodeId == null
        ) state.copy(selectedNodeId = event.nodeId) else state

    is BuildSourceEvent.NodeCreated -> {
        val screen = state.screen
        if (screen == null ||
            screen.nodes.any { it.id == event.node.id } ||
            !isNodeInsideScreen(event.node, screen.sourceWidthPx, screen.sourceHeightPx)
        ) state
        else state.copy(
            screen = screen.copy(nodes = screen.nodes + event.node),
            selectedNodeId = event.node.id.value
        )
    }

    is BuildSourceEvent.NodeUpdated -> {
        val screen = state.screen
        if (screen == null ||
            screen.nodes.none { it.id == event.node.id } ||
            !isNodeInsideScreen(event.node, screen.sourceWidthPx, screen.sourceHeightPx)
        ) state
        else state.copy(
            screen = screen.copy(
                nodes = screen.nodes.map { current ->
                    if (current.id == event.node.id) event.node else current
                }
            ),
            selectedNodeId = event.node.id.value
        )
    }

    is BuildSourceEvent.NodeDeleted -> {
        val screen = state.screen
        if (screen == null || screen.nodes.none { it.id.value == event.nodeId }) state
        else state.copy(
            screen = screen.copy(nodes = screen.nodes.filterNot {
                it.id.value == event.nodeId
            }),
            selectedNodeId = if (state.selectedNodeId == event.nodeId) null
                else state.selectedNodeId
        )
    }

    BuildSourceEvent.BackToSource -> state.copy(
        isPreparing = false,
        isAnalyzing = false,
        activeAnalysisId = null,
        screen = null,
        selectedNodeId = null,
        analysisError = null
    )
}


private fun isNodeInsideScreen(
    node: dev.bosz.ctrlui.core.model.Node,
    sourceWidthPx: Int,
    sourceHeightPx: Int
): Boolean {
    val bounds = node.bounds
    return bounds.leftPx >= 0 &&
        bounds.topPx >= 0 &&
        bounds.widthPx > 0 &&
        bounds.heightPx > 0 &&
        bounds.leftPx.toLong() + bounds.widthPx <= sourceWidthPx.toLong() &&
        bounds.topPx.toLong() + bounds.heightPx <= sourceHeightPx.toLong()
}
