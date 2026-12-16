package dev.bosz.ceilingcanvas.debug

import android.os.Bundle
import android.util.Log
import android.view.WindowManager
import android.widget.TextView
import androidx.activity.ComponentActivity
import dev.bosz.ceilingcanvas.storage.selftest.StorageSelfTest
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import org.json.JSONObject

class StorageSelfTestActivity : ComponentActivity() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        val status = TextView(this)
        status.textSize = 18f
        status.setPadding(48, 96, 48, 48)
        setContentView(status)
        val phase = intent.getStringExtra("phase")
        val runId = intent.getStringExtra("run")
        if (phase.isNullOrBlank() || runId.isNullOrBlank()) {
            status.text = "STORAGE_SELFTEST_NO_PHASE_OR_RUN"
            return
        }
        val runsDir = File(filesDir, "storage-selftest")
        runsDir.mkdirs()
        val runsFile = File(runsDir, ".runs")
        val seen = if (runsFile.exists()) runsFile.readLines() else emptyList()
        if (runId in seen) {
            status.text = "STORAGE_SELFTEST_SKIPPED_DUPLICATE $phase $runId"
            return
        }
        runsFile.appendText(runId + "\n")
        status.text = "STORAGE_SELFTEST_RUNNING $phase $runId"
        scope.launch {
            val json = StorageSelfTest.run(applicationContext, phase)
            val dir = File(filesDir, "storage-selftest")
            dir.mkdirs()
            val stamp = SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US).format(Date())
            val out = File(dir, "$stamp-$phase.json")
            out.writeText(json)
            val parsed = JSONObject(json)
            val summary = JSONObject()
                .put("phase", phase)
                .put("run", runId)
                .put("overall", parsed.optString("overall", "?"))
                .put("failed", parsed.optJSONArray("failed"))
                .put("timings", parsed.optJSONObject("timings"))
                .put("file", out.name)
            Log.i("CC_STORAGE_SELFTEST", summary.toString().take(3000))
            runOnUiThread { status.text = "STORAGE_SELFTEST_DONE $phase ${parsed.optString("overall", "?")} ${out.name}" }
        }
    }

    override fun onDestroy() {
        scope.cancel()
        super.onDestroy()
    }
}
