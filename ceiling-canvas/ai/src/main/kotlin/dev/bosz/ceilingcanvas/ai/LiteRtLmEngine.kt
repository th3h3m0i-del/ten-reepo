package dev.bosz.ceilingcanvas.ai

import com.google.ai.edge.litertlm.Backend
import com.google.ai.edge.litertlm.Conversation
import com.google.ai.edge.litertlm.Engine
import com.google.ai.edge.litertlm.EngineConfig
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import kotlinx.coroutines.asCoroutineDispatcher
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.emitAll
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.flowOn
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.withContext

class LiteRtLmEngine(
    private val modelPath: String,
    private val backend: LlmBackend,
    private val cacheDir: String,
) : LlmEngine {
    private val executor: ExecutorService =
        Executors.newSingleThreadExecutor { r -> Thread(r, "litertlm-owner") }
    private val dispatcher = executor.asCoroutineDispatcher()
    private var engine: Engine? = null
    private var conversation: Conversation? = null

    override suspend fun load() {
        withContext(dispatcher) {
            check(engine == null) { "Engine đã được nạp" }
            val chosen = if (backend == LlmBackend.GPU) Backend.GPU() else Backend.CPU()
            val e = Engine(EngineConfig(modelPath = modelPath, backend = chosen, cacheDir = cacheDir))
            e.initialize()
            engine = e
            conversation = e.createConversation()
        }
    }

    override fun ask(prompt: String): Flow<String> = flow {
        val c = checkNotNull(conversation) { "Chưa gọi load()" }
        emitAll(c.sendMessageAsync(prompt).map { it.toString() })
    }.flowOn(dispatcher)

    override fun close() {
        try {
            executor.submit(Runnable {
                conversation?.close()
                conversation = null
                engine?.close()
                engine = null
            }).get()
        } finally {
            executor.shutdown()
        }
    }
}
