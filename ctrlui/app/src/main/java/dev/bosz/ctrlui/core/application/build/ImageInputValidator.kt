package dev.bosz.ctrlui.core.application.build

sealed interface ImageInputValidationResult {
    data class Valid(val mimeType: String) : ImageInputValidationResult
    data class Invalid(val reason: String) : ImageInputValidationResult
}

/**
 * The application contract uses a URI string so Core does not depend on Android Uri.
 */
fun interface ImageInputValidator {
    suspend fun validate(uri: String): ImageInputValidationResult
}
