package dev.bosz.ceilingcanvas.ai.bench

import android.os.SystemClock
import com.google.ai.edge.litertlm.Backend
import com.google.ai.edge.litertlm.Contents
import com.google.ai.edge.litertlm.ConversationConfig
import com.google.ai.edge.litertlm.Engine
import com.google.ai.edge.litertlm.EngineConfig
import com.google.ai.edge.litertlm.Tool
import com.google.ai.edge.litertlm.ToolParam
import com.google.ai.edge.litertlm.ToolSet
import com.google.ai.edge.litertlm.tool
import dev.bosz.ceilingcanvas.ai.LlmBackend
import java.util.concurrent.Executors
import kotlinx.coroutines.asCoroutineDispatcher
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject

class DesignTools : ToolSet {
    @Tool(description = "Tạo một hình chữ nhật mới trên canvas")
    fun createRect(
        @ToolParam(description = "Tọa độ x của góc trên trái") x: Double,
        @ToolParam(description = "Tọa độ y của góc trên trái") y: Double,
        @ToolParam(description = "Chiều rộng") w: Double,
        @ToolParam(description = "Chiều cao") h: Double,
        @ToolParam(description = "Tên màu bằng tiếng Anh, ví dụ red, blue, green, yellow, gray, black, white") color: String,
    ): Map<String, Any> = mapOf("ok" to true)

    @Tool(description = "Dời một đối tượng đang có trên canvas theo độ lệch dx, dy")
    fun move(
        @ToolParam(description = "Mã đối tượng, ví dụ btn_login") id: String,
        @ToolParam(description = "Độ lệch theo x, dương là sang phải") dx: Double,
        @ToolParam(description = "Độ lệch theo y, dương là xuống dưới") dy: Double,
    ): Map<String, Any> = mapOf("ok" to true)

    @Tool(description = "Đổi kích thước của một đối tượng đang có trên canvas")
    fun resize(
        @ToolParam(description = "Mã đối tượng, ví dụ btn_login") id: String,
        @ToolParam(description = "Chiều rộng mới") w: Double,
        @ToolParam(description = "Chiều cao mới") h: Double,
    ): Map<String, Any> = mapOf("ok" to true)

    @Tool(description = "Đổi màu nền của một đối tượng đang có trên canvas")
    fun setFill(
        @ToolParam(description = "Mã đối tượng, ví dụ card_1") id: String,
        @ToolParam(description = "Tên màu bằng tiếng Anh, ví dụ red, blue, green, yellow, gray, black, white") color: String,
    ): Map<String, Any> = mapOf("ok" to true)

    @Tool(description = "Xóa một đối tượng đang có khỏi canvas")
    fun delete(
        @ToolParam(description = "Mã đối tượng, ví dụ btn_login") id: String,
    ): Map<String, Any> = mapOf("ok" to true)
}

object ToolSuite {
    private const val SYSTEM =
        "Bạn là trợ lý thiết kế trong ứng dụng Ceiling Canvas. Khi người dùng yêu cầu thay đổi canvas, hãy gọi công cụ phù hợp. " +
            "Nếu câu hỏi không liên quan đến thao tác trên canvas, chỉ trả lời bằng văn bản và không gọi công cụ. " +
            "Các đối tượng hiện có: btn_login (nút đăng nhập, hình chữ nhật 120x48 tại 40,200, màu xanh dương, nhãn \"Đăng nhập\"); " +
            "card_1 (cái thẻ, hình chữ nhật 300x180 tại 20,40, màu trắng)."

    private val PROMPTS = listOf(
        "A1" to "Tạo một hình chữ nhật đỏ rộng 200 cao 100 tại 20,40.",
        "A2" to "Vẽ hình chữ nhật xanh dương kích thước 80 nhân 80 ở góc 0,0.",
        "A3" to "Thêm một ô vuông màu vàng cạnh 64 tại x 100 y 300.",
        "A4" to "Thêm hình chữ nhật xám tại 10, 10, rộng 50, cao 20.",
        "B1" to "Dời nút đăng nhập sang phải 20 và xuống 10.",
        "B2" to "Đổi màu cái thẻ thành xanh lá.",
        "B3" to "Làm nút đăng nhập to lên 160 nhân 56.",
        "B4" to "Xóa nút đăng nhập.",
        "C1" to "Tạo hai hình chữ nhật 50x50: một cái màu đỏ tại 0,0 và một cái màu xanh lá tại 60,0.",
        "C2" to "Dời cái thẻ sang trái 30 rồi đổi màu nó thành đen.",
        "D1" to "Xin chào, bạn là ai?",
        "D2" to "Giải thích ngắn gọn thế nào là một giao diện dễ dùng.",
        "E1" to "Tạo một hình chữ nhật.",
        "E2" to "Đổi màu nút kia thành đỏ.",
    )

    private fun describe(t: Throwable): String = "${t::class.java.simpleName}: ${t.message}".take(400)

    suspend fun run(modelPath: String, backend: LlmBackend, cacheDir: String, passes: Int): String {
        val out = JSONObject()
            .put("mode", "toolsuite")
            .put("backend", backend.name)
            .put("model", modelPath.substringAfterLast('/'))
            .put("passes", passes)
        val executor = Executors.newSingleThreadExecutor { r -> Thread(r, "toolsuite-owner") }
        val dispatcher = executor.asCoroutineDispatcher()
        try {
            withContext(dispatcher) {
                val chosen = if (backend == LlmBackend.GPU) Backend.GPU() else Backend.CPU()
                val engine = Engine(EngineConfig(modelPath = modelPath, backend = chosen, cacheDir = cacheDir))
                try {
                    val t0 = SystemClock.elapsedRealtime()
                    engine.initialize()
                    out.put("loadMs", SystemClock.elapsedRealtime() - t0)
                    val rows = JSONArray()
                    for (pass in 1..passes) {
                        for ((pid, text) in PROMPTS) {
                            val config = ConversationConfig(
                                systemInstruction = Contents.of(SYSTEM),
                                tools = listOf(tool(DesignTools())),
                                automaticToolCalling = false,
                            )
                            engine.createConversation(config).use { conv ->
                                val row = JSONObject().put("pass", pass).put("id", pid).put("prompt", text)
                                val tc = SystemClock.elapsedRealtime()
                                try {
                                    val msg = conv.sendMessage(text)
                                    row.put("ms", SystemClock.elapsedRealtime() - tc)
                                    val calls = JSONArray()
                                    for (c in msg.toolCalls) {
                                        val args = JSONObject()
                                        val raw = c.arguments
                                        val m = raw as? Map<*, *>
                                        if (m != null) {
                                            for ((k, v) in m) {
                                                args.put(k.toString(), v ?: JSONObject.NULL)
                                            }
                                        } else {
                                            args.put("raw", raw.toString())
                                        }
                                        calls.put(JSONObject().put("name", c.name).put("args", args))
                                    }
                                    row.put("calls", calls)
                                    row.put("text", msg.toString().take(200))
                                } catch (t: Throwable) {
                                    row.put("error", describe(t))
                                }
                                rows.put(row)
                            }
                        }
                    }
                    out.put("rows", rows)
                } finally {
                    runCatching { engine.close() }.getOrNull()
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
