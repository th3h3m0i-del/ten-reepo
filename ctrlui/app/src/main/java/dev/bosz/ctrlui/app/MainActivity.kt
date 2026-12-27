package dev.bosz.ctrlui.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val graph = (application as CtrlUiApplication).graph
        setContent {
            CtrlUiRoot(graph = graph)
        }
    }
}
