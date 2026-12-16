package dev.bosz.ceilingcanvas.ai

import kotlinx.coroutines.flow.Flow

enum class LlmBackend { CPU, GPU }

interface LlmEngine : AutoCloseable {
    suspend fun load()
    fun ask(prompt: String): Flow<String>
}
