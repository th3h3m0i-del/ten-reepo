package dev.bosz.ctrlui.app

import android.content.Context
import dev.bosz.ctrlui.core.application.build.AnalyzeStaticImageUseCase
import dev.bosz.ctrlui.core.application.build.LoadTemplatesUseCase
import dev.bosz.ctrlui.core.application.build.ValidateImageInputUseCase
import dev.bosz.ctrlui.core.common.AppError
import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.contracts.template.TemplateRepository
import dev.bosz.ctrlui.core.model.Template
import dev.bosz.ctrlui.features.build.BuildSourceSessionStore
import dev.bosz.ctrlui.platform.android.media.AndroidImageInputAdapter
import dev.bosz.ctrlui.platform.android.vision.MlKitVisionAnalyzer

private object UnconfiguredTemplateRepository : TemplateRepository {
    override suspend fun getAll(): AppResult<List<Template>> =
        AppResult.Failure(
            AppError.Unavailable(
                message = "Local Template Repository has not been configured.",
                code = "template_repository_not_configured"
            )
        )
}

data class AppGraph(
    val versionName: String,
    val localOnly: Boolean,
    val loadTemplates: LoadTemplatesUseCase,
    val validateImageInput: ValidateImageInputUseCase,
    val analyzeStaticImage: AnalyzeStaticImageUseCase,
    val buildSourceSessions: BuildSourceSessionStore
) {
    companion object {
        fun create(context: Context): AppGraph = AppGraph(
            versionName = "0.1.0-dev",
            localOnly = true,
            loadTemplates = LoadTemplatesUseCase(UnconfiguredTemplateRepository),
            validateImageInput = ValidateImageInputUseCase(
                AndroidImageInputAdapter(context.contentResolver)
            ),
            analyzeStaticImage = AnalyzeStaticImageUseCase(
                MlKitVisionAnalyzer(context.applicationContext)
            ),
            buildSourceSessions = BuildSourceSessionStore()
        )
    }
}
