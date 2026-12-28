package dev.bosz.ctrlui.designsystem.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.Typography
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

private val CosmicColors = darkColorScheme(
    primary = Color(0xFF22C55E),
    onPrimary = Color(0xFF050608),
    secondary = Color(0xFF60A5FA),
    background = Color(0xFF050608),
    surface = Color(0xFF111720),
    surfaceVariant = Color(0xFF19212C),
    onBackground = Color(0xFFF8FAFC),
    onSurface = Color(0xFFF8FAFC),
    onSurfaceVariant = Color(0xFFA1AAB8),
    outline = Color(0xFF283342),
    error = Color(0xFFEF4444)
)

@Composable
fun CtrlUiTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = CosmicColors,
        typography = Typography(),
        content = content
    )
}
