package dev.bosz.ctrlui.platform.android.media

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.gestures.rememberTransformableState
import androidx.compose.foundation.gestures.transformable
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.produceState
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.dp
import dev.bosz.ctrlui.core.model.Screen
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlin.math.max
import kotlin.math.min

@Composable
fun AndroidImageWorkspace(
    uri: String,
    screen: Screen,
    selectedNodeId: String?,
    onSelectNode: (String?) -> Unit
) {
    val resolver = LocalContext.current.contentResolver

    val bitmap by produceState<Bitmap?>(
        initialValue = null,
        key1 = uri
    ) {
        value = withContext(Dispatchers.IO) {
            try {
                val parsed = Uri.parse(uri)
                val bounds = BitmapFactory.Options().apply {
                    inJustDecodeBounds = true
                }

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

    var zoom by remember(uri, screen.id) {
        mutableFloatStateOf(1f)
    }
    var pan by remember(uri, screen.id) {
        mutableStateOf(Offset.Zero)
    }
    var viewportSize by remember(uri, screen.id) {
        mutableStateOf(IntSize.Zero)
    }

    val transformState = rememberTransformableState {
        zoomChange,
        panChange,
        _ ->

        val width = viewportSize.width.toFloat()
        val height = viewportSize.height.toFloat()
        if (width > 0f && height > 0f) {
            val fitScale = min(
                width / screen.sourceWidthPx.toFloat(),
                height / screen.sourceHeightPx.toFloat()
            )
            val newZoom = (zoom * zoomChange).coerceIn(1f, 8f)
            val imageWidth = screen.sourceWidthPx * fitScale * newZoom
            val imageHeight = screen.sourceHeightPx * fitScale * newZoom

            val maxPanX = max(0f, (imageWidth - width) / 2f)
            val maxPanY = max(0f, (imageHeight - height) / 2f)
            val nextPan = pan + panChange

            zoom = newZoom
            pan = Offset(
                x = nextPan.x.coerceIn(-maxPanX, maxPanX),
                y = nextPan.y.coerceIn(-maxPanY, maxPanY)
            )
        }
    }

    Canvas(
        modifier = Modifier
            .fillMaxSize()
            .onSizeChanged { viewportSize = it }
            .transformable(state = transformState)
            .pointerInput(screen, selectedNodeId, zoom, pan, viewportSize) {
                detectTapGestures { point ->
                    val width = size.width.toFloat()
                    val height = size.height.toFloat()

                    if (
                        width <= 0f ||
                        height <= 0f ||
                        screen.sourceWidthPx <= 0 ||
                        screen.sourceHeightPx <= 0
                    ) {
                        onSelectNode(null)
                    } else {
                        val fitScale = min(
                            width / screen.sourceWidthPx.toFloat(),
                            height / screen.sourceHeightPx.toFloat()
                        )
                        val imageWidth =
                            screen.sourceWidthPx * fitScale * zoom
                        val imageHeight =
                            screen.sourceHeightPx * fitScale * zoom
                        val imageLeft =
                            (width - imageWidth) / 2f + pan.x
                        val imageTop =
                            (height - imageHeight) / 2f + pan.y

                        val localX = point.x - imageLeft
                        val localY = point.y - imageTop

                        if (
                            localX < 0f ||
                            localY < 0f ||
                            localX > imageWidth ||
                            localY > imageHeight
                        ) {
                            onSelectNode(null)
                        } else {
                            val sourceX = localX / (fitScale * zoom)
                            val sourceY = localY / (fitScale * zoom)

                            val hit = screen.nodes.lastOrNull { node ->
                                val bounds = node.bounds
                                sourceX >= bounds.leftPx &&
                                    sourceX <= bounds.leftPx + bounds.widthPx &&
                                    sourceY >= bounds.topPx &&
                                    sourceY <= bounds.topPx + bounds.heightPx
                            }

                            onSelectNode(hit?.id?.value)
                        }
                    }
                }
            }
    ) {
        val width = size.width
        val height = size.height

        if (
            width > 0f &&
            height > 0f &&
            screen.sourceWidthPx > 0 &&
            screen.sourceHeightPx > 0
        ) {
            val fitScale = min(
                width / screen.sourceWidthPx.toFloat(),
                height / screen.sourceHeightPx.toFloat()
            )
            val imageWidth = screen.sourceWidthPx * fitScale * zoom
            val imageHeight = screen.sourceHeightPx * fitScale * zoom
            val imageLeft = (width - imageWidth) / 2f + pan.x
            val imageTop = (height - imageHeight) / 2f + pan.y

            bitmap?.let {
                drawImage(
                    image = it.asImageBitmap(),
                    dstOffset = androidx.compose.ui.unit.IntOffset(
                        imageLeft.toInt(),
                        imageTop.toInt()
                    ),
                    dstSize = IntSize(
                        imageWidth.toInt().coerceAtLeast(1),
                        imageHeight.toInt().coerceAtLeast(1)
                    )
                )
            }

            val scale = fitScale * zoom

            screen.nodes
                .filterNot { it.id.value == selectedNodeId }
                .forEach { node ->
                    val bounds = node.bounds

                    drawRect(
                        color = Color(0xFF22D3EE),
                        topLeft = Offset(
                            imageLeft + bounds.leftPx * scale,
                            imageTop + bounds.topPx * scale
                        ),
                        size = Size(
                            bounds.widthPx * scale,
                            bounds.heightPx * scale
                        ),
                        style = Stroke(width = 1.5.dp.toPx())
                    )
                }

            screen.nodes
                .firstOrNull { it.id.value == selectedNodeId }
                ?.let { node ->
                    val bounds = node.bounds
                    val topLeft = Offset(
                        imageLeft + bounds.leftPx * scale,
                        imageTop + bounds.topPx * scale
                    )
                    val boundsSize = Size(
                        bounds.widthPx * scale,
                        bounds.heightPx * scale
                    )

                    drawRect(
                        color = Color(0xFFFFB547).copy(alpha = 0.16f),
                        topLeft = topLeft,
                        size = boundsSize
                    )
                    drawRect(
                        color = Color(0xFFFFB547),
                        topLeft = topLeft,
                        size = boundsSize,
                        style = Stroke(width = 3.dp.toPx())
                    )
                }
        }
    }
}
