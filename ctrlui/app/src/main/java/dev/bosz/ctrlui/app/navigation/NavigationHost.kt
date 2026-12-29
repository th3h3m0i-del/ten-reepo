package dev.bosz.ctrlui.app.navigation

import androidx.activity.compose.BackHandler
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.runtime.setValue
import dev.bosz.ctrlui.app.AppGraph
import dev.bosz.ctrlui.features.build.BuildSourceScreen
import dev.bosz.ctrlui.platform.android.media.rememberSystemImagePicker
import dev.bosz.ctrlui.platform.android.media.AndroidSelectedImagePreview
import dev.bosz.ctrlui.platform.android.media.AndroidImageWorkspace
import dev.bosz.ctrlui.features.shell.AppShellScreen
import dev.bosz.ctrlui.features.shell.FeaturePlaceholderScreen
import dev.bosz.ctrlui.features.shell.LiveTypeSelectionScreen

@Composable
fun NavigationHost(graph: AppGraph) {
    val imagePicker = rememberSystemImagePicker()
    var state by rememberSaveable(stateSaver = NavigationStateSaver) {
        mutableStateOf(NavigationState.initial())
    }
    val stateHolder = rememberSaveableStateHolder()

    BackHandler(enabled = state.backStack.size > 1) {
        state = state.back()
    }

    val activeEntry = state.currentEntry

    stateHolder.SaveableStateProvider(activeEntry.id) {
        when (activeEntry.destination) {
            Destination.HOME -> AppShellScreen(
                versionName = graph.versionName,
                onNavigate = { destination ->
                    state = state.navigate(destination)
                }
            )

            Destination.BUILD -> BuildSourceScreen(
                sessionId = activeEntry.id,
                imagePicker = imagePicker,
                loadTemplates = graph.loadTemplates,
                validateImageInput = graph.validateImageInput,
                analyzeStaticImage = graph.analyzeStaticImage,
                sessionStore = graph.buildSourceSessions,
                imagePreview = { uri, mimeType, onClear ->
                    AndroidSelectedImagePreview(
                        uri = uri,
                        mimeType = mimeType,
                        onClearSelection = onClear
                    )
                },
                imageWorkspace = { uri, screen, selectedNodeId, onSelectNode ->
                    AndroidImageWorkspace(
                        uri = uri,
                        screen = screen,
                        selectedNodeId = selectedNodeId,
                        onSelectNode = onSelectNode
                    )
                },
                onBack = {
                    state = state.back()
                }
            )

            Destination.LIVE_TYPE -> LiveTypeSelectionScreen(
                onNavigate = { destination ->
                    state = state.navigate(destination)
                },
                onBack = {
                    state = state.back()
                }
            )

            else -> FeaturePlaceholderScreen(
                destination = activeEntry.destination,
                onBack = {
                    state = state.back()
                }
            )
        }
    }
}
