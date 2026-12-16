package dev.bosz.ceilingcanvas

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.material3.MaterialTheme
import dev.bosz.ceilingcanvas.canvas.CanvasScreen
import dev.bosz.ceilingcanvas.canvas.ProjectSession

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        ProjectSession.start(applicationContext)
        setContent {
            MaterialTheme {
                CanvasScreen()
            }
        }
    }

    override fun onStop() {
        super.onStop()
        ProjectSession.flush()
    }
}
