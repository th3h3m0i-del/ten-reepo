package dev.bosz.ctrlui.core.contracts.template

import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.model.Template

/**
 * Contract for retrieving canonical Template records.
 * Concrete storage implementations belong to Data.
 */
fun interface TemplateRepository {
    suspend fun getAll(): AppResult<List<Template>>
}
