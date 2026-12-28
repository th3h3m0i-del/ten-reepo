package dev.bosz.ctrlui.features.build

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
    val isPreparing: Boolean = false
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
    data object BackToSource : BuildSourceEvent
}

fun reduceBuildSourceState(
    state: BuildSourceUiState,
    event: BuildSourceEvent
): BuildSourceUiState = when (event) {
    BuildSourceEvent.ImagePickerOpened -> state.copy(
        isImagePickerOpen = true,
        isPreparing = false,
        errorMessage = null
    )

    BuildSourceEvent.ImagePickerCancelled -> state.copy(
        isImagePickerOpen = false
    )

    is BuildSourceEvent.ImagePicked -> state.copy(
        isImagePickerOpen = false,
        isValidatingImage = true,
        activeImageValidationId = event.requestId,
        errorMessage = null,
        isPreparing = false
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
            isPreparing = false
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
        isPreparing = false
    )

    BuildSourceEvent.SelectionCleared -> state.copy(
        selection = null,
        isValidatingImage = false,
        activeImageValidationId = null,
        errorMessage = null,
        isPreparing = false
    )

    BuildSourceEvent.ContinueToPreparation ->
        if (state.canContinue) state.copy(isPreparing = true) else state

    BuildSourceEvent.BackToSource -> state.copy(isPreparing = false)
}
