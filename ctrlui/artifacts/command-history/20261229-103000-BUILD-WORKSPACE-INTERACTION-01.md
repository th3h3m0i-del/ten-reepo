# 20261229-103000-BUILD-WORKSPACE-INTERACTION-01

- Status: GENERATED (runtime Unit Test exit: 1)

- Baseline: th3h3m0i-del/ten-reepo / main / c930587d43625960806640abc052a45d0dd0f9f5

- Scope: Workspace unified image/BBox viewport, pinch zoom/pan, selected BBox emphasis, collapsed/synchronized Node panel.

- Files: AndroidImageWorkspace.kt, BuildSourceScreen.kt, Progress.md.

- Backup: /data/data/com.termux/files/home/None/backup/ctrlui/20261229-103000-BUILD-WORKSPACE-INTERACTION-01

- Temp: /data/data/com.termux/files/home/None/tmp/ctrlui/20261229-103000-BUILD-WORKSPACE-INTERACTION-01

## Exact command
```bash
shopt -s expand_aliases
unset BASH_ENV
if [ -n "${WW_LIVE_ENV:-}" ] && [ -r "$WW_LIVE_ENV" ]; then
	source "$WW_LIVE_ENV"
else
	if [ -f "/data/data/com.termux/files/home/WWW/config/dump/aliases" ]; then source "/data/data/com.termux/files/home/WWW/config/dump/aliases"; elif [ -f "$HOME/.bash_aliases" ]; then source "$HOME/.bash_aliases"; fi
	if [ -f "/data/data/com.termux/files/home/WWW/config/dump/functions" ]; then source "/data/data/com.termux/files/home/WWW/config/dump/functions"; elif [ -f "$HOME/.bash_functions" ]; then source "$HOME/.bash_functions"; fi
fi
ẃ() { WW_ROOT="/data/data/com.termux/files/home/WWW" command "/data/data/com.termux/files/home/WWW/bin/ww-bin" "$@"; }
termux-clipboard-get() {
	if [ -n "${WW_FAKE_CLIP:-}" ] && [ -f "$WW_FAKE_CLIP" ]; then
		cat "$WW_FAKE_CLIP"
	else
		command termux-clipboard-get "$@"
	fi
}
termux-clipboard-set() {
	if [ -n "${WW_FAKE_CLIP:-}" ]; then
		cat > "$WW_FAKE_CLIP"
	else
		command termux-clipboard-set "$@"
	fi
}
# Xtrace (default OFF, WW_XTRACE=1 on)
if [ "${WW_XTRACE:-0}" = "1" ]; then
  exec 10>"$WW_XTRACE_LOG" 2>/dev/null
  export BASH_XTRACEFD=10
  export PS4='__WWXT__ L${LINENO}: '
  set -x
fi
# DEBUG trap (default ON, WW_DEBUG_TRAP=0 off)
if [ "${WW_DEBUG_TRAP:-1}" != "0" ]; then
  __ww_trap() { if [ -n "${__WW_IN_TRAP:-}" ]; then return; fi; __WW_IN_TRAP=1; printf '%s\n' "$BASH_COMMAND" >> "$WW_TRAP_LOG"; unset __WW_IN_TRAP; }
  trap '__ww_trap' DEBUG
fi
# __WW_CONTENT_START__
#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION="20261229-103000-BUILD-WORKSPACE-INTERACTION-01"
REPO="th3h3m0i-del/ten-reepo"
BRANCH="main"
BASELINE="c930587d43625960806640abc052a45d0dd0f9f5"

GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
BACKUP_ROOT="$HOME/None/backup/ctrlui/$SESSION"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

WORKSPACE="$SOURCE_ROOT/platform/android/src/main/java/dev/bosz/ctrlui/platform/android/media/AndroidImageWorkspace.kt"
SCREEN="$SOURCE_ROOT/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
PROGRESS="$SOURCE_ROOT/Progress.md"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"

mkdir -p "$BACKUP_ROOT" "$TMP_ROOT" "$HISTORY_DIR"
chmod 700 "$BACKUP_ROOT" "$TMP_ROOT"

printf '%s\n' "========== SETUP =========="
printf 'SESSION=%s\n' "$SESSION"
printf 'REPOSITORY=%s\n' "$REPO"
printf 'BRANCH=%s\n' "$BRANCH"
printf 'CLOUD_BASELINE=%s\n' "$BASELINE"
printf 'GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'BACKUP_ROOT=%s\n' "$BACKUP_ROOT"
printf 'TMP_ROOT=%s\n' "$TMP_ROOT"

for cmd in realpath git date mkdir chmod cp mv cat awk sed grep sha256sum; do
    command -v "$cmd" >/dev/null 2>&1 || {
        printf '[SETUP_FAIL] missing command: %s\n' "$cmd"
        exit 1
    }
done

test -f "$WORKSPACE"
test -f "$SCREEN"
test -f "$PROGRESS"
test -f "$BUILD_SCRIPT"

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
printf 'LOCAL_HEAD=%s\n' "$LOCAL_HEAD"

# ==================== MUTATE ====================
printf '\n%s\n' "========== MUTATE =========="

# Preserve exact pre-mutation versions.
cp -p "$WORKSPACE" "$BACKUP_ROOT/AndroidImageWorkspace.kt.before"
cp -p "$SCREEN" "$BACKUP_ROOT/BuildSourceScreen.kt.before"
cp -p "$PROGRESS" "$BACKUP_ROOT/Progress.md.before"

printf '[BACKUP] %s\n' "$BACKUP_ROOT"

# One Canvas owns image rendering, bounds rendering, hit-testing and transforms.
WORKSPACE_TMP="$TMP_ROOT/AndroidImageWorkspace.kt.new"

cat > "$WORKSPACE_TMP" <<'KOTLIN'
package dev.bosz.ctrlui.platform.android.media

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.gestures.rememberTransformableState
import androidx.compose.foundation.gestures.transformable
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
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
            centroid ->

        val oldZoom = zoom
        val newZoom = (oldZoom * zoomChange).coerceIn(1f, 8f)
        val ratio = newZoom / oldZoom

        val transformedPan =
            (pan - centroid) * ratio + centroid + panChange

        val maxPanX = max(
            0f,
            viewportSize.width * (newZoom - 1f) / 2f
        )
        val maxPanY = max(
            0f,
            viewportSize.height * (newZoom - 1f) / 2f
        )

        zoom = newZoom
        pan = Offset(
            x = transformedPan.x.coerceIn(-maxPanX, maxPanX),
            y = transformedPan.y.coerceIn(-maxPanY, maxPanY)
        )
    }

    val aspectRatio =
        screen.sourceWidthPx.toFloat() /
            screen.sourceHeightPx.toFloat()

    Canvas(
        modifier = Modifier
            .fillMaxWidth()
            .aspectRatio(aspectRatio)
            .onSizeChanged { viewportSize = it }
            .transformable(state = transformState)
            .pointerInput(screen, selectedNodeId, zoom, pan, viewportSize) {
                detectTapGestures { point ->
                    val width = size.width.toFloat()
                    val height = size.height.toFloat()

                    val imageWidth = width * zoom
                    val imageHeight = height * zoom
                    val imageLeft = (width - imageWidth) / 2f + pan.x
                    val imageTop = (height - imageHeight) / 2f + pan.y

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
                        val sourceX =
                            localX / imageWidth * screen.sourceWidthPx
                        val sourceY =
                            localY / imageHeight * screen.sourceHeightPx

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
    ) {
        val width = size.width
        val height = size.height

        val imageWidth = width * zoom
        val imageHeight = height * zoom
        val imageLeft = (width - imageWidth) / 2f + pan.x
        val imageTop = (height - imageHeight) / 2f + pan.y

        val destinationOffset = Offset(imageLeft, imageTop)
        val destinationSize = Size(imageWidth, imageHeight)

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

        val scaleX = imageWidth / screen.sourceWidthPx.toFloat()
        val scaleY = imageHeight / screen.sourceHeightPx.toFloat()

        // Draw ordinary bounds first. The selected Node is drawn last.
        screen.nodes
            .filterNot { it.id.value == selectedNodeId }
            .forEach { node ->
                val bounds = node.bounds

                drawRect(
                    color = Color(0xFF22D3EE),
                    topLeft = Offset(
                        imageLeft + bounds.leftPx * scaleX,
                        imageTop + bounds.topPx * scaleY
                    ),
                    size = Size(
                        bounds.widthPx * scaleX,
                        bounds.heightPx * scaleY
                    ),
                    style = Stroke(width = 1.5.dp.toPx())
                )
            }

        screen.nodes
            .firstOrNull { it.id.value == selectedNodeId }
            ?.let { node ->
                val bounds = node.bounds
                val topLeft = Offset(
                    imageLeft + bounds.leftPx * scaleX,
                    imageTop + bounds.topPx * scaleY
                )
                val boundsSize = Size(
                    bounds.widthPx * scaleX,
                    bounds.heightPx * scaleY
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
KOTLIN

# Remove unused local variables from the Canvas drawing block without
# changing the single-viewport coordinate transform.
sed -i '/        val destinationOffset = Offset(imageLeft, imageTop)/d; /        val destinationSize = Size(imageWidth, imageHeight)/d' "$WORKSPACE_TMP"

mv -f "$WORKSPACE_TMP" "$WORKSPACE"
printf '[MUTATE] AndroidImageWorkspace.kt written\n'

# Add the collapsed/selected/expanded Node panel.
SCREEN_TMP="$TMP_ROOT/BuildSourceScreen.kt.new"

cat > "$SCREEN_TMP" <<'KOTLIN'
package dev.bosz.ctrlui.features.build

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.bosz.ctrlui.core.application.build.AnalyzeStaticImageUseCase
import dev.bosz.ctrlui.core.application.build.LoadTemplatesResult
import dev.bosz.ctrlui.core.application.build.LoadTemplatesUseCase
import dev.bosz.ctrlui.core.application.build.ValidateImageInputUseCase
import dev.bosz.ctrlui.core.contracts.build.ImageInputValidationResult
import dev.bosz.ctrlui.core.model.Node
import dev.bosz.ctrlui.core.model.Screen
import dev.bosz.ctrlui.core.contracts.media.ImagePicker
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.launch
import java.util.UUID

@Composable
fun BuildSourceScreen(
    sessionId: String,
    imagePicker: ImagePicker,
    loadTemplates: LoadTemplatesUseCase,
    validateImageInput: ValidateImageInputUseCase,
    analyzeStaticImage: AnalyzeStaticImageUseCase,
    sessionStore: BuildSourceSessionStore,
    imagePreview: @Composable (String, String, () -> Unit) -> Unit,
    imageWorkspace: @Composable (String, Screen, String?, (String?) -> Unit) -> Unit,
    onBack: () -> Unit
) {
    var state by remember(sessionId) {
        mutableStateOf(sessionStore.get(sessionId))
    }
    val scope = rememberCoroutineScope()

    fun dispatch(event: BuildSourceEvent) {
        state = reduceBuildSourceState(state, event)
        sessionStore.save(sessionId, state)
    }

    fun startAnalysis(uri: String) {
        val requestId = UUID.randomUUID().toString()
        dispatch(BuildSourceEvent.AnalysisStarted(requestId))
        scope.launch {
            try {
                val screen = analyzeStaticImage.execute(uri)
                dispatch(BuildSourceEvent.AnalysisSucceeded(requestId, screen))
            } catch (cancelled: CancellationException) {
                throw cancelled
            } catch (failure: Exception) {
                val message = failure.message
                    ?.takeIf { it.isNotBlank() }
                    ?: "Không thể phân tích ảnh. Kiểm tra quyền đọc ảnh rồi thử lại."
                dispatch(BuildSourceEvent.AnalysisFailed(requestId, message))
            }
        }
    }

    BackHandler(enabled = state.isPreparing) {
        dispatch(BuildSourceEvent.BackToSource)
    }

    BuildSourceContent(
        state = state,
        imagePreview = imagePreview,
        imageWorkspace = imageWorkspace,
        onBack = {
            if (state.isPreparing) {
                dispatch(BuildSourceEvent.BackToSource)
            } else {
                onBack()
            }
        },
        onChooseImage = {
            dispatch(BuildSourceEvent.ImagePickerOpened)
            imagePicker.launch { uri ->
                if (uri == null) {
                    dispatch(BuildSourceEvent.ImagePickerCancelled)
                } else {
                    val requestId = UUID.randomUUID().toString()
                    dispatch(BuildSourceEvent.ImagePicked(requestId, uri))
                    scope.launch {
                        when (val result = validateImageInput.execute(uri)) {
                            is ImageInputValidationResult.Valid ->
                                dispatch(BuildSourceEvent.ImageValidated(requestId, uri, result.mimeType))
                            is ImageInputValidationResult.Invalid ->
                                dispatch(BuildSourceEvent.ImageRejected(requestId, result.reason))
                        }
                    }
                }
            }
        },
        onOpenTemplates = {
            dispatch(BuildSourceEvent.TemplatesRequested)
            scope.launch {
                when (val result = loadTemplates.execute()) {
                    is LoadTemplatesResult.Available ->
                        dispatch(
                            BuildSourceEvent.TemplatesLoaded(
                                result.templates.map {
                                    TemplateOption(it.id, it.name)
                                }
                            )
                        )
                    LoadTemplatesResult.Unavailable ->
                        dispatch(BuildSourceEvent.TemplatesUnavailable)
                    is LoadTemplatesResult.Failed ->
                        dispatch(BuildSourceEvent.TemplatesFailed(result.reason))
                    LoadTemplatesResult.Cancelled ->
                        dispatch(
                            BuildSourceEvent.TemplatesFailed(
                                "Tác vụ tải kho mẫu đã bị hủy."
                            )
                        )
                }
            }
        },
        onSelectTemplate = { option ->
            dispatch(BuildSourceEvent.TemplateSelected(option))
        },
        onClearSelection = {
            dispatch(BuildSourceEvent.SelectionCleared)
        },
        onContinue = {
            val selected = state.selection
            dispatch(BuildSourceEvent.ContinueToPreparation)
            if (selected is BuildSourceSelection.Image) {
                startAnalysis(selected.uri)
            }
        },
        onRetryAnalysis = {
            val selected = state.selection
            if (selected is BuildSourceSelection.Image) {
                startAnalysis(selected.uri)
            }
        },
        onSelectNode = { nodeId ->
            dispatch(BuildSourceEvent.NodeSelected(nodeId))
        }
    )
}

@Composable
private fun BuildSourceContent(
    state: BuildSourceUiState,
    imagePreview: @Composable (String, String, () -> Unit) -> Unit,
    imageWorkspace: @Composable (String, Screen, String?, (String?) -> Unit) -> Unit,
    onBack: () -> Unit,
    onChooseImage: () -> Unit,
    onOpenTemplates: () -> Unit,
    onSelectTemplate: (TemplateOption) -> Unit,
    onClearSelection: () -> Unit,
    onContinue: () -> Unit,
    onRetryAnalysis: () -> Unit,
    onSelectNode: (String?) -> Unit
) {
    Scaffold(containerColor = Color(0xFF050608)) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp, vertical = 14.dp),
            verticalArrangement = Arrangement.Top
        ) {
            TextButton(onClick = onBack) {
                Text("← Quay lại", color = Color(0xFFA1AAB8))
            }

            Spacer(Modifier.height(12.dp))

            Text(
                text = if (state.isPreparing) "BUILD · WORKSPACE" else "XÂY DỰNG",
                color = Color(0xFF22C55E),
                fontSize = 10.sp,
                fontWeight = FontWeight.SemiBold,
                letterSpacing = 1.6.sp
            )

            Spacer(Modifier.height(8.dp))

            Text(
                text = when {
                    state.screen != null -> "Không gian màn hình"
                    state.isAnalyzing -> "Đang phân tích ảnh"
                    state.isPreparing -> "Chuẩn bị phân tích"
                    else -> "Chọn nguồn đầu vào"
                },
                color = Color(0xFFF8FAFC),
                fontSize = 27.sp,
                fontWeight = FontWeight.Bold
            )

            Spacer(Modifier.height(8.dp))

            if (state.screen != null) {
                WorkspaceContent(
                    uri = (state.selection as? BuildSourceSelection.Image)?.uri.orEmpty(),
                    screen = state.screen,
                    selectedNodeId = state.selectedNodeId,
                    imageWorkspace = imageWorkspace,
                    onSelectNode = onSelectNode,
                    onBackToSource = onBack
                )
            } else if (state.isPreparing) {
                PreparationContent(
                    selection = state.selection,
                    isAnalyzing = state.isAnalyzing,
                    error = state.analysisError,
                    onRetry = onRetryAnalysis,
                    onBackToSource = onBack
                )
            } else {
                Text(
                    text = "Chọn một ảnh chụp màn hình hoặc một mẫu local để bắt đầu.",
                    color = Color(0xFFA1AAB8),
                    fontSize = 13.sp
                )

                Spacer(Modifier.height(16.dp))

                SourceCard(
                    title = "Ảnh chụp màn hình",
                    description = "Chọn một ảnh từ trình chọn ảnh hệ thống.",
                    actionLabel = "Chọn ảnh",
                    onClick = onChooseImage
                )

                when (val selection = state.selection) {
                    is BuildSourceSelection.Image -> {
                        Spacer(Modifier.height(8.dp))
                        imagePreview(selection.uri, selection.mimeType, onClearSelection)
                    }
                    else -> Unit
                }

                Spacer(Modifier.height(10.dp))

                SourceCard(
                    title = "Mẫu có sẵn",
                    description = "Chọn dữ liệu Template đã lưu tại thiết bị.",
                    actionLabel = "Mở kho mẫu",
                    onClick = onOpenTemplates
                )

                if (state.isValidatingImage) {
                    Spacer(Modifier.height(14.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        CircularProgressIndicator()
                        Text("Đang kiểm tra khả năng đọc ảnh…", color = Color(0xFFA1AAB8))
                    }
                }

                when (val templates = state.templateLoadState) {
                    TemplateLoadState.Idle -> Unit
                    TemplateLoadState.Loading -> {
                        Spacer(Modifier.height(12.dp))
                        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                            CircularProgressIndicator()
                            Text("Đang tải kho mẫu…", color = Color(0xFFA1AAB8))
                        }
                    }
                    TemplateLoadState.Empty -> {
                        Spacer(Modifier.height(12.dp))
                        InfoCard("Kho mẫu chưa có dữ liệu.")
                    }
                    TemplateLoadState.Unavailable -> {
                        Spacer(Modifier.height(12.dp))
                        InfoCard("Kho mẫu chưa được kết nối. Chưa có Repository local để truy xuất.")
                    }
                    is TemplateLoadState.Failed -> {
                        Spacer(Modifier.height(12.dp))
                        InfoCard("Không tải được kho mẫu: ${templates.message}")
                    }
                    is TemplateLoadState.Ready -> {
                        Spacer(Modifier.height(12.dp))
                        Text("MẪU LOCAL", color = Color(0xFF22C55E), fontSize = 10.sp, fontWeight = FontWeight.SemiBold)
                        Spacer(Modifier.height(8.dp))
                        templates.options.forEach { option ->
                            OutlinedButton(
                                onClick = { onSelectTemplate(option) },
                                modifier = Modifier.fillMaxWidth()
                            ) {
                                Text(option.displayName)
                            }
                            Spacer(Modifier.height(6.dp))
                        }
                    }
                }

                if (state.selection is BuildSourceSelection.Template) {
                    Spacer(Modifier.height(10.dp))
                    InfoCard("Đã chọn mẫu · ${state.selection.option.displayName}")
                    TextButton(onClick = onClearSelection) {
                        Text("Bỏ chọn mẫu")
                    }
                }

                state.errorMessage?.let { message ->
                    Spacer(Modifier.height(8.dp))
                    Text(message, color = MaterialTheme.colorScheme.error, fontSize = 13.sp)
                }

                Spacer(Modifier.height(12.dp))

                Button(
                    onClick = onContinue,
                    enabled = state.canContinue,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text("Tiếp tục")
                }
            }
        }
    }
}

@Composable
private fun WorkspaceContent(
    uri: String,
    screen: Screen,
    selectedNodeId: String?,
    imageWorkspace: @Composable (String, Screen, String?, (String?) -> Unit) -> Unit,
    onSelectNode: (String?) -> Unit,
    onBackToSource: () -> Unit
) {
    var showAllNodes by remember(screen.id) {
        mutableStateOf(false)
    }

    Spacer(Modifier.height(10.dp))
    Text(
        "${screen.sourceWidthPx} × ${screen.sourceHeightPx} px  ·  ${screen.nodes.size} Node",
        color = Color(0xFFA1AAB8),
        fontSize = 12.sp
    )
    Spacer(Modifier.height(12.dp))

    imageWorkspace(uri, screen, selectedNodeId) { nodeId ->
        if (nodeId != null) {
            showAllNodes = false
        }
        onSelectNode(nodeId)
    }

    Spacer(Modifier.height(14.dp))

    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(
            containerColor = Color(0xFF111720)
        )
    ) {
        Column(Modifier.padding(14.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Column {
                    Text(
                        "NODE",
                        color = Color(0xFF22C55E),
                        fontSize = 10.sp,
                        fontWeight = FontWeight.SemiBold
                    )
                    Text(
                        "${screen.nodes.size} Node",
                        color = Color(0xFFF8FAFC),
                        fontSize = 16.sp,
                        fontWeight = FontWeight.SemiBold
                    )
                }

                TextButton(
                    onClick = { showAllNodes = !showAllNodes }
                ) {
                    Text(
                        if (showAllNodes) "Thu gọn" else "Mở rộng",
                        color = Color(0xFF22D3EE)
                    )
                }
            }

            when {
                screen.nodes.isEmpty() -> {
                    Text(
                        "Không nhận diện được văn bản. Ảnh vẫn được giữ làm Screen với danh sách Node rỗng.",
                        color = Color(0xFFA1AAB8),
                        fontSize = 13.sp
                    )
                }

                showAllNodes -> {
                    screen.nodes.forEachIndexed { index, node ->
                        OutlinedButton(
                            onClick = { onSelectNode(node.id.value) },
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            Text(
                                text = buildString {
                                    append("${index + 1}. ")
                                    append(node.attributes["text"].orEmpty().take(64))
                                }
                            )
                        }

                        if (selectedNodeId == node.id.value) {
                            NodeDetails(node)
                        }

                        Spacer(Modifier.height(5.dp))
                    }
                }

                selectedNodeId != null -> {
                    screen.nodes
                        .firstOrNull { it.id.value == selectedNodeId }
                        ?.let { NodeDetails(it) }
                }

                else -> {
                    Text(
                        "Chạm một BBox trên ảnh để xem Node tương ứng.",
                        color = Color(0xFFA1AAB8),
                        fontSize = 12.sp
                    )
                }
            }
        }
    }

    Spacer(Modifier.height(12.dp))
    OutlinedButton(onClick = onBackToSource, modifier = Modifier.fillMaxWidth()) {
        Text("Quay lại nguồn")
    }
}

@Composable
private fun NodeDetails(node: Node) {
    val bounds = node.bounds
    InfoCard(
        buildString {
            append("Node ID: ${node.id.value}\n")
            append("Text: ${node.attributes["text"].orEmpty()}\n")
            append("Bounds: ${bounds.leftPx}, ${bounds.topPx}, ")
            append("${bounds.widthPx} × ${bounds.heightPx} px\n")
            append("Nguồn: ${node.provenance.joinToString { it.source.name }}\n")
            append("Provider: ${node.provenance.joinToString { it.providerId }}")
        }
    )
}

@Composable
private fun SourceCard(
    title: String,
    description: String,
    actionLabel: String,
    onClick: () -> Unit
) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(18.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFF111720))
    ) {
        Column(Modifier.padding(17.dp)) {
            Text(title, color = Color(0xFFF8FAFC), fontWeight = FontWeight.SemiBold, fontSize = 16.sp)
            Spacer(Modifier.height(5.dp))
            Text(description, color = Color(0xFFA1AAB8), fontSize = 12.sp)
            Spacer(Modifier.height(12.dp))
            OutlinedButton(onClick = onClick, modifier = Modifier.fillMaxWidth()) {
                Text(actionLabel)
            }
        }
    }
}

@Composable
private fun InfoCard(message: String) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(14.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFF111720))
    ) {
        Text(
            message,
            modifier = Modifier.padding(14.dp),
            color = Color(0xFFA1AAB8),
            fontSize = 13.sp
        )
    }
}

@Composable
private fun PreparationContent(
    selection: BuildSourceSelection?,
    isAnalyzing: Boolean,
    error: String?,
    onRetry: () -> Unit,
    onBackToSource: () -> Unit
) {
    Spacer(Modifier.height(18.dp))
    InfoCard(
        when (selection) {
            is BuildSourceSelection.Image -> "Đầu vào: ảnh ${selection.mimeType}"
            is BuildSourceSelection.Template -> "Đầu vào: mẫu ${selection.option.displayName}"
            null -> "Chưa có đầu vào hợp lệ."
        }
    )

    Spacer(Modifier.height(14.dp))
    when {
        isAnalyzing -> {
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                CircularProgressIndicator()
                Column {
                    Text("Đang chạy Vision OCR…", color = Color(0xFFF8FAFC))
                    Text("Đang đọc văn bản và bounding box trên thiết bị.", color = Color(0xFFA1AAB8), fontSize = 12.sp)
                }
            }
        }
        error != null -> {
            Text(error, color = MaterialTheme.colorScheme.error, fontSize = 13.sp)
            Spacer(Modifier.height(10.dp))
            Button(onClick = onRetry, modifier = Modifier.fillMaxWidth()) {
                Text("Thử phân tích lại")
            }
        }
        selection is BuildSourceSelection.Template -> {
            Text(
                "Template đã chọn. Luồng nạp Template vào Workspace sẽ được triển khai ở tranche Template.",
                color = Color(0xFFA1AAB8),
                fontSize = 13.sp
            )
        }
        else -> {
            Text("Đang chờ phân tích ảnh.", color = Color(0xFFA1AAB8), fontSize = 13.sp)
        }
    }

    Spacer(Modifier.height(20.dp))
    OutlinedButton(onClick = onBackToSource, modifier = Modifier.fillMaxWidth()) {
        Text("Quay lại nguồn")
    }
}
KOTLIN

mv -f "$SCREEN_TMP" "$SCREEN"
printf '[MUTATE] BuildSourceScreen.kt written\n'

# Update the current Progress next-step status without changing the spec file.
PROGRESS_TMP="$TMP_ROOT/Progress.md.new"

awk '
{
    if ($0 == "1. Kiểm thử Workspace tranche 2 trên thiết bị, kiểm tra độ khớp overlay và hiệu năng ảnh lớn.") {
        print "1. Workspace Interaction tranche: đã triển khai viewport ảnh/BBox chung, zoom/pan và panel Node đồng bộ; chờ Build/Test và kiểm thử trực quan trên thiết bị."
        next
    }
    if ($0 == "2. Triển khai Node Editor: thêm/sửa/xóa Node, chỉnh thuộc tính và Bounds theo pixel nguồn.") {
        print "2. Triển khai Node Editor: thêm/sửa/xóa Node, chỉnh thuộc tính và Bounds theo pixel nguồn."
        next
    }
    print
}
' "$PROGRESS" > "$PROGRESS_TMP"

mv -f "$PROGRESS_TMP" "$PROGRESS"
printf '[MUTATE] Progress.md updated\n'

# Build/Unit Test only through the official orchestrator.
printf '\n[TEST] Running official Build Orchestrator test mode\n'
set +e
bash "$BUILD_SCRIPT" test > "$TMP_ROOT/orchestrator-test.log" 2>&1
TEST_RC=$?
set -e

printf 'ORCHESTRATOR_TEST_EXIT=%s\n' "$TEST_RC"
tail -n 100 "$TMP_ROOT/orchestrator-test.log"

# Save the exact command as history. The script is its own source of truth.
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
cp "$0" "$TMP_ROOT/history.sh.tmp"
mv -f "$TMP_ROOT/history.sh.tmp" "$HISTORY_SH"

{
    printf '# %s\n\n' "$SESSION"
    printf '%s\n\n' "- Status: GENERATED (runtime Unit Test exit: $TEST_RC)"
    printf '%s\n\n' "- Baseline: $REPO / $BRANCH / $BASELINE"
    printf '%s\n\n' "- Scope: Workspace unified image/BBox viewport, pinch zoom/pan, selected BBox emphasis, collapsed/synchronized Node panel."
    printf '%s\n\n' "- Files: AndroidImageWorkspace.kt, BuildSourceScreen.kt, Progress.md."
    printf '%s\n\n' "- Backup: $BACKUP_ROOT"
    printf '%s\n\n' "- Temp: $TMP_ROOT"
    printf '%s\n' "## Exact command"
    printf '%s\n' '```bash'
    cat "$0"
    printf '%s\n' '```'
} > "$TMP_ROOT/history.md.tmp"
mv -f "$TMP_ROOT/history.md.tmp" "$HISTORY_MD"

# ==================== REPORT ====================
printf '\n%s\n' "========== REPORT =========="
printf 'SESSION=%s\n' "$SESSION"
printf 'LOCAL_HEAD_BEFORE=%s\n' "$LOCAL_HEAD"
printf 'TEST_EXIT=%s\n' "$TEST_RC"
printf 'BACKUP_ROOT=%s\n' "$BACKUP_ROOT"
printf 'HISTORY_SH=%s\n' "$HISTORY_SH"
printf 'HISTORY_MD=%s\n' "$HISTORY_MD"

printf '\n===== FILES TOUCHED =====\n'
printf '%s\n' \
    "ctrlui/platform/android/src/main/java/dev/bosz/ctrlui/platform/android/media/AndroidImageWorkspace.kt" \
    "ctrlui/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt" \
    "ctrlui/Progress.md" \
    "ctrlui/artifacts/command-history/$SESSION.sh" \
    "ctrlui/artifacts/command-history/$SESSION.md"

printf '\n===== BACKUPS =====\n'
find "$BACKUP_ROOT" -maxdepth 1 -type f -print

printf '\n===== HASHES =====\n'
sha256sum \
    "$WORKSPACE" \
    "$SCREEN" \
    "$PROGRESS" \
    "$HISTORY_SH" \
    "$HISTORY_MD" \
    "$BACKUP_ROOT/AndroidImageWorkspace.kt.before" \
    "$BACKUP_ROOT/BuildSourceScreen.kt.before" \
    "$BACKUP_ROOT/Progress.md.before"

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s

printf '\n===== GIT DIFF HEAD STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\n===== RESULT =====\n'
if [[ "$TEST_RC" -eq 0 ]]; then
    printf 'SOURCE_MUTATION=COMPLETED\n'
    printf 'UNIT_TEST=PASS\n'
    printf 'DEVICE_VISUAL=MANUAL_PENDING\n'
else
    printf 'SOURCE_MUTATION=COMPLETED\n'
    printf 'UNIT_TEST=FAIL\n'
    printf 'DEVICE_VISUAL=BLOCKED_PENDING_REPAIR\n'
fi

printf 'CLOUD_PUSH=NOT_PERFORMED\n'
printf 'APK_INSTALL=NOT_PERFORMED\n'
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"
```
