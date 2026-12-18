package dev.bosz.ceilingcanvas.canvas

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.calculateCentroid
import androidx.compose.foundation.gestures.calculatePan
import androidx.compose.foundation.gestures.calculateZoom
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.input.pointer.positionChange
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.drawText
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.unit.dp
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Node
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.render.DrawOp
import dev.bosz.ceilingcanvas.render.absoluteBounds
import dev.bosz.ceilingcanvas.render.buildDrawList

private val BACKGROUND_COLOR = Color(0xFFE9EDF2)
private val SELECTION_COLOR = Color(0xFF2962FF)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CanvasScreen(modifier: Modifier = Modifier) {
    var showProjects by remember { mutableStateOf(false) }
    var showAiExchange by remember { mutableStateOf(false) }
    val loaded = ProjectSession.ui
    if (loaded == null) {
        Box(modifier = modifier.fillMaxSize().background(BACKGROUND_COLOR))
        return
    }
    val ui: CanvasUiState = loaded
    val projectId = ProjectSession.currentId
    Scaffold(
        modifier = modifier,
        topBar = {
            TopAppBar(
                title = { Text("Ceiling Canvas") },
                actions = {
                    Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                        TextButton(onClick = { showAiExchange = true }) {
                            Text("Trao đổi AI")
                        }
                        TextButton(onClick = { showProjects = true }) {
                            Text("Dự án")
                        }
                    }
                },
            )
        },
        bottomBar = {
            Surface(tonalElevation = 3.dp) {
                Row(
                    modifier = Modifier.fillMaxWidth().navigationBarsPadding().padding(8.dp),
                    horizontalArrangement = Arrangement.SpaceEvenly,
                ) {
                    TextButton(onClick = { ProjectSession.update(projectId, ui, CanvasController.undo(ui)) }, enabled = ui.editor.canUndo) { Text("Hoàn tác") }
                    TextButton(onClick = { ProjectSession.update(projectId, ui, CanvasController.redo(ui)) }, enabled = ui.editor.canRedo) { Text("Làm lại") }
                    TextButton(onClick = { ProjectSession.update(projectId, ui, CanvasController.addRect(ui)) }) { Text("Thêm hình") }
                }
            }
        },
    ) { inner ->
        CanvasSurface(ui = ui, projectId = projectId, onChange = { id, expected, next -> ProjectSession.update(id, expected, next) }, modifier = Modifier.padding(inner).fillMaxSize())
    }
    if (showProjects) {
        ProjectsDialog(onDismiss = { showProjects = false })
    }
    if (showAiExchange) {
        AiExchangeDialog(
            projectId = projectId,
            ui = ui,
            onDismiss = { showAiExchange = false },
        )
    }
}

private fun subtreeIds(node: Node): Set<NodeId> {
    val out = HashSet<NodeId>()

    fun walk(n: Node) {
        out.add(n.id)
        if (n is Frame) {
            for (child in n.children) walk(child)
        }
    }

    walk(node)
    return out
}

@Composable
private fun CanvasSurface(ui: CanvasUiState, projectId: String?, onChange: (String?, CanvasUiState, CanvasUiState) -> Unit, modifier: Modifier) {
    val d = LocalDensity.current.density
    val textMeasurer = rememberTextMeasurer(cacheSize = 64)
    val ops = remember(ui.document) { buildDrawList(ui.document) }
    val dragId = ui.drag?.let { if (it.mode == DragMode.NODE) it.id else null }
    val movingIds = remember<Set<NodeId>>(ui.document, dragId) {
        val n = if (dragId != null) ui.document.find(dragId) else null
        if (n != null) subtreeIds(n) else emptySet()
    }
    val latest by rememberUpdatedState(ui)
    val latestProjectId by rememberUpdatedState(projectId)
    val latestChange by rememberUpdatedState(onChange)

    Canvas(
        modifier = modifier
            .clipToBounds()
            .background(BACKGROUND_COLOR)
            .pointerInput(d) {
                detectTapGestures(onTap = { p -> latestChange(latestProjectId, latest, CanvasController.tap(latest, p.x / d, p.y / d)) })
            }
            .pointerInput(d) {
                awaitEachGesture {
                    val down = awaitFirstDown(requireUnconsumed = false)
                    var cur = latest
                    val gestureProjectId = latestProjectId
                    val x0 = down.position.x / d
                    val y0 = down.position.y / d
                    val slop = viewConfiguration.touchSlop
                    var accum = Offset.Zero
                    var started = false
                    var nodeDrag = false
                    var cancelled = false
                    do {
                        val event = awaitPointerEvent()
                        if (event.changes.any { it.isConsumed }) {
                            cancelled = true
                        } else {
                            val pressed = event.changes.count { it.pressed }
                            if (pressed >= 2) {
                                if (nodeDrag) {
                                    val previous = cur
                                    cur = CanvasController.dragCancel(cur)
                                    latestChange(gestureProjectId, previous, cur)
                                    nodeDrag = false
                                }
                                started = true
                                val zoom = event.calculateZoom()
                                val pan = event.calculatePan()
                                val c = event.calculateCentroid(useCurrent = true)
                                if (zoom != 1f || pan != Offset.Zero) {
                                    val previous = cur
                                    cur = CanvasController.zoom(cur, zoom, c.x / d, c.y / d, pan.x / d, pan.y / d)
                                    latestChange(gestureProjectId, previous, cur)
                                    event.changes.forEach { it.consume() }
                                }
                            } else if (pressed == 1) {
                                val change = event.changes.firstOrNull { it.pressed }
                                if (change != null) {
                                    val delta = change.positionChange()
                                    if (!started) {
                                        accum += delta
                                        if (accum.getDistance() > slop) {
                                            started = true
                                            val previous = cur
                                            val tentative = CanvasController.dragStart(cur, x0, y0)
                                            if (tentative.drag?.mode == DragMode.NODE) {
                                                cur = tentative
                                                nodeDrag = true
                                            }
                                            cur = if (nodeDrag) {
                                                CanvasController.dragBy(cur, accum.x / d, accum.y / d)
                                            } else {
                                                CanvasController.pan(cur, accum.x / d, accum.y / d)
                                            }
                                            latestChange(gestureProjectId, previous, cur)
                                            change.consume()
                                        }
                                    } else if (delta != Offset.Zero) {
                                        val previous = cur
                                        cur = if (nodeDrag) {
                                            CanvasController.dragBy(cur, delta.x / d, delta.y / d)
                                        } else {
                                            CanvasController.pan(cur, delta.x / d, delta.y / d)
                                        }
                                        latestChange(gestureProjectId, previous, cur)
                                        change.consume()
                                    }
                                }
                            }
                        }
                    } while (!cancelled && event.changes.any { it.pressed })
                    if (nodeDrag) {
                        val previous = cur
                        cur = if (cancelled) CanvasController.dragCancel(cur) else CanvasController.dragEnd(cur)
                        latestChange(gestureProjectId, previous, cur)
                    }
                }
            },
    ) {
        val vp = ui.viewport
        val k = vp.scale * d
        val ox = vp.offsetX * d
        val oy = vp.offsetY * d
        val pdx = ui.previewOffset?.first ?: 0f
        val pdy = ui.previewOffset?.second ?: 0f
        for (op in ops) {
            val moving = op.id in movingIds
            val dx = if (moving) pdx else 0f
            val dy = if (moving) pdy else 0f
            when (op) {
                is DrawOp.FillRect -> drawRoundRect(
                    color = Color(op.color.argb),
                    topLeft = Offset((op.x + dx) * k + ox, (op.y + dy) * k + oy),
                    size = Size(op.width * k, op.height * k),
                    cornerRadius = CornerRadius(op.cornerRadius * k),
                )
                is DrawOp.Text -> drawText(
                    textMeasurer = textMeasurer,
                    text = op.text,
                    topLeft = Offset((op.x + dx) * k + ox, (op.y + dy) * k + oy),
                    style = TextStyle(color = Color(op.color.argb), fontSize = (op.fontSize * k).toSp()),
                )
            }
        }
        val sel = ui.selection
        if (sel != null) {
            val b = absoluteBounds(ui.document, sel)
            if (b != null) {
                val moving = sel in movingIds
                val dx = if (moving) pdx else 0f
                val dy = if (moving) pdy else 0f
                drawRect(
                    color = SELECTION_COLOR,
                    topLeft = Offset((b.x + dx) * k + ox, (b.y + dy) * k + oy),
                    size = Size(b.width * k, b.height * k),
                    style = Stroke(width = 2f * d),
                )
            }
        }
    }
}
