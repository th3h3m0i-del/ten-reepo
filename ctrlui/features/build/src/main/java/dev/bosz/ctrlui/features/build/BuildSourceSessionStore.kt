package dev.bosz.ctrlui.features.build

/**
 * In-memory feature-instance state. It survives navigation while the app process
 * remains alive; it is intentionally not persistent storage.
 */
class BuildSourceSessionStore {
    private val sessions = mutableMapOf<String, BuildSourceUiState>()

    @Synchronized
    fun get(sessionId: String): BuildSourceUiState =
        sessions[sessionId] ?: BuildSourceUiState()

    @Synchronized
    fun save(sessionId: String, state: BuildSourceUiState) {
        sessions[sessionId] = state
    }
}
