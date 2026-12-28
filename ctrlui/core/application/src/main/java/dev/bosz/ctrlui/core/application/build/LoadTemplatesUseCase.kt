package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.common.AppError
import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.contracts.template.TemplateRepository
import dev.bosz.ctrlui.core.model.Template

data class TemplateSummary(
    val id: String,
    val name: String
)

sealed interface LoadTemplatesResult {
    data class Available(val templates: List<TemplateSummary>) : LoadTemplatesResult
    data object Unavailable : LoadTemplatesResult
    data class Failed(val reason: String) : LoadTemplatesResult
    data object Cancelled : LoadTemplatesResult
}

class LoadTemplatesUseCase(
    private val repository: TemplateRepository
) {
    suspend fun execute(): LoadTemplatesResult =
        when (val result = repository.getAll()) {
            is AppResult.Success ->
                LoadTemplatesResult.Available(
                    result.value.map { template ->
                        TemplateSummary(
                            id = template.id.value,
                            name = template.name
                        )
                    }
                )

            is AppResult.Failure ->
                if (result.error is AppError.Unavailable) {
                    LoadTemplatesResult.Unavailable
                } else {
                    LoadTemplatesResult.Failed(result.error.message)
                }

            AppResult.Cancelled ->
                LoadTemplatesResult.Cancelled
        }
}
