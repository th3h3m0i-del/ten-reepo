package dev.bosz.ceilingcanvas.ai.bench

import android.os.Debug
import android.os.SystemClock
import com.google.ai.edge.litertlm.Backend
import com.google.ai.edge.litertlm.ConversationConfig
import com.google.ai.edge.litertlm.Engine
import com.google.ai.edge.litertlm.EngineConfig
import com.google.ai.edge.litertlm.Tool
import com.google.ai.edge.litertlm.ToolParam
import com.google.ai.edge.litertlm.ToolSet
import com.google.ai.edge.litertlm.tool
import dev.bosz.ceilingcanvas.ai.LiteRtLmEngine
import dev.bosz.ceilingcanvas.ai.LlmBackend
import java.util.concurrent.Executors
import kotlinx.coroutines.asCoroutineDispatcher
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeout
import org.json.JSONArray
import org.json.JSONObject

class ProbeTools : ToolSet {
    @Tool(description = "Tạo một hình chữ nhật trên canvas thiết kế")
    fun setRect(
        @ToolParam(description = "Tọa độ x") x: Double,
        @ToolParam(description = "Tọa độ y") y: Double,
        @ToolParam(description = "Chiều rộng") w: Double,
        @ToolParam(description = "Chiều cao") h: Double,
        @ToolParam(description = "Tên màu, ví dụ red") color: String,
    ): Map<String, Any> = mapOf("ok" to true)
}

object AiBench {
    const val BENCH_PROMPT =
        "Hãy viết một đoạn mô tả khoảng 80 từ về cách thiết kế giao diện ứng dụng di động dễ dùng."
    const val TOOL_PROMPT =
        "Tạo một hình chữ nhật màu red rộng 200 cao 100 tại tọa độ x=20 y=40."

    private fun pssKb(): Int {
        val mi = Debug.MemoryInfo()
        Debug.getMemoryInfo(mi)
        return mi.totalPss
    }

    private fun describe(t: Throwable): String = "${t::class.java.simpleName}: ${t.message}".take(400)

    suspend fun runBench(modelPath: String, backend: LlmBackend, cacheDir: String): String {
        val out = JSONObject()
            .put("mode", "bench")
            .put("backend", backend.name)
            .put("model", modelPath.substringAfterLast('/'))
        try {
            out.put("pssBeforeKb", pssKb())
            val first = LiteRtLmEngine(modelPath, backend, cacheDir)
            try {
                val t0 = SystemClock.elapsedRealtime()
                first.load()
                out.put("loadMs1", SystemClock.elapsedRealtime() - t0)
                out.put("pssAfterLoadKb", pssKb())
                var firstChunkMs = -1L
                var chunks = 0
                var chars = 0
                val preview = StringBuilder()
                val tg = SystemClock.elapsedRealtime()
                withTimeout(240_000L) {
                    first.ask(BENCH_PROMPT).collect { piece ->
                        if (chunks == 0) firstChunkMs = SystemClock.elapsedRealtime() - tg
                        chunks++
                        chars += piece.length
                        if (preview.length < 200) preview.append(piece)
                    }
                }
                val genMs = SystemClock.elapsedRealtime() - tg
                out.put("firstChunkMs", firstChunkMs)
                out.put("genMs", genMs)
                out.put("chunks", chunks)
                out.put("chars", chars)
                if (genMs > 0) {
                    out.put("chunksPerSec", Math.round(chunks * 10000.0 / genMs) / 10.0)
                    out.put("charsPerSec", Math.round(chars * 10000.0 / genMs) / 10.0)
                }
                out.put("pssAfterGenKb", pssKb())
                out.put("preview", preview.toString().take(200))
            } finally {
                runCatching { first.close() }
            }
            val second = LiteRtLmEngine(modelPath, backend, cacheDir)
            try {
                val t2 = SystemClock.elapsedRealtime()
                second.load()
                out.put("loadMs2", SystemClock.elapsedRealtime() - t2)
            } finally {
                runCatching { second.close() }
            }
        } catch (t: Throwable) {
            out.put("error", describe(t))
        }
        return out.toString()
    }

    suspend fun runTools(modelPath: String, backend: LlmBackend, cacheDir: String, trials: Int): String {
        val out = JSONObject()
            .put("mode", "tools")
            .put("backend", backend.name)
            .put("model", modelPath.substringAfterLast('/'))
            .put("trials", trials)
        val executor = Executors.newSingleThreadExecutor { r -> Thread(r, "probe-owner") }
        val dispatcher = executor.asCoroutineDispatcher()
        try {
            withContext(dispatcher) {
                val chosen = if (backend == LlmBackend.GPU) Backend.GPU() else Backend.CPU()
                val engine = Engine(EngineConfig(modelPath = modelPath, backend = chosen, cacheDir = cacheDir))
                try {
                    val t0 = SystemClock.elapsedRealtime()
                    engine.initialize()
                    out.put("loadMs", SystemClock.elapsedRealtime() - t0)
                    var ok = 0
                    val rows = JSONArray()
                    for (i in 1..trials) {
                        val config = ConversationConfig(
                            tools = listOf(tool(ProbeTools())),
                            automaticToolCalling = false,
                        )
                        engine.createConversation(config).use { conv ->
                            val tc = SystemClock.elapsedRealtime()
                            val msg = conv.sendMessage(TOOL_PROMPT)
                            val ms = SystemClock.elapsedRealtime() - tc
                            val calls = msg.toolCalls
                            val call = calls.firstOrNull()
                            val argsText = call?.arguments?.toString().orEmpty()
                            val nameOk = call != null &&
                                call.name.replace("_", "").equals("setRect", ignoreCase = true)
                            val argsOk = listOf("20", "40", "200", "100").all { argsText.contains(it) } &&
                                argsText.contains("red", ignoreCase = true)
                            if (nameOk && argsOk) ok++
                            rows.put(
                                JSONObject()
                                    .put("trial", i)
                                    .put("ms", ms)
                                    .put("calls", calls.size)
                                    .put("name", call?.name ?: "")
                                    .put("args", argsText.take(160))
                                    .put("text", msg.toString().take(120))
                                    .put("ok", nameOk && argsOk),
                            )
                        }
                    }
                    out.put("okCount", ok)
                    out.put("rows", rows)
                } finally {
                    runCatching { engine.close() }
                }
            }
        } catch (t: Throwable) {
            out.put("error", describe(t))
        } finally {
            executor.shutdown()
        }
        return out.toString()
    }
}
