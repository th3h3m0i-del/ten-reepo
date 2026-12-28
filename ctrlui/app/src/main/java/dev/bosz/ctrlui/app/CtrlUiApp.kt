package dev.bosz.ctrlui.app

import android.app.Application
import androidx.compose.runtime.Composable
import dev.bosz.ctrlui.app.navigation.NavigationHost
import dev.bosz.ctrlui.designsystem.theme.CtrlUiTheme

class CtrlUiApplication : Application() {
    lateinit var graph: AppGraph
        private set

    override fun onCreate() {
        super.onCreate()
        graph = AppGraph.create(applicationContext)
    }
}

@Composable
fun CtrlUiRoot(graph: AppGraph) {
    CtrlUiTheme {
        NavigationHost(graph = graph)
    }
}
