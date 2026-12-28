package dev.bosz.ctrlui.core.application.build

/**
 * UI-facing projection only. This is not the canonical persisted Template model.
 * A future repository adapter maps canonical Template records to these options.
 */
data class TemplateOption(
    val id: String,
    val displayName: String
)

sealed interface TemplateCatalogResult {
    data class Available(val templates: List<TemplateOption>) : TemplateCatalogResult
    data object NotConfigured : TemplateCatalogResult
    data class Failed(val reason: String) : TemplateCatalogResult
}

fun interface TemplateCatalog {
    suspend fun loadAvailable(): TemplateCatalogResult
}

/**
 * Honest composition-root default until a real local Template repository exists.
 * It must not masquerade as an empty repository.
 */
object UnconfiguredTemplateCatalog : TemplateCatalog {
    override suspend fun loadAvailable(): TemplateCatalogResult =
        TemplateCatalogResult.NotConfigured
}
