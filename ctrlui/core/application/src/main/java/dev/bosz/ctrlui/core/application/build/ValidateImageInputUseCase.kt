package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.contracts.build.ImageInputValidationResult
import dev.bosz.ctrlui.core.contracts.build.ImageInputValidator

class ValidateImageInputUseCase(
    private val validator: ImageInputValidator
) {
    suspend fun execute(uri: String): ImageInputValidationResult =
        validator.validate(uri)
}
