package dev.bosz.ceilingcanvas.debug

import android.os.Bundle
import android.util.Log
import android.view.WindowManager
import android.widget.TextView
import androidx.activity.ComponentActivity
import dev.bosz.ceilingcanvas.ai.LlmBackend
import dev.bosz.ceilingcanvas.ai.bench.AiBench
import dev.bosz.ceilingcanvas.ai.bench.ToolSuite
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

class AiBenchActivity : ComponentActivity() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        val status = TextView(this)
        status.textSize = 18f
        status.setPadding(48, 96, 48, 48)
        setContentView(status)

        val modelName = intent.getStringExtra("model")
        val backend = if (intent.getStringExtra("backend").equals("CPU", ignoreCase = true)) {
            LlmBackend.CPU
        } else {
            LlmBackend.GPU
        }
        val mode = intent.getStringExtra("mode") ?: "bench"
        val trials = intent.getIntExtra("trials", 5)
        val passes = intent.getIntExtra("passes", 2)
        if (modelName.isNullOrBlank() || modelName.contains('/')) {
            status.text = "AI_BENCH_MISSING_MODEL"
            return
        }
        val modelFile = File(filesDir, modelName)
        if (!modelFile.isFile) {
            status.text = "AI_BENCH_MODEL_NOT_FOUND"
            return
        }
        status.text = "AI_BENCH_RUNNING $mode $modelName ${backend.name}"
        val cachePath = applicationContext.cacheDir.path
        scope.launch {
            val json = when (mode) {
                "tools" -> AiBench.runTools(modelFile.absolutePath, backend, cachePath, trials)
                "toolsuite" -> ToolSuite.run(modelFile.absolutePath, backend, cachePath, passes)
                else -> AiBench.runBench(modelFile.absolutePath, backend, cachePath)
            }
            val dir = File(filesDir, "ai-bench")
            dir.mkdirs()
            val stamp = SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US).format(Date())
            val out = File(dir, "$stamp-$mode-${modelName.removeSuffix(".litertlm")}-${backend.name}.json")
            out.writeText(json)
            Log.i("CC_AI_BENCH", json.take(3000))
            runOnUiThread { status.text = "AI_BENCH_DONE ${out.name}" }
        }
    }

    override fun onDestroy() {
        scope.cancel()
        super.onDestroy()
    }
}
