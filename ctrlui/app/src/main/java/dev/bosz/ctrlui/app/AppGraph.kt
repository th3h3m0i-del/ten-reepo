package dev.bosz.ctrlui.app

import android.content.Context
import dev.bosz.ctrlui.core.application.build.ImageInputValidator
import dev.bosz.ctrlui.core.application.build.TemplateCatalog
import dev.bosz.ctrlui.core.application.build.UnconfiguredTemplateCatalog
import dev.bosz.ctrlui.features.build.BuildSourceSessionStore
import dev.bosz.ctrlui.platform.android.media.AndroidImageInputAdapter

data class AppGraph(
    val versionName: String,
    val localOnly: Boolean,
    val templateCatalog: TemplateCatalog,
    val imageInputValidator: ImageInputValidator,
    val buildSourceSessions: BuildSourceSessionStore
) {
    companion object {
        fun create(context: Context): AppGraph = AppGraph(
            versionName = "0.1.0-dev",
            localOnly = true,
            templateCatalog = UnconfiguredTemplateCatalog,
            imageInputValidator = AndroidImageInputAdapter(context.contentResolver),
            buildSourceSessions = BuildSourceSessionStore()
        )
    }
}
