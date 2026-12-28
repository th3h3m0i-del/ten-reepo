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
umask 077

# ==================== SETUP ====================
SESSION="$(date -u +%Y%m%d-%H%M%S)-BUILD-SOURCE-IMPL-01"
CLOUD_BASELINE="main@246e2d1720cf58163e9d670b141c4aaa0e09bdf4"

for tool in realpath git python3 sha256sum cp mv mkdir mktemp; do
    command -v "$tool" >/dev/null
done

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
SCRIPT_SOURCE="${BASH_SOURCE[0]:-$0}"
LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"

mkdir -p "$RUN_DIR" "$BACKUP_DIR" "$HISTORY_DIR"
chmod 700 "$RUN_DIR" "$BACKUP_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | PROGRESS=%s\n' "$PROGRESS"
printf 'SETUP | SCRIPT_SOURCE=%s\n' "$SCRIPT_SOURCE"

# ==================== MUTATE ====================
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.${SESSION}.sh.XXXXXX")"
cp -p "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

python3 - "$SOURCE_ROOT" "$PROGRESS" "$BACKUP_DIR" "$RUN_DIR" "$SESSION" "$LOCAL_HEAD" "$CLOUD_BASELINE" "$HISTORY_MD" "$HISTORY_SH" <<'PY'
from pathlib import Path
import os
import shutil
import sys
import tempfile

(
    source_root_arg,
    progress_arg,
    backup_arg,
    run_arg,
    session,
    local_head,
    cloud_baseline,
    history_md_arg,
    history_sh_arg,
) = sys.argv[1:]

source_root = Path(source_root_arg)
progress_path = Path(progress_arg)
backup_root = Path(backup_arg)
run_root = Path(run_arg)
history_md = Path(history_md_arg)
history_sh = Path(history_sh_arg)

def atomic_write(path: Path, content: str):
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, candidate = tempfile.mkstemp(
        prefix="." + path.name + "." + session + ".",
        dir=str(path.parent),
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(content)
        os.chmod(candidate, 0o600 if path.name.endswith((".md", ".sh")) else 0o644)
        os.replace(candidate, path)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise

files = {
"app/src/main/java/dev/bosz/ctrlui/core/application/build/TemplateCatalog.kt": r'''package dev.bosz.ctrlui.core.application.build

/**
 * UI-facing projection only. This is not the canonical persisted Template model.
 * A future repository adapter maps canonical Template records to these options.
 */
data class TemplateOption(
    val id: String,
    val displayName: String
)

sealed interface TemplateCatalogResult {
    data class Available(val templates: List<TemplateOption>) : TemplateCatalogResult
    data object NotConfigured : TemplateCatalogResult
    data class Failed(val reason: String) : TemplateCatalogResult
}

fun interface TemplateCatalog {
    suspend fun loadAvailable(): TemplateCatalogResult
}

/**
 * Honest composition-root default until a real local Template repository exists.
 * It must not masquerade as an empty repository.
 */
object UnconfiguredTemplateCatalog : TemplateCatalog {
    override suspend fun loadAvailable(): TemplateCatalogResult =
        TemplateCatalogResult.NotConfigured
}
''',

"app/src/main/java/dev/bosz/ctrlui/core/application/build/ImageInputValidator.kt": r'''package dev.bosz.ctrlui.core.application.build

sealed interface ImageInputValidationResult {
    data class Valid(val mimeType: String) : ImageInputValidationResult
    data class Invalid(val reason: String) : ImageInputValidationResult
}

/**
 * The application contract uses a URI string so Core does not depend on Android Uri.
 */
fun interface ImageInputValidator {
    suspend fun validate(uri: String): ImageInputValidationResult
}
''',

"app/src/main/java/dev/bosz/ctrlui/platform/android/media/AndroidImageInputAdapter.kt": r'''package dev.bosz.ctrlui.platform.android.media

import android.content.ContentResolver
import android.net.Uri
import dev.bosz.ctrlui.core.application.build.ImageInputValidationResult
import dev.bosz.ctrlui.core.application.build.ImageInputValidator
import java.io.IOException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

class AndroidImageInputAdapter(
    private val contentResolver: ContentResolver
) : ImageInputValidator {

    override suspend fun validate(uri: String): ImageInputValidationResult =
        withContext(Dispatchers.IO) {
            try {
                val parsedUri = Uri.parse(uri)
                val mimeType = contentResolver.getType(parsedUri)

                if (mimeType == null || !mimeType.startsWith("image/", ignoreCase = true)) {
                    return@withContext ImageInputValidationResult.Invalid(
                        "Tệp được chọn không được nhận diện là ảnh."
                    )
                }

                val stream = contentResolver.openInputStream(parsedUri)
                    ?: return@withContext ImageInputValidationResult.Invalid(
                        "Không mở được nội dung ảnh từ nguồn đã chọn."
                    )

                stream.use { input ->
                    if (input.read() < 0) {
                        ImageInputValidationResult.Invalid("Tệp ảnh không có dữ liệu.")
                    } else {
                        ImageInputValidationResult.Valid(mimeType)
                    }
                }
            } catch (_: SecurityException) {
                ImageInputValidationResult.Invalid(
                    "CtrlUi không còn quyền đọc ảnh này. Hãy chọn lại ảnh."
                )
            } catch (_: IOException) {
                ImageInputValidationResult.Invalid(
                    "Không đọc được nội dung ảnh. Hãy chọn lại tệp khác."
                )
            } catch (_: IllegalArgumentException) {
                ImageInputValidationResult.Invalid("Địa chỉ ảnh không hợp lệ.")
            }
        }
}
''',

"app/src/main/java/dev/bosz/ctrlui/platform/android/media/SystemImagePicker.kt": r'''package dev.bosz.ctrlui.platform.android.media

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.Composable

/**
 * Android Photo Picker boundary. The feature receives only the selected URI string.
 */
@Composable
fun SystemImagePicker(
    onImagePicked: (String?) -> Unit,
    content: @Composable (launchPicker: () -> Unit) -> Unit
) {
    val launcher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.PickVisualMedia(),
        onResult = { uri -> onImagePicked(uri?.toString()) }
    )

    content {
        launcher.launch(
            PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)
        )
    }
}
''',

"app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceState.kt": r'''package dev.bosz.ctrlui.features.build

import dev.bosz.ctrlui.core.application.build.TemplateOption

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
    val templateLoadState: TemplateLoadState = TemplateLoadState.Idle,
    val errorMessage: String? = null,
    val isPreparing: Boolean = false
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
    data class ImagePicked(val uri: String) : BuildSourceEvent
    data class ImageValidated(val uri: String, val mimeType: String) : BuildSourceEvent
    data class ImageRejected(val message: String) : BuildSourceEvent

    data object TemplatesRequested : BuildSourceEvent
    data class TemplatesLoaded(val options: List<TemplateOption>) : BuildSourceEvent
    data object TemplatesUnavailable : BuildSourceEvent
    data class TemplatesFailed(val message: String) : BuildSourceEvent
    data class TemplateSelected(val option: TemplateOption) : BuildSourceEvent

    data object SelectionCleared : BuildSourceEvent
    data object ContinueToPreparation : BuildSourceEvent
    data object BackToSource : BuildSourceEvent
}

fun reduceBuildSourceState(
    state: BuildSourceUiState,
    event: BuildSourceEvent
): BuildSourceUiState = when (event) {
    BuildSourceEvent.ImagePickerOpened -> state.copy(
        isImagePickerOpen = true,
        isPreparing = false,
        errorMessage = null
    )

    BuildSourceEvent.ImagePickerCancelled -> state.copy(
        isImagePickerOpen = false
    )

    is BuildSourceEvent.ImagePicked -> state.copy(
        isImagePickerOpen = false,
        isValidatingImage = true,
        errorMessage = null,
        isPreparing = false
    )

    is BuildSourceEvent.ImageValidated -> state.copy(
        selection = BuildSourceSelection.Image(event.uri, event.mimeType),
        isImagePickerOpen = false,
        isValidatingImage = false,
        templateLoadState = TemplateLoadState.Idle,
        errorMessage = null,
        isPreparing = false
    )

    is BuildSourceEvent.ImageRejected -> state.copy(
        isImagePickerOpen = false,
        isValidatingImage = false,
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
        isImagePickerOpen = false,
        errorMessage = null,
        isPreparing = false
    )

    BuildSourceEvent.SelectionCleared -> state.copy(
        selection = null,
        errorMessage = null,
        isPreparing = false
    )

    BuildSourceEvent.ContinueToPreparation ->
        if (state.canContinue) state.copy(isPreparing = true) else state

    BuildSourceEvent.BackToSource -> state.copy(isPreparing = false)
}
''',

"app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceSessionStore.kt": r'''package dev.bosz.ctrlui.features.build

/**
 * In-memory feature-instance state. It survives navigation while the app process
 * remains alive; it is intentionally not persistent storage.
 */
class BuildSourceSessionStore {
    private val sessions = mutableMapOf<String, BuildSourceUiState>()

    @Synchronized
    fun get(sessionId: String): BuildSourceUiState =
        sessions[sessionId] ?: BuildSourceUiState()

    @Synchronized
    fun save(sessionId: String, state: BuildSourceUiState) {
        sessions[sessionId] = state
    }
}
''',

"app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt": r'''package dev.bosz.ctrlui.features.build

import androidx.activity.compose.BackHandler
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
import dev.bosz.ctrlui.core.application.build.ImageInputValidationResult
import dev.bosz.ctrlui.core.application.build.ImageInputValidator
import dev.bosz.ctrlui.core.application.build.TemplateCatalog
import dev.bosz.ctrlui.core.application.build.TemplateCatalogResult
import dev.bosz.ctrlui.core.application.build.TemplateOption
import dev.bosz.ctrlui.platform.android.media.SystemImagePicker
import kotlinx.coroutines.launch

@Composable
fun BuildSourceScreen(
    sessionId: String,
    templateCatalog: TemplateCatalog,
    imageInputValidator: ImageInputValidator,
    sessionStore: BuildSourceSessionStore,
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

    BackHandler(enabled = state.isPreparing) {
        dispatch(BuildSourceEvent.BackToSource)
    }

    SystemImagePicker(
        onImagePicked = { uri ->
            if (uri == null) {
                dispatch(BuildSourceEvent.ImagePickerCancelled)
            } else {
                dispatch(BuildSourceEvent.ImagePicked(uri))
                scope.launch {
                    when (val result = imageInputValidator.validate(uri)) {
                        is ImageInputValidationResult.Valid ->
                            dispatch(BuildSourceEvent.ImageValidated(uri, result.mimeType))
                        is ImageInputValidationResult.Invalid ->
                            dispatch(BuildSourceEvent.ImageRejected(result.reason))
                    }
                }
            }
        }
    ) { launchPicker ->
        BuildSourceContent(
            state = state,
            onBack = {
                if (state.isPreparing) {
                    dispatch(BuildSourceEvent.BackToSource)
                } else {
                    onBack()
                }
            },
            onChooseImage = {
                dispatch(BuildSourceEvent.ImagePickerOpened)
                launchPicker()
            },
            onOpenTemplates = {
                dispatch(BuildSourceEvent.TemplatesRequested)
                scope.launch {
                    when (val result = templateCatalog.loadAvailable()) {
                        is TemplateCatalogResult.Available ->
                            dispatch(BuildSourceEvent.TemplatesLoaded(result.templates))
                        TemplateCatalogResult.NotConfigured ->
                            dispatch(BuildSourceEvent.TemplatesUnavailable)
                        is TemplateCatalogResult.Failed ->
                            dispatch(BuildSourceEvent.TemplatesFailed(result.reason))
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
                dispatch(BuildSourceEvent.ContinueToPreparation)
            }
        )
    }
}

@Composable
private fun BuildSourceContent(
    state: BuildSourceUiState,
    onBack: () -> Unit,
    onChooseImage: () -> Unit,
    onOpenTemplates: () -> Unit,
    onSelectTemplate: (TemplateOption) -> Unit,
    onClearSelection: () -> Unit,
    onContinue: () -> Unit
) {
    Scaffold(
        containerColor = Color(0xFF050608)
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .padding(horizontal = 20.dp, vertical = 18.dp),
            verticalArrangement = Arrangement.Top
        ) {
            TextButton(onClick = onBack) {
                Text("← Quay lại", color = Color(0xFFA1AAB8))
            }

            Spacer(Modifier.height(18.dp))

            Text(
                text = if (state.isPreparing) "BƯỚC TIẾP THEO" else "XÂY DỰNG",
                color = Color(0xFF22C55E),
                fontSize = 10.sp,
                fontWeight = FontWeight.SemiBold,
                letterSpacing = 1.6.sp
            )

            Spacer(Modifier.height(8.dp))

            Text(
                text = if (state.isPreparing) "Chuẩn bị phân tích" else "Chọn nguồn đầu vào",
                color = Color(0xFFF8FAFC),
                fontSize = 27.sp,
                fontWeight = FontWeight.Bold
            )

            Spacer(Modifier.height(8.dp))

            if (state.isPreparing) {
                PreparationContent(
                    selection = state.selection,
                    onBackToSource = onBack
                )
            } else {
                Text(
                    text = "Chọn một ảnh chụp màn hình hoặc một mẫu local để bắt đầu.",
                    color = Color(0xFFA1AAB8),
                    fontSize = 13.sp
                )

                Spacer(Modifier.height(22.dp))

                SourceCard(
                    title = "Ảnh chụp màn hình",
                    description = "Chọn một ảnh từ trình chọn ảnh hệ thống.",
                    actionLabel = "Chọn ảnh",
                    onClick = onChooseImage
                )

                Spacer(Modifier.height(12.dp))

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
                        Text(
                            "Đang kiểm tra khả năng đọc ảnh…",
                            color = Color(0xFFA1AAB8)
                        )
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
                        Text(
                            "MẪU LOCAL",
                            color = Color(0xFF22C55E),
                            fontSize = 10.sp,
                            fontWeight = FontWeight.SemiBold
                        )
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

                state.selection?.let { selection ->
                    Spacer(Modifier.height(12.dp))
                    InfoCard(
                        when (selection) {
                            is BuildSourceSelection.Image ->
                                "Đã chọn ảnh · ${selection.mimeType}"
                            is BuildSourceSelection.Template ->
                                "Đã chọn mẫu · ${selection.option.displayName}"
                        }
                    )
                    TextButton(onClick = onClearSelection) {
                        Text("Bỏ chọn nguồn")
                    }
                }

                state.errorMessage?.let { message ->
                    Spacer(Modifier.height(8.dp))
                    Text(
                        message,
                        color = MaterialTheme.colorScheme.error,
                        fontSize = 13.sp
                    )
                }

                Spacer(Modifier.height(18.dp))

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
            Text(
                title,
                color = Color(0xFFF8FAFC),
                fontWeight = FontWeight.SemiBold,
                fontSize = 16.sp
            )
            Spacer(Modifier.height(5.dp))
            Text(
                description,
                color = Color(0xFFA1AAB8),
                fontSize = 12.sp
            )
            Spacer(Modifier.height(12.dp))
            OutlinedButton(
                onClick = onClick,
                modifier = Modifier.fillMaxWidth()
            ) {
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
    Text(
        "Đầu vào đã qua bước kiểm tra cơ bản. Phân tích chưa được khởi chạy.",
        color = Color(0xFFA1AAB8),
        fontSize = 13.sp
    )
    Spacer(Modifier.height(8.dp))
    Text(
        "Provider phân tích và hợp đồng xử lý sẽ được tích hợp ở bước thiết kế tiếp theo.",
        color = Color(0xFF64748B),
        fontSize = 12.sp
    )
    Spacer(Modifier.height(20.dp))
    OutlinedButton(
        onClick = onBackToSource,
        modifier = Modifier.fillMaxWidth()
    ) {
        Text("Quay lại nguồn")
    }
}
''',

"app/src/main/java/dev/bosz/ctrlui/app/AppGraph.kt": r'''package dev.bosz.ctrlui.app

import android.content.Context
import dev.bosz.ctrlui.core.application.build.ImageInputValidator
import dev.bosz.ctrlui.core.application.build.TemplateCatalog
import dev.bosz.ctrlui.core.application.build.UnconfiguredTemplateCatalog
import dev.bosz.ctrlui.features.build.BuildSourceSessionStore
import dev.bosz.ctrlui.platform.android.media.AndroidImageInputAdapter

data class AppGraph(
    val versionName: String,
    val localOnly: Boolean,
    val templateCatalog: TemplateCatalog,
    val imageInputValidator: ImageInputValidator,
    val buildSourceSessions: BuildSourceSessionStore
) {
    companion object {
        fun create(context: Context): AppGraph = AppGraph(
            versionName = "0.1.0-dev",
            localOnly = true,
            templateCatalog = UnconfiguredTemplateCatalog,
            imageInputValidator = AndroidImageInputAdapter(context.contentResolver),
            buildSourceSessions = BuildSourceSessionStore()
        )
    }
}
''',

"app/src/main/java/dev/bosz/ctrlui/app/CtrlUiApp.kt": r'''package dev.bosz.ctrlui.app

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
''',

"app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationHost.kt": r'''package dev.bosz.ctrlui.app.navigation

import androidx.activity.compose.BackHandler
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.runtime.setValue
import dev.bosz.ctrlui.app.AppGraph
import dev.bosz.ctrlui.features.build.BuildSourceScreen
import dev.bosz.ctrlui.features.shell.AppShellScreen
import dev.bosz.ctrlui.features.shell.FeaturePlaceholderScreen
import dev.bosz.ctrlui.features.shell.LiveTypeSelectionScreen

@Composable
fun NavigationHost(graph: AppGraph) {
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
                templateCatalog = graph.templateCatalog,
                imageInputValidator = graph.imageInputValidator,
                sessionStore = graph.buildSourceSessions,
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
''',

"app/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt": r'''package dev.bosz.ctrlui.features.build

import dev.bosz.ctrlui.core.application.build.TemplateOption
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class BuildSourceReducerTest {

    @Test
    fun pickerCancellationDoesNotCreateOrReplaceSelection() {
        val initial = BuildSourceUiState()
        val opened = reduceBuildSourceState(initial, BuildSourceEvent.ImagePickerOpened)
        val cancelled = reduceBuildSourceState(opened, BuildSourceEvent.ImagePickerCancelled)

        assertNull(cancelled.selection)
        assertFalse(cancelled.isImagePickerOpen)
        assertFalse(cancelled.canContinue)
    }

    @Test
    fun invalidReplacementImagePreservesPreviouslyValidSelection() {
        val selected = BuildSourceSelection.Image(
            uri = "content://images/valid",
            mimeType = "image/png"
        )
        val initial = BuildSourceUiState(selection = selected)
        val validating = reduceBuildSourceState(
            initial,
            BuildSourceEvent.ImagePicked("content://images/broken")
        )
        val rejected = reduceBuildSourceState(
            validating,
            BuildSourceEvent.ImageRejected("Không đọc được ảnh.")
        )

        assertEquals(selected, rejected.selection)
        assertFalse(rejected.isValidatingImage)
        assertEquals("Không đọc được ảnh.", rejected.errorMessage)
        assertTrue(rejected.canContinue)
    }

    @Test
    fun validatedImageBecomesTheActiveSource() {
        val state = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ImagePicked("content://images/one")
        )
        val ready = reduceBuildSourceState(
            state,
            BuildSourceEvent.ImageValidated("content://images/one", "image/jpeg")
        )

        assertEquals(
            BuildSourceSelection.Image("content://images/one", "image/jpeg"),
            ready.selection
        )
        assertTrue(ready.canContinue)
    }

    @Test
    fun emptyCatalogIsDifferentFromUnconfiguredCatalog() {
        val empty = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.TemplatesLoaded(emptyList())
        )
        val unavailable = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.TemplatesUnavailable
        )

        assertEquals(TemplateLoadState.Empty, empty.templateLoadState)
        assertEquals(TemplateLoadState.Unavailable, unavailable.templateLoadState)
    }

    @Test
    fun selectingTemplateReplacesImageSource() {
        val option = TemplateOption("template-1", "Mẫu đăng nhập")
        val imageState = BuildSourceUiState(
            selection = BuildSourceSelection.Image("content://images/one", "image/png")
        )
        val selected = reduceBuildSourceState(
            imageState,
            BuildSourceEvent.TemplateSelected(option)
        )

        assertEquals(BuildSourceSelection.Template(option), selected.selection)
        assertTrue(selected.canContinue)
    }

    @Test
    fun continueRequiresValidInputAndOnlyOpensPreparation() {
        val empty = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ContinueToPreparation
        )
        assertFalse(empty.isPreparing)

        val ready = reduceBuildSourceState(
            BuildSourceUiState(
                selection = BuildSourceSelection.Image("content://images/one", "image/png")
            ),
            BuildSourceEvent.ContinueToPreparation
        )

        assertTrue(ready.isPreparing)
        assertTrue(ready.canContinue.not())

        val returned = reduceBuildSourceState(ready, BuildSourceEvent.BackToSource)
        assertFalse(returned.isPreparing)
        assertTrue(returned.canContinue)
    }
}
''',
}

# Preserve pre-existing local versions before replacing any tracked/untracked target.
for relative in list(files.keys()) + ["Progress.md"]:
    original = source_root / relative
    if original.exists():
        destination = backup_root / "source" / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(original, destination)

touched = []
for relative, content in files.items():
    destination = source_root / relative
    atomic_write(destination, content)
    touched.append(destination)

progress_content = f'''# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Phạm vi: local-first, offline, Android native.
- Gradle hiện chỉ có module `:app`; package boundary không đồng nghĩa Gradle module.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- App Shell / Navigation đã có Source; Build trước đây là placeholder.
- Debug, Unit Test, Release APK, Release AAB và Fresh R8: pipeline `all --fresh` đã PASS theo hồ sơ trước.
- Release APK unsigned; Release AAB đã xác minh chữ ký theo hồ sơ trước.
- Cài Debug APK, startup smoke và thao tác App Shell / Navigation: PASS theo kết quả đã ghi nhận trước.
- Chưa có Feature nào được nghiệm thu đủ năm tiêu chí tại Sổ neo.

## Đã hoàn tất

- Duyệt kiến trúc logic và cây trách nhiệm vật lý.
- Duyệt build baseline qua project thử nghiệm cô lập.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Tạo `.gitignore`.
- Build Debug, Unit Test, Release APK, Release AAB và Fresh R8 đã có kết quả PASS trong hồ sơ trước.
- Startup smoke và kiểm thử thủ công App Shell / Navigation đã có kết quả PASS trong hồ sơ trước.
- Duyệt Build Source:
  - Build thường tách biệt Build Live.
  - Hai nguồn: ảnh chụp màn hình và Template local.
  - Hủy Photo Picker không tạo nguồn mới.
  - Ảnh lỗi không làm mất nguồn hợp lệ trước đó.
  - Kho mẫu rỗng chỉ được báo rỗng khi Repository thực sự trả danh sách rỗng.
  - Chỉ Continue khi có đầu vào hợp lệ; Continue không tự chạy phân tích.
- Triển khai Source lần đầu cho Build Source:
  - UI State, Event và reducer độc lập để kiểm thử.
  - Android Photo Picker được cô lập trong Platform adapter.
  - Image validator kiểm tra MIME và khả năng mở/đọc nội dung.
  - Template Catalog application contract; mặc định `NotConfigured`, không giả làm kho mẫu rỗng.
  - Build Source session state giữ trong bộ nhớ khi process còn sống; không lưu URI vào database.
  - Continue mở bước chuẩn bị; chưa gọi provider phân tích.
  - Có Unit Test cho reducer; chưa có kết quả chạy test trong phiên này.

## Đang làm

- Build Source: chờ Bosz chạy build, unit test và smoke test trên thiết bị.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa được tự suy diễn.

## Tiếp theo

1. Chạy build và `:app:testDebugUnitTest`; xử lý lỗi compile/test nếu có.
2. Smoke test Photo Picker: chọn ảnh hợp lệ, hủy chọn, chọn ảnh không đọc được, chuyển qua lại giữa nguồn ảnh và mẫu.
3. Xác nhận URI chỉ dùng trong phiên process hiện tại; sau khi process kết thúc phải chọn lại nếu không có cơ chế lưu trữ được duyệt.
4. Thiết kế canonical Template model, Repository và persistence trước khi nối Template Catalog.
5. Thiết kế hợp đồng chuẩn bị/phân tích trước khi tích hợp Dump, Vision hoặc Hybrid.
6. Nghiệm thu Build theo đủ năm tiêu chí trong Sổ neo; chỉ PASS khi cả năm cùng đạt.

## File và backup

- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/core/application/build/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/platform/android/media/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/features/build/`.
- Source cập nhật: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/AppGraph.kt`.
- Source cập nhật: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/CtrlUiApp.kt`.
- Source cập nhật: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationHost.kt`.
- Test: `ctrlui/app/src/test/java/dev/bosz/ctrlui/features/build/`.
- Hồ sơ: `ctrlui/Progress.md`.
- Command history: `ctrlui/artifacts/command-history/{session}.md` và `{session}.sh`.
- Backup file đích đã tồn tại: `~/None/backup/ctrlui/{session}/source/`.
- Tmp/log: `~/None/tmp/ctrlui/{session}/`.
- History status: GENERATED; chờ output thực thi của Bosz.
'''.replace("{session}", session)

atomic_write(progress_path, progress_content)
touched.append(progress_path)

script_text = history_sh.read_text(encoding="utf-8")
history_record = f'''# CtrlUi Command History — {session}

- Session: `{session}`
- Timestamp UTC: generated by Termux at execution.
- Objective: cập nhật Progress và triển khai lát cắt đầu tiên của Build Source.
- Approved scope: BuildSource UI, UI State/Event reducer, Template Catalog contract, Android Photo Picker adapter, image validation adapter, AppGraph wiring, NavigationHost wiring và reducer tests.
- Cloud baseline: `th3h3m0i-del/ten-reepo`, `{cloud_baseline}`.
- Local HEAD lúc sinh lệnh: `{local_head}`.
- Source root: `ctrlui/`; Git root: repository root.
- Gradle scope: giữ nguyên module `:app`; không sửa settings.gradle.kts hoặc thêm module.
- Template: chỉ tạo application contract và `NotConfigured` default; không tạo canonical Template model hoặc Repository giả.
- Image URI: giữ trong in-memory BuildSource session khi process còn sống; không ghi database, không tự copy ảnh, không xin quyền đọc toàn thư viện.
- Continue: chỉ mở bước chuẩn bị; không gọi provider phân tích.
- Files expected: các file Source/Test trong `ctrlui/app/`, `ctrlui/Progress.md`, cặp history trong `ctrlui/artifacts/command-history/`.
- Backup: `~/None/backup/ctrlui/{session}/source/`.
- Temporary: `~/None/tmp/ctrlui/{session}/`.
- Status: GENERATED.
- Runtime evidence: chưa có; chờ Bosz gửi output.
- Cloud status: LOCAL ONLY cho tới khi Bosz đồng bộ và GitHub API đọc lại xác nhận.

## Nguyên văn khối lệnh
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
