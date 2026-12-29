package dev.bosz.ctrlui.platform.android.media

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.produceState
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import dev.bosz.ctrlui.core.model.Screen
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

@Composable
fun AndroidImageWorkspace(
    uri: String,
    screen: Screen,
    selectedNodeId: String?,
    onSelectNode: (String?) -> Unit
) {
    val resolver = LocalContext.current.contentResolver

    val bitmap by produceState<Bitmap?>(initialValue = null, key1 = uri) {
        value = withContext(Dispatchers.IO) {
            try {
                val parsed = Uri.parse(uri)
                val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                resolver.openInputStream(parsed)?.use {
                    BitmapFactory.decodeStream(it, null, bounds)
                }
                if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
                    null
                } else {
                    var sample = 1
                    while (
                        bounds.outWidth / sample > 2048 ||
                        bounds.outHeight / sample > 2048
                    ) {
                        sample *= 2
                    }
                    val options = BitmapFactory.Options().apply {
                        inSampleSize = sample
                        inPreferredConfig = Bitmap.Config.ARGB_8888
                    }
                    resolver.openInputStream(parsed)?.use {
                        BitmapFactory.decodeStream(it, null, options)
                    }
                }
            } catch (_: Exception) {
                null
            }
        }
    }

    Box(
        modifier = Modifier
            .fillMaxWidth()
            .aspectRatio(
                screen.sourceWidthPx.toFloat() / screen.sourceHeightPx.toFloat()
            )
    ) {
        if (bitmap != null) {
            Image(
                bitmap = bitmap!!.asImageBitmap(),
                contentDescription = "Ảnh nguồn và Node Bounds",
                modifier = Modifier.fillMaxWidth(),
                contentScale = ContentScale.FillBounds
            )
        }

        Canvas(
            modifier = Modifier
                .fillMaxWidth()
                .pointerInput(screen, selectedNodeId) {
                    detectTapGestures { point ->
                        val sourceX = point.x / size.width * screen.sourceWidthPx
                        val sourceY = point.y / size.height * screen.sourceHeightPx
                        val hit = screen.nodes.lastOrNull { node ->
                            val b = node.bounds
                            sourceX >= b.leftPx &&
                                sourceX <= b.leftPx + b.widthPx &&
                                sourceY >= b.topPx &&
                                sourceY <= b.topPx + b.heightPx
                        }
                        onSelectNode(hit?.id?.value)
                    }
                }
        ) {
            val scaleX = size.width / screen.sourceWidthPx.toFloat()
            val scaleY = size.height / screen.sourceHeightPx.toFloat()

            screen.nodes.forEach { node ->
                val b = node.bounds
                val selected = node.id.value == selectedNodeId
                drawRect(
                    color = if (selected) Color(0xFFFFB547) else Color(0xFF22D3EE),
                    topLeft = androidx.compose.ui.geometry.Offset(
                        b.leftPx * scaleX,
                        b.topPx * scaleY
                    ),
                    size = androidx.compose.ui.geometry.Size(
                        b.widthPx * scaleX,
                        b.heightPx * scaleY
                    ),
                    style = Stroke(width = if (selected) 3.dp.toPx() else 2.dp.toPx())
                )
            }
        }
    }
}
