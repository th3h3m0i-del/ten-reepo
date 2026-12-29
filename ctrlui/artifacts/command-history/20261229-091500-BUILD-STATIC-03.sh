#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
SESSION_ID="20261229-091500-BUILD-STATIC-03"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION_ID"
BACKUP_ROOT="$HOME/None/backup/ctrlui/$SESSION_ID"
HISTORY_ROOT="$SOURCE_ROOT/artifacts/command-history"
REPORT_PATH="$TMP_ROOT/$SESSION_ID.report.md"
BASELINE="bd63fb75ada18e83520e20eef9c8b6ce209a79b0"

mkdir -p "$TMP_ROOT" "$BACKUP_ROOT" "$HISTORY_ROOT"

# ============================================================
# SETUP
# ============================================================
printf 'SESSION=%s\n' "$SESSION_ID"
printf 'GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'BASELINE=%s\n' "$BASELINE"

backup_if_modified() {
    local relative="$1"
    local source="$GIT_ROOT/$relative"
    local destination="$BACKUP_ROOT/$relative"

    if [ -e "$source" ] && ! git -C "$GIT_ROOT" diff --quiet HEAD -- "$relative"; then
        mkdir -p "$(dirname "$destination")"
        cp -p "$source" "$destination"
        printf '[BACKUP] %s\n' "$relative"
    fi
}

atomic_write() {
    local target="$1"
    local directory temporary
    directory="$(dirname "$target")"
    mkdir -p "$directory"
    temporary="$(mktemp "$directory/.ctrlui-write.XXXXXX")"
    cat > "$temporary"
    if [ -f "$target" ]; then
        chmod --reference="$target" "$temporary" 2>/dev/null || chmod 0644 "$temporary"
    else
        chmod 0644 "$temporary"
    fi
    mv -f "$temporary" "$target"
}

# Preserve modified tracked files before replacement.
for relative in \
    ctrlui/Progress.md \
    ctrlui/app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationHost.kt \
    ctrlui/features/build/build.gradle.kts \
    ctrlui/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt \
    ctrlui/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceState.kt \
    ctrlui/features/build/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt \
    ctrlui/platform/android/build.gradle.kts
do
    backup_if_modified "$relative"
done

# ============================================================
# MUTATE
# ============================================================

# 1. State model: analysis lifecycle, canonical Screen and Node selection.
atomic_write "$SOURCE_ROOT/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceState.kt" <<'KOTLIN_STATE'
package dev.bosz.ctrlui.features.build

import dev.bosz.ctrlui.core.model.Screen

data class TemplateOption(
    val id: String,
    val displayName: String
)

sealed interface BuildSourceSelection {
    data class Image(
        val uri: String,
        val mimeType: String
    ) : BuildSourceSelection

    data class Template(
        val option: TemplateOption
    ) : BuildSourceSelection
}

sealed interface TemplateLoadState {
    data object Idle : TemplateLoadState
    data object Loading : TemplateLoadState
    data object Empty : TemplateLoadState
    data class Ready(val options: List<TemplateOption>) : TemplateLoadState
    data object Unavailable : TemplateLoadState
    data class Failed(val message: String) : TemplateLoadState
}

data class BuildSourceUiState(
    val selection: BuildSourceSelection? = null,
    val isImagePickerOpen: Boolean = false,
    val isValidatingImage: Boolean = false,
    val activeImageValidationId: String? = null,
    val templateLoadState: TemplateLoadState = TemplateLoadState.Idle,
    val errorMessage: String? = null,
    val isPreparing: Boolean = false,
    val isAnalyzing: Boolean = false,
    val activeAnalysisId: String? = null,
    val analysisError: String? = null,
    val screen: Screen? = null,
    val selectedNodeId: String? = null
) {
    val canContinue: Boolean
        get() = selection != null &&
            !isImagePickerOpen &&
            !isValidatingImage &&
            !isPreparing
}

sealed interface BuildSourceEvent {
    data object ImagePickerOpened : BuildSourceEvent
    data object ImagePickerCancelled : BuildSourceEvent
    data class ImagePicked(val requestId: String, val uri: String) : BuildSourceEvent
    data class ImageValidated(val requestId: String, val uri: String, val mimeType: String) : BuildSourceEvent
    data class ImageRejected(val requestId: String, val message: String) : BuildSourceEvent

    data object TemplatesRequested : BuildSourceEvent
    data class TemplatesLoaded(val options: List<TemplateOption>) : BuildSourceEvent
    data object TemplatesUnavailable : BuildSourceEvent
    data class TemplatesFailed(val message: String) : BuildSourceEvent
    data class TemplateSelected(val option: TemplateOption) : BuildSourceEvent

    data object SelectionCleared : BuildSourceEvent
    data object ContinueToPreparation : BuildSourceEvent
    data class AnalysisStarted(val requestId: String) : BuildSourceEvent
    data class AnalysisSucceeded(val requestId: String, val screen: Screen) : BuildSourceEvent
    data class AnalysisFailed(val requestId: String, val message: String) : BuildSourceEvent
    data class NodeSelected(val nodeId: String?) : BuildSourceEvent
    data object BackToSource : BuildSourceEvent
}

fun reduceBuildSourceState(
    state: BuildSourceUiState,
    event: BuildSourceEvent
): BuildSourceUiState = when (event) {
    BuildSourceEvent.ImagePickerOpened -> state.copy(
        isImagePickerOpen = true,
        isPreparing = false,
        isAnalyzing = false,
        activeAnalysisId = null,
        screen = null,
        selectedNodeId = null,
        analysisError = null,
        errorMessage = null
    )

    BuildSourceEvent.ImagePickerCancelled -> state.copy(
        isImagePickerOpen = false
    )

    is BuildSourceEvent.ImagePicked -> state.copy(
        isImagePickerOpen = false,
        isValidatingImage = true,
        activeImageValidationId = event.requestId,
        isPreparing = false,
        isAnalyzing = false,
        activeAnalysisId = null,
        screen = null,
        selectedNodeId = null,
        analysisError = null,
        errorMessage = null
    )

    is BuildSourceEvent.ImageValidated ->
        if (state.activeImageValidationId != event.requestId) state
        else state.copy(
            selection = BuildSourceSelection.Image(event.uri, event.mimeType),
            isImagePickerOpen = false,
            isValidatingImage = false,
            activeImageValidationId = null,
            templateLoadState = TemplateLoadState.Idle,
            errorMessage = null,
            isPreparing = false,
            isAnalyzing = false,
            activeAnalysisId = null,
            screen = null,
            selectedNodeId = null,
            analysisError = null
        )

    is BuildSourceEvent.ImageRejected ->
        if (state.activeImageValidationId != event.requestId) state
        else state.copy(
            isImagePickerOpen = false,
            isValidatingImage = false,
            activeImageValidationId = null,
            errorMessage = event.message
        )

    BuildSourceEvent.TemplatesRequested -> state.copy(
        templateLoadState = TemplateLoadState.Loading,
        errorMessage = null,
        isPreparing = false
    )

    is BuildSourceEvent.TemplatesLoaded -> state.copy(
        templateLoadState = if (event.options.isEmpty()) {
            TemplateLoadState.Empty
        } else {
            TemplateLoadState.Ready(event.options)
        },
        errorMessage = null
    )

    BuildSourceEvent.TemplatesUnavailable -> state.copy(
        templateLoadState = TemplateLoadState.Unavailable
    )

    is BuildSourceEvent.TemplatesFailed -> state.copy(
        templateLoadState = TemplateLoadState.Failed(event.message)
    )

    is BuildSourceEvent.TemplateSelected -> state.copy(
        selection = BuildSourceSelection.Template(event.option),
        isValidatingImage = false,
        activeImageValidationId = null,
        isImagePickerOpen = false,
        errorMessage = null,
        isPreparing = false,
        isAnalyzing = false,
        activeAnalysisId = null,
        screen = null,
        selectedNodeId = null,
        analysisError = null
    )

    BuildSourceEvent.SelectionCleared -> state.copy(
        selection = null,
        isValidatingImage = false,
        activeImageValidationId = null,
        errorMessage = null,
        isPreparing = false,
        isAnalyzing = false,
        activeAnalysisId = null,
        screen = null,
        selectedNodeId = null,
        analysisError = null
    )

    BuildSourceEvent.ContinueToPreparation ->
        if (state.canContinue) state.copy(
            isPreparing = true,
            analysisError = null,
            isAnalyzing = false,
            activeAnalysisId = null,
            screen = null,
            selectedNodeId = null
        ) else state

    is BuildSourceEvent.AnalysisStarted ->
        if (!state.isPreparing) state
        else state.copy(
            isAnalyzing = true,
            activeAnalysisId = event.requestId,
            analysisError = null,
            screen = null,
            selectedNodeId = null
        )

    is BuildSourceEvent.AnalysisSucceeded ->
        if (state.activeAnalysisId != event.requestId) state
        else state.copy(
            isAnalyzing = false,
            activeAnalysisId = null,
            screen = event.screen,
            selectedNodeId = null,
            analysisError = null
        )

    is BuildSourceEvent.AnalysisFailed ->
        if (state.activeAnalysisId != event.requestId) state
        else state.copy(
            isAnalyzing = false,
            activeAnalysisId = null,
            analysisError = event.message
        )

    is BuildSourceEvent.NodeSelected ->
        if (state.screen?.nodes?.any { it.id.value == event.nodeId } == true ||
            event.nodeId == null
        ) state.copy(selectedNodeId = event.nodeId) else state

    BuildSourceEvent.BackToSource -> state.copy(
        isPreparing = false,
        isAnalyzing = false,
        activeAnalysisId = null,
        screen = null,
        selectedNodeId = null,
        analysisError = null
    )
}
KOTLIN_STATE

# 2. Feature Build UI: connect Vision use case and display Workspace.
atomic_write "$SOURCE_ROOT/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt" <<'KOTLIN_SCREEN'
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
    Spacer(Modifier.height(10.dp))
    Text(
        "${screen.sourceWidthPx} × ${screen.sourceHeightPx} px  ·  ${screen.nodes.size} Node",
        color = Color(0xFFA1AAB8),
        fontSize = 12.sp
    )
    Spacer(Modifier.height(12.dp))

    imageWorkspace(uri, screen, selectedNodeId, onSelectNode)

    Spacer(Modifier.height(16.dp))
    Text(
        "NODE ĐƯỢC NHẬN DIỆN",
        color = Color(0xFF22C55E),
        fontSize = 10.sp,
        fontWeight = FontWeight.SemiBold
    )
    Spacer(Modifier.height(8.dp))

    if (screen.nodes.isEmpty()) {
        InfoCard("Không nhận diện được văn bản. Ảnh vẫn được giữ làm Screen với danh sách Node rỗng.")
    } else {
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
            Spacer(Modifier.height(6.dp))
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
KOTLIN_SCREEN

# 3. Android Workspace renderer: image + source-pixel Bounds overlay + hit testing.
atomic_write "$SOURCE_ROOT/platform/android/src/main/java/dev/bosz/ctrlui/platform/android/media/AndroidImageWorkspace.kt" <<'KOTLIN_WORKSPACE'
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
KOTLIN_WORKSPACE

# 4. Wire use case and renderer through the Composition Root.
python3 - "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationHost.kt" <<'PY'
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
text = path.read_text()

text = text.replace(
    "import dev.bosz.ctrlui.platform.android.media.AndroidSelectedImagePreview\n",
    "import dev.bosz.ctrlui.platform.android.media.AndroidSelectedImagePreview\n"
    "import dev.bosz.ctrlui.platform.android.media.AndroidImageWorkspace\n"
)

anchor = "                validateImageInput = graph.validateImageInput,\n"
if anchor not in text:
    raise SystemExit("NavigationHost: validateImageInput argument anchor missing.")
text = text.replace(
    anchor,
    anchor + "                analyzeStaticImage = graph.analyzeStaticImage,\n",
    1
)

anchor = """                imagePreview = { uri, mimeType, onClear ->
                    AndroidSelectedImagePreview(
                        uri = uri,
                        mimeType = mimeType,
                        onClearSelection = onClear
                    )
                },
"""
if anchor not in text:
    raise SystemExit("NavigationHost: imagePreview lambda anchor missing.")
text = text.replace(
    anchor,
    anchor + """                imageWorkspace = { uri, screen, selectedNodeId, onSelectNode ->
                    AndroidImageWorkspace(
                        uri = uri,
                        screen = screen,
                        selectedNodeId = selectedNodeId,
                        onSelectNode = onSelectNode
                    )
                },
""",
    1
)

temporary = path.with_name(path.name + ".tmp")
temporary.write_text(text)
temporary.replace(path)
PY

# 5. Declare direct model dependencies at both consumers.
python3 - "$SOURCE_ROOT/features/build/build.gradle.kts" "$SOURCE_ROOT/platform/android/build.gradle.kts" <<'PY'
import pathlib
import sys

for argument in sys.argv[1:]:
    path = pathlib.Path(argument)
    text = path.read_text()
    dependency = '    implementation(project(":core:model"))'
    if dependency not in text:
        anchor = 'dependencies {\n'
        if anchor not in text:
            raise SystemExit(f"Dependencies block missing: {path}")
        text = text.replace(anchor, anchor + dependency + '\n', 1)
    temporary = path.with_name(path.name + ".tmp")
    temporary.write_text(text)
    temporary.replace(path)
PY

# 6. Reducer regression tests for analysis lifecycle and stale results.
atomic_write "$SOURCE_ROOT/features/build/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceAnalysisReducerTest.kt" <<'KOTLIN_TEST'
package dev.bosz.ctrlui.features.build

import dev.bosz.ctrlui.core.model.Screen
import dev.bosz.ctrlui.core.model.ScreenId
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class BuildSourceAnalysisReducerTest {

    private fun readyState() = BuildSourceUiState(
        selection = BuildSourceSelection.Image(
            uri = "content://images/source",
            mimeType = "image/png"
        )
    )

    private fun screen() = Screen(
        id = ScreenId("screen-test"),
        sourceWidthPx = 1080,
        sourceHeightPx = 1920
    )

    @Test
    fun continueOpensPreparationBeforeAnalysisStarts() {
        val state = reduceBuildSourceState(
            readyState(),
            BuildSourceEvent.ContinueToPreparation
        )
        assertTrue(state.isPreparing)
        assertFalse(state.isAnalyzing)
    }

    @Test
    fun analysisSuccessPublishesCanonicalScreen() {
        val started = reduceBuildSourceState(
            reduceBuildSourceState(
                readyState(),
                BuildSourceEvent.ContinueToPreparation
            ),
            BuildSourceEvent.AnalysisStarted("request-1")
        )
        val completed = reduceBuildSourceState(
            started,
            BuildSourceEvent.AnalysisSucceeded("request-1", screen())
        )

        assertFalse(completed.isAnalyzing)
        assertEquals(screen(), completed.screen)
        assertNull(completed.analysisError)
    }

    @Test
    fun staleAnalysisResultCannotReplaceCurrentRequest() {
        val first = reduceBuildSourceState(
            reduceBuildSourceState(
                readyState(),
                BuildSourceEvent.ContinueToPreparation
            ),
            BuildSourceEvent.AnalysisStarted("request-1")
        )
        val second = reduceBuildSourceState(
            first,
            BuildSourceEvent.AnalysisStarted("request-2")
        )
        val stale = reduceBuildSourceState(
            second,
            BuildSourceEvent.AnalysisSucceeded("request-1", screen())
        )

        assertTrue(stale.isAnalyzing)
        assertEquals("request-2", stale.activeAnalysisId)
        assertNull(stale.screen)
    }

    @Test
    fun analysisFailureCanBeRetriedWithoutLeavingPreparation() {
        val started = reduceBuildSourceState(
            reduceBuildSourceState(
                readyState(),
                BuildSourceEvent.ContinueToPreparation
            ),
            BuildSourceEvent.AnalysisStarted("request-1")
        )
        val failed = reduceBuildSourceState(
            started,
            BuildSourceEvent.AnalysisFailed("request-1", "OCR failed")
        )

        assertFalse(failed.isAnalyzing)
        assertEquals("OCR failed", failed.analysisError)
        assertTrue(failed.isPreparing)
    }

    @Test
    fun backToSourceClearsTransientAnalysisAndWorkspaceState() {
        val started = reduceBuildSourceState(
            reduceBuildSourceState(
                readyState(),
                BuildSourceEvent.ContinueToPreparation
            ),
            BuildSourceEvent.AnalysisStarted("request-1")
        )
        val returned = reduceBuildSourceState(
            started,
            BuildSourceEvent.BackToSource
        )

        assertFalse(returned.isPreparing)
        assertFalse(returned.isAnalyzing)
        assertNull(returned.activeAnalysisId)
        assertNull(returned.screen)
        assertNull(returned.analysisError)
    }

    @Test
    fun emptyScreenIsStillAValidWorkspaceResult() {
        val started = reduceBuildSourceState(
            reduceBuildSourceState(
                readyState(),
                BuildSourceEvent.ContinueToPreparation
            ),
            BuildSourceEvent.AnalysisStarted("request-1")
        )
        val completed = reduceBuildSourceState(
            started,
            BuildSourceEvent.AnalysisSucceeded("request-1", screen())
        )

        assertTrue(completed.isPreparing)
        assertTrue(completed.screen!!.nodes.isEmpty())
    }
}
KOTLIN_TEST

# 7. Progress: record tranche boundary and next work accurately.
python3 - "$SOURCE_ROOT/Progress.md" "$SESSION_ID" <<'PY'
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
session = sys.argv[2]
text = path.read_text()

old = """    - Vision foundation tranche 1 đang triển khai: VisionAnalyzer contract, Application mapping sang canonical Screen/Node/Bounds/Provenance, Android ML Kit bundled adapter và AppGraph wiring.
    - OCR hiện tại nhận diện văn bản Latin và bounding box; chưa đại diện cho mọi loại UI component hoặc pixel segmentation.
    - Workspace hiển thị ảnh, Node và Bounds."""
new = """    - Vision foundation tranche 1: VisionAnalyzer contract, Application mapping sang canonical Screen/Node/Bounds/Provenance, Android ML Kit bundled adapter và AppGraph wiring.
    - OCR hiện tại nhận diện văn bản Latin và bounding box; chưa đại diện cho mọi loại UI component hoặc pixel segmentation.
    - Workspace tranche 2: nối Vision vào Build Source, hiển thị ảnh nguồn và overlay Bounds, danh sách/chọn Node, loading/error/retry.
    - Node Editor thêm/sửa/xóa, chỉnh thuộc tính/Bounds và xuất JSON/PNG/Metadata vẫn chưa triển khai."""
if old not in text:
    raise SystemExit("Progress: expected Vision foundation block missing.")
text = text.replace(old, new, 1)

old_next = """1. Khảo sát và thiết kế đầy đủ các page/subpage của Build ảnh tĩnh dựa trên source và Sổ neo.
2. Triển khai Build ảnh tĩnh: Vision, Workspace, Node Editor và dữ liệu Screen/Node thực tế."""
new_next = """1. Kiểm thử Workspace tranche 2 trên thiết bị, kiểm tra độ khớp overlay và hiệu năng ảnh lớn.
2. Triển khai Node Editor: thêm/sửa/xóa Node, chỉnh thuộc tính và Bounds theo pixel nguồn.
3. Hoàn thiện dữ liệu đầu ra Screen/Node, provenance, confidence, JSON, PNG Full/Crop và Metadata."""
if old_next not in text:
    raise SystemExit("Progress: expected next-step anchor missing.")
text = text.replace(old_next, new_next, 1)

entry = f"- Build static Workspace implementation: `{session}`.\n"
anchor = "## Hồ sơ liên quan\n\n"
if anchor not in text:
    raise SystemExit("Progress: history section missing.")
if entry not in text:
    text = text.replace(anchor, anchor + entry + "\n", 1)

temporary = path.with_name(path.name + ".tmp")
temporary.write_text(text)
temporary.replace(path)
PY

# Save exact executable payload in command history.
cp "$0" "$HISTORY_ROOT/$SESSION_ID.sh"
chmod 0644 "$HISTORY_ROOT/$SESSION_ID.sh"
cat > "$HISTORY_ROOT/$SESSION_ID.md.tmp" <<EOF
# $SESSION_ID

- Status: GENERATED
- Scope: Build static image — Vision to Workspace tranche 2.
- Cloud baseline: $BASELINE
- Changes: Feature state/reducer, Vision invocation, Workspace UI, Android image/Bounds renderer, Navigation wiring, direct model dependencies, reducer tests and Progress.
- Backup: $BACKUP_ROOT
- Runtime: pending Unit Test and Debug Build.
EOF
mv -f "$HISTORY_ROOT/$SESSION_ID.md.tmp" "$HISTORY_ROOT/$SESSION_ID.md"

printf '[OK] MUTATE=COMPLETE\n'

# ============================================================
# REPORT
# ============================================================
set +e
cd "$SOURCE_ROOT"
./ctrlui-build.sh test
TEST_EXIT=$?

DEBUG_EXIT=SKIPPED
if [ "$TEST_EXIT" -eq 0 ]; then
    ./ctrlui-build.sh debug
    DEBUG_EXIT=$?
fi
set -e

{
    printf '# %s\n\n' "$SESSION_ID"
    printf 'BASELINE=%s\n' "$BASELINE"
    printf 'UNIT_TEST_EXIT=%s\n' "$TEST_EXIT"
    printf 'DEBUG_BUILD_EXIT=%s\n' "$DEBUG_EXIT"
    printf 'BACKUP_ROOT=%s\n' "$BACKUP_ROOT"
} > "$REPORT_PATH"

printf '\n===== FILE HASHES =====\n'
for relative in \
    ctrlui/Progress.md \
    ctrlui/app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationHost.kt \
    ctrlui/features/build/build.gradle.kts \
    ctrlui/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt \
    ctrlui/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceState.kt \
    ctrlui/features/build/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceAnalysisReducerTest.kt \
    ctrlui/platform/android/build.gradle.kts \
    ctrlui/platform/android/src/main/java/dev/bosz/ctrlui/platform/android/media/AndroidImageWorkspace.kt \
    "ctrlui/artifacts/command-history/$SESSION_ID.sh" \
    "ctrlui/artifacts/command-history/$SESSION_ID.md"
do
    if [ -f "$GIT_ROOT/$relative" ]; then
        sha256sum "$GIT_ROOT/$relative"
    fi
done

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s

printf '\n===== DIFF STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\n===== RESULT =====\n'
if [ "$TEST_EXIT" -eq 0 ] && [ "$DEBUG_EXIT" -eq 0 ]; then
    printf 'BUILD_STATIC_WORKSPACE=BUILD_PASS\n'
else
    printf 'BUILD_STATIC_WORKSPACE=FAIL\n'
fi
printf 'UNIT_TEST_EXIT=%s\nDEBUG_BUILD_EXIT=%s\n' "$TEST_EXIT" "$DEBUG_EXIT"

exit 0
