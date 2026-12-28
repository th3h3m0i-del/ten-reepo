package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.common.AppError
import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.contracts.template.TemplateRepository
import dev.bosz.ctrlui.core.model.Template
import dev.bosz.ctrlui.core.model.TemplateId
import kotlin.coroutines.Continuation
import kotlin.coroutines.EmptyCoroutineContext
import kotlin.coroutines.startCoroutine
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class LoadTemplatesUseCaseTest {

    @Test
    fun mapsCanonicalTemplatesToApplicationSummaries() {
        val canonicalTemplates = listOf(
            Template(
                id = TemplateId("template-1"),
                name = "Mẫu đăng nhập"
            )
        )
        val expected = listOf(
            TemplateSummary(
                id = "template-1",
                name = "Mẫu đăng nhập"
            )
        )
        val repository = TemplateRepository {
            AppResult.Success(canonicalTemplates)
        }

        val result = runSuspend {
            LoadTemplatesUseCase(repository).execute()
        }

        assertEquals(LoadTemplatesResult.Available(expected), result)
    }

    @Test
    fun unavailableRepositoryIsNotReportedAsEmpty() {
        val repository = TemplateRepository {
            AppResult.Failure(
                AppError.Unavailable(
                    message = "Repository chưa được cấu hình.",
                    code = "not_configured"
                )
            )
        }

        val result = runSuspend {
            LoadTemplatesUseCase(repository).execute()
        }

        assertEquals(LoadTemplatesResult.Unavailable, result)
    }

    @Test
    fun realEmptyRepositoryRemainsAnEmptyAvailableResult() {
        val repository = TemplateRepository {
            AppResult.Success(emptyList())
        }

        val result = runSuspend {
            LoadTemplatesUseCase(repository).execute()
        }

        assertEquals(LoadTemplatesResult.Available(emptyList()), result)
    }

    private fun <T> runSuspend(block: suspend () -> T): T {
        var outcome: Result<T>? = null
        block.startCoroutine(object : Continuation<T> {
            override val context = EmptyCoroutineContext

            override fun resumeWith(result: Result<T>) {
                outcome = result
            }
        })
        return checkNotNull(outcome).getOrThrow()
    }
}
