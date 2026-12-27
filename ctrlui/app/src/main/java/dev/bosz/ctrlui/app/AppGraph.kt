package dev.bosz.ctrlui.app

data class AppGraph(
    val versionName: String,
    val localOnly: Boolean
) {
    companion object {
        fun create(): AppGraph = AppGraph(
            versionName = "0.1.0-dev",
            localOnly = true
        )
    }
}
