# CtrlUi Command History — CORE-BOUNDARY-REPAIR

- Session: 20261229-020000-CORE-BOUNDARY-REPAIR-01
- Time: 2026-12-29 00:58:55 +0700
- Cloud baseline: th3h3m0i-del/ten-reepo main@180b89214adead936215fec292a9de427522255c
- Continues: 20261229-013000-CORE-BOUNDARY-REFACTOR-01
- Previous failure: Contracts Gradle file had no dependencies block; the preceding command attempted to replace a nonexistent empty block.
- Partial state: previous command removed Model -> Common dependency and created its local .sh history before failing.
- Objective: complete the approved Core Boundary Refactor from the current local state.
- Scope: dependency direction, Template Repository contract, Application use cases, Feature UI projection, Android preview adapter, AppGraph wiring, tests and Progress.
- Excluded: :data:local, orchestration implementation, Provider implementation, Product Spec and Termux knowledge changes.
- Backup: none; changed source is Git-tracked. Previous command history is preserved.
- Temp: /data/data/com.termux/files/home/None/tmp/ctrlui/20261229-020000-CORE-BOUNDARY-REPAIR-01
- Status: GENERATED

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
umask 077

# ==================== SETUP ====================
SESSION="20261229-020000-CORE-BOUNDARY-REPAIR-01"
CLOUD_BASELINE="180b89214adead936215fec292a9de427522255c"
PREVIOUS_SESSION="20261229-013000-CORE-BOUNDARY-REFACTOR-01"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

for tool in realpath git date mkdir chmod cp mktemp mv sha256sum python3; do
    command -v "$tool" >/dev/null 2>&1 || exit 2
done

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"

mkdir -p "$HISTORY_DIR" "$RUN_DIR"
chmod 700 "$RUN_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | PREVIOUS_SESSION=%s\n' "$PREVIOUS_SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | PROGRESS=%s\n' "$PROGRESS"
printf 'SETUP | HISTORY_DIR=%s\n' "$HISTORY_DIR"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

python3 - "$SOURCE_ROOT" "$SESSION" <<'PY'
from pathlib import Path
import os
import re
import sys
import tempfile

root = Path(sys.argv[1])
session = sys.argv[2]
touched = []

def atomic_write(relative, content):
    path = root / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    mode = path.stat().st_mode & 0o777 if path.exists() else 0o644

    fd, tmp = tempfile.mkstemp(
        prefix=f".{path.name}.",
        suffix=".tmp",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(content)
            stream.flush()
            os.fsync(stream.fileno())
        os.chmod(tmp, mode)
        os.replace(tmp, path)
    except Exception:
        try:
            os.unlink(tmp)
        except FileNotFoundError:
            pass
        raise

    touched.append(str(path.relative_to(root)))

def read(relative):
    return (root / relative).read_text(encoding="utf-8")

def replace_once(content, old, new, label):
    count = content.count(old)
    if count != 1:
        raise RuntimeError(f"{label}: expected one match, got {count}")
    return content.replace(old, new, 1)

# ----- 1. Core dependency direction -----

p = "core/model/build.gradle.kts"
s = read(p)
s = s.replace('    implementation(project(":core:common"))\n', '')
atomic_write(p, s)

p = "core/contracts/build.gradle.kts"
s = read(p)
s = s.rstrip() + '''

dependencies {
    implementation(project(":core:common"))
    implementation(project(":core:model"))
}
'''
atomic_write(p, s)

p = "core/application/build.gradle.kts"
s = read(p)
s = replace_once(
    s,
    '''dependencies {
    implementation(project(":core:contracts"))
}
''',
    '''dependencies {
    implementation(project(":core:common"))
    implementation(project(":core:model"))
    implementation(project(":core:domain"))
    implementation(project(":core:contracts"))

    testImplementation("junit:junit:4.13.2")
}
''',
    "Application dependencies"
)
atomic_write(p, s)

# ----- 2. Contracts: canonical Template repository -----

atomic_write(
    "core/contracts/src/main/java/dev/bosz/ctrlui/core/contracts/template/TemplateRepository.kt",
    '''package dev.bosz.ctrlui.core.contracts.template

import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.model.Template

/**
 * Contract for retrieving canonical Template records.
 * Concrete storage implementations belong to Data.
 */
fun interface TemplateRepository {
    suspend fun getAll(): AppResult<List<Template>>
}
'''
)

# ----- 3. Application: use cases and application result -----

atomic_write(
    "core/application/src/main/java/dev/bosz/ctrlui/core/application/build/LoadTemplatesUseCase.kt",
    '''package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.common.AppError
import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.contracts.template.TemplateRepository
import dev.bosz.ctrlui.core.model.Template

sealed interface LoadTemplatesResult {
    data class Available(val templates: List<Template>) : LoadTemplatesResult
    data object Unavailable : LoadTemplatesResult
    data class Failed(val reason: String) : LoadTemplatesResult
    data object Cancelled : LoadTemplatesResult
}

class LoadTemplatesUseCase(
    private val repository: TemplateRepository
) {
    suspend fun execute(): LoadTemplatesResult =
        when (val result = repository.getAll()) {
            is AppResult.Success ->
                LoadTemplatesResult.Available(result.value)

            is AppResult.Failure ->
                if (result.error is AppError.Unavailable) {
                    LoadTemplatesResult.Unavailable
                } else {
                    LoadTemplatesResult.Failed(result.error.message)
                }

            AppResult.Cancelled ->
                LoadTemplatesResult.Cancelled
        }
}
'''
)

atomic_write(
    "core/application/src/main/java/dev/bosz/ctrlui/core/application/build/ValidateImageInputUseCase.kt",
    '''package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.contracts.build.ImageInputValidationResult
import dev.bosz.ctrlui.core.contracts.build.ImageInputValidator

class ValidateImageInputUseCase(
    private val validator: ImageInputValidator
) {
    suspend fun execute(uri: String): ImageInputValidationResult =
        validator.validate(uri)
}
'''
)

old_catalog = root / "core/application/src/main/java/dev/bosz/ctrlui/core/application/build/TemplateCatalog.kt"
if old_catalog.exists():
    old_catalog.unlink()
    touched.append(str(old_catalog.relative_to(root)))

# ----- 4. Feature: own UI projection -----

p = "features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceState.kt"
s = read(p)
s = s.replace(
    "import dev.bosz.ctrlui.core.application.build.TemplateOption\n\n",
    ""
)
s = replace_once(
    s,
    "sealed interface BuildSourceSelection {",
    '''data class TemplateOption(
    val id: String,
    val displayName: String
)

sealed interface BuildSourceSelection {''',
    "Feature-owned TemplateOption"
)
atomic_write(p, s)

p = "features/build/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt"
s = read(p)
s = s.replace(
    "import dev.bosz.ctrlui.core.application.build.TemplateOption\n",
    ""
)
atomic_write(p, s)

# ----- 5. Feature: use cases, no Android media access -----

p = "features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
s = read(p)

start = s.index("package dev.bosz.ctrlui.features.build")
end = s.index("@Composable\nfun BuildSourceScreen(")

imports = '''package dev.bosz.ctrlui.features.build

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
import dev.bosz.ctrlui.core.application.build.LoadTemplatesResult
import dev.bosz.ctrlui.core.application.build.LoadTemplatesUseCase
import dev.bosz.ctrlui.core.application.build.ValidateImageInputUseCase
import dev.bosz.ctrlui.core.contracts.build.ImageInputValidationResult
import dev.bosz.ctrlui.core.contracts.media.ImagePicker
import kotlinx.coroutines.launch
import java.util.UUID

'''

s = imports + s[end:]

s = replace_once(
    s,
    '''    templateCatalog: TemplateCatalog,
    imageInputValidator: ImageInputValidator,
''',
    '''    loadTemplates: LoadTemplatesUseCase,
    validateImageInput: ValidateImageInputUseCase,
''',
    "Feature use case parameters"
)

s = replace_once(
    s,
    '''    BuildSourceContent(
        state = state,
''',
    '''    BuildSourceContent(
        state = state,
        imagePreview = imagePreview,
''',
    "Pass Platform preview renderer"
)

s = replace_once(
    s,
    "imageInputValidator.validate(uri)",
    "validateImageInput.execute(uri)",
    "Image validation use case"
)

old_catalog_call = '''when (val result = templateCatalog.loadAvailable()) {
                    is TemplateCatalogResult.Available ->
                        dispatch(BuildSourceEvent.TemplatesLoaded(result.templates))
                    TemplateCatalogResult.NotConfigured ->
                        dispatch(BuildSourceEvent.TemplatesUnavailable)
                    is TemplateCatalogResult.Failed ->
                        dispatch(BuildSourceEvent.TemplatesFailed(result.reason))
                }'''

new_catalog_call = '''when (val result = loadTemplates.execute()) {
                    is LoadTemplatesResult.Available ->
                        dispatch(
                            BuildSourceEvent.TemplatesLoaded(
                                result.templates.map {
                                    TemplateOption(it.id.value, it.name)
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
                }'''

s = replace_once(
    s,
    old_catalog_call,
    new_catalog_call,
    "Template loading use case"
)

s = replace_once(
    s,
    '''private fun BuildSourceContent(
    state: BuildSourceUiState,
''',
    '''private fun BuildSourceContent(
    state: BuildSourceUiState,
    imagePreview: @Composable (String, String, () -> Unit) -> Unit,
''',
    "Inject image preview renderer"
)

s = replace_once(
    s,
    '''                        SelectedImagePreview(
                            uri = selection.uri,
                            mimeType = selection.mimeType,
                            onClearSelection = onClearSelection
                        )''',
    '''                        imagePreview(
                            selection.uri,
                            selection.mimeType,
                            onClearSelection
                        )''',
    "Replace local Android preview"
)

preview_marker = "\n\n@Composable\nprivate fun SelectedImagePreview("
preview_index = s.find(preview_marker)
if preview_index < 0:
    raise RuntimeError("SelectedImagePreview extraction anchor not found")
s = s[:preview_index].rstrip() + "\n"

# Add the injected renderer to the public screen signature.
s = replace_once(
    s,
    '''    sessionStore: BuildSourceSessionStore,
    onBack: () -> Unit
''',
    '''    sessionStore: BuildSourceSessionStore,
    imagePreview: @Composable (String, String, () -> Unit) -> Unit,
    onBack: () -> Unit
''',
    "BuildSourceScreen preview parameter"
)

atomic_write(p, s)

# ----- 6. Platform: Android image preview adapter -----

atomic_write(
    "platform/android/src/main/java/dev/bosz/ctrlui/platform/android/media/AndroidSelectedImagePreview.kt",
    '''package dev.bosz.ctrlui.platform.android.media

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.produceState
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import java.io.IOException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

@Composable
fun AndroidSelectedImagePreview(
    uri: String,
    mimeType: String,
    onClearSelection: () -> Unit
) {
    // Capture Android context in the composable scope, not inside the coroutine.
    val resolver = LocalContext.current.contentResolver

    val bitmap by produceState<Bitmap?>(initialValue = null, key1 = uri) {
        value = withContext(Dispatchers.IO) {
            try {
                val parsedUri = Uri.parse(uri)
                val bounds = BitmapFactory.Options().apply {
                    inJustDecodeBounds = true
                }

                resolver.openInputStream(parsedUri)?.use {
                    BitmapFactory.decodeStream(it, null, bounds)
                }

                if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
                    null
                } else {
                    var sample = 1
                    while (
                        bounds.outWidth / sample > 512 ||
                        bounds.outHeight / sample > 512
                    ) {
                        sample *= 2
                    }

                    val options = BitmapFactory.Options().apply {
                        inSampleSize = sample
                        inPreferredConfig = Bitmap.Config.ARGB_8888
                    }

                    resolver.openInputStream(parsedUri)?.use {
                        BitmapFactory.decodeStream(it, null, options)
                    }
                }
            } catch (_: SecurityException) {
                null
            } catch (_: IOException) {
                null
            } catch (_: IllegalArgumentException) {
                null
            }
        }
    }

    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFF111720))
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(10.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            if (bitmap != null) {
                Image(
                    bitmap = bitmap!!.asImageBitmap(),
                    contentDescription = "Ảnh đã chọn",
                    modifier = Modifier
                        .size(88.dp)
                        .clip(RoundedCornerShape(12.dp)),
                    contentScale = ContentScale.Crop
                )
            } else {
                Card(
                    modifier = Modifier.size(88.dp),
                    shape = RoundedCornerShape(12.dp),
                    colors = CardDefaults.cardColors(
                        containerColor = Color(0xFF19212C)
                    )
                ) {
                    Text(
                        "Ảnh",
                        modifier = Modifier.padding(12.dp),
                        color = Color(0xFFA1AAB8),
                        fontSize = 12.sp
                    )
                }
            }

            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.Center
            ) {
                Text(
                    "ẢNH ĐÃ CHỌN",
                    color = Color(0xFF22C55E),
                    fontSize = 10.sp,
                    fontWeight = FontWeight.SemiBold
                )
                Text(
                    mimeType,
                    color = Color(0xFFA1AAB8),
                    fontSize = 12.sp
                )
                TextButton(onClick = onClearSelection) {
                    Text("Bỏ chọn ảnh")
                }
            }
        }
    }
}
'''
)

p = "platform/android/build.gradle.kts"
s = read(p)
s = replace_once(
    s,
    '''    implementation("androidx.compose.runtime:runtime")
''',
    '''    implementation("androidx.compose.runtime:runtime")
    implementation("androidx.compose.foundation:foundation")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-graphics")
''',
    "Platform Compose UI dependencies"
)
atomic_write(p, s)

# ----- 7. App: Composition Root wiring -----

atomic_write(
    "app/src/main/java/dev/bosz/ctrlui/app/AppGraph.kt",
    '''package dev.bosz.ctrlui.app

import android.content.Context
import dev.bosz.ctrlui.core.application.build.LoadTemplatesUseCase
import dev.bosz.ctrlui.core.application.build.ValidateImageInputUseCase
import dev.bosz.ctrlui.core.common.AppError
import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.contracts.template.TemplateRepository
import dev.bosz.ctrlui.core.model.Template
import dev.bosz.ctrlui.features.build.BuildSourceSessionStore
import dev.bosz.ctrlui.platform.android.media.AndroidImageInputAdapter

private object UnconfiguredTemplateRepository : TemplateRepository {
    override suspend fun getAll(): AppResult<List<Template>> =
        AppResult.Failure(
            AppError.Unavailable(
                message = "Local Template Repository has not been configured.",
                code = "template_repository_not_configured"
            )
        )
}

data class AppGraph(
    val versionName: String,
    val localOnly: Boolean,
    val loadTemplates: LoadTemplatesUseCase,
    val validateImageInput: ValidateImageInputUseCase,
    val buildSourceSessions: BuildSourceSessionStore
) {
    companion object {
        fun create(context: Context): AppGraph = AppGraph(
            versionName = "0.1.0-dev",
            localOnly = true,
            loadTemplates = LoadTemplatesUseCase(UnconfiguredTemplateRepository),
            validateImageInput = ValidateImageInputUseCase(
                AndroidImageInputAdapter(context.contentResolver)
            ),
            buildSourceSessions = BuildSourceSessionStore()
        )
    }
}
'''
)

p = "app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationHost.kt"
s = read(p)

s = replace_once(
    s,
    "import dev.bosz.ctrlui.platform.android.media.rememberSystemImagePicker\n",
    '''import dev.bosz.ctrlui.platform.android.media.rememberSystemImagePicker
import dev.bosz.ctrlui.platform.android.media.AndroidSelectedImagePreview
''',
    "Navigation Platform preview import"
)

s = replace_once(
    s,
    '''                templateCatalog = graph.templateCatalog,
                imageInputValidator = graph.imageInputValidator,
                sessionStore = graph.buildSourceSessions,
''',
    '''                loadTemplates = graph.loadTemplates,
                validateImageInput = graph.validateImageInput,
                sessionStore = graph.buildSourceSessions,
                imagePreview = { uri, mimeType, onClear ->
                    AndroidSelectedImagePreview(
                        uri = uri,
                        mimeType = mimeType,
                        onClearSelection = onClear
                    )
                },
''',
    "Navigation use case and Platform wiring"
)

atomic_write(p, s)

# ----- 8. Application use case tests -----

atomic_write(
    "core/application/src/test/java/dev/bosz/ctrlui/core/application/build/LoadTemplatesUseCaseTest.kt",
    '''package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.common.AppError
import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.contracts.template.TemplateRepository
import dev.bosz.ctrlui.core.model.Template
import dev.bosz.ctrlui.core.model.TemplateId
import kotlin.coroutines.Continuation
import kotlin.coroutines.EmptyCoroutineContext
import kotlin.coroutines.startCoroutine
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class LoadTemplatesUseCaseTest {

    @Test
    fun returnsCanonicalTemplatesFromRepository() {
        val expected = listOf(
            Template(
                id = TemplateId("template-1"),
                name = "Mẫu đăng nhập"
            )
        )
        val repository = TemplateRepository {
            AppResult.Success(expected)
        }

        val result = runSuspend {
            LoadTemplatesUseCase(repository).execute()
        }

        assertEquals(LoadTemplatesResult.Available(expected), result)
    }

    @Test
    fun unavailableRepositoryIsNotReportedAsEmpty() {
        val repository = TemplateRepository {
            AppResult.Failure(
                AppError.Unavailable(
                    message = "Repository chưa được cấu hình.",
                    code = "not_configured"
                )
            )
        }

        val result = runSuspend {
            LoadTemplatesUseCase(repository).execute()
        }

        assertEquals(LoadTemplatesResult.Unavailable, result)
    }

    @Test
    fun realEmptyRepositoryRemainsAnEmptyAvailableResult() {
        val repository = TemplateRepository {
            AppResult.Success(emptyList())
        }

        val result = runSuspend {
            LoadTemplatesUseCase(repository).execute()
        }

        assertEquals(LoadTemplatesResult.Available(emptyList()), result)
    }

    private fun <T> runSuspend(block: suspend () -> T): T {
        var outcome: Result<T>? = null
        block.startCoroutine(object : Continuation<T> {
            override val context = EmptyCoroutineContext

            override fun resumeWith(result: Result<T>) {
                outcome = result
            }
        })
        return checkNotNull(outcome).getOrThrow()
    }
}
'''
)

# ----- 9. Progress: reflect the actual implementation state -----

p = "Progress.md"
s = read(p)

doing = '''## Đang làm

- Core Boundary Refactor:
  - Chuẩn hóa dependency direction giữa Model, Contracts và Application.
  - Chuyển Template Repository contract về Contracts; Application điều phối qua Use Case.
  - Feature giữ UI projection và reducer; không gọi Repository/validator trực tiếp.
  - Android image preview thuộc Platform adapter; App là Composition Root.
  - Unit Test và Regression Build/Unit Test chưa có runtime evidence.
  - Chưa triển khai `:data:local`.

'''

next_steps = '''## Tiếp theo

1. Chạy Regression Build/Unit Test cho Core, Application, Features Build, Platform Android và App.
2. Sửa lỗi compile/test phát sinh theo runtime evidence.
3. Thiết kế `:data:local`: Room3 schema, Repository implementation, migration và asset storage.
4. Thiết kế `:orchestration`: registry, capability resolution, cancellation và fallback policy.
5. Tạo Provider theo hợp đồng; không để Feature gọi Provider trực tiếp.
6. Tích hợp Build Source với Repository local.
7. Chỉ nghiệm thu Feature khi đủ năm tiêu chí tại Sổ neo.

'''

s, count = re.subn(
    r"(?ms)^## Đang làm\n.*?(?=^## Tiếp theo\n)",
    doing,
    s,
    count=1
)
if count != 1:
    raise RuntimeError("Progress doing section anchor mismatch")

s, count = re.subn(
    r"(?ms)^## Tiếp theo\n.*?(?=^## Hồ sơ liên quan\n)",
    next_steps,
    s,
    count=1
)
if count != 1:
    raise RuntimeError("Progress next section anchor mismatch")

history_reference = f"- Core Boundary Refactor repair: {session}."
if history_reference not in s:
    s = replace_once(
        s,
        "## Hồ sơ liên quan\n",
        "## Hồ sơ liên quan\n\n" + history_reference + "\n",
        "Progress history reference"
    )

atomic_write(p, s)

print("MUTATE | DEPENDENCY_DIRECTION=UPDATED")
print("MUTATE | TEMPLATE_REPOSITORY_CONTRACT=ADDED")
print("MUTATE | APPLICATION_USE_CASES=ADDED")
print("MUTATE | FEATURE_UI_PROJECTION=RELOCATED")
print("MUTATE | ANDROID_PREVIEW=EXTRACTED_TO_PLATFORM")
print("MUTATE | APP_COMPOSITION_ROOT=Wired")
print("MUTATE | APPLICATION_TESTS=ADDED")
print("MUTATE | PROGRESS=UPDATED")
print("MUTATE | FILES_TOUCHED_BEGIN")
for item in touched:
    print("MUTATE | FILE=" + item)
print("MUTATE | FILES_TOUCHED_END")
PY

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — CORE-BOUNDARY-REPAIR\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf -- '- Cloud baseline: th3h3m0i-del/ten-reepo main@%s\n' "$CLOUD_BASELINE"
    printf -- '- Continues: %s\n' "$PREVIOUS_SESSION"
    printf '%s\n' '- Previous failure: Contracts Gradle file had no dependencies block; the preceding command attempted to replace a nonexistent empty block.'
    printf '%s\n' '- Partial state: previous command removed Model -> Common dependency and created its local .sh history before failing.'
    printf '%s\n' '- Objective: complete the approved Core Boundary Refactor from the current local state.'
    printf '%s\n' '- Scope: dependency direction, Template Repository contract, Application use cases, Feature UI projection, Android preview adapter, AppGraph wiring, tests and Progress.'
    printf '%s\n' '- Excluded: :data:local, orchestration implementation, Provider implementation, Product Spec and Termux knowledge changes.'
    printf '%s\n' '- Backup: none; changed source is Git-tracked. Previous command history is preserved.'
    printf -- '- Temp: %s\n' "$RUN_DIR"
    printf '%s\n\n' '- Status: GENERATED'
    printf '%s\n\n' '## Exact command'
    printf '%s\n' '```bash'
    cat "$HISTORY_SH"
    printf '\n%s\n' '```'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

# ==================== REPORT ====================
printf '\nREPORT | SETUP=PASS\n'
printf 'REPORT | MUTATE=COMPLETED\n'

printf '\nREPORT | TOUCHED_FILES\n'
git -C "$GIT_ROOT" status --short

printf '\nREPORT | HISTORY_FILES\n'
printf '%s\n' \
    "ctrlui/artifacts/command-history/$SESSION.md" \
    "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | PREVIOUS_HISTORY_PRESERVED=%s\n' "$PREVIOUS_SESSION"
printf 'REPORT | BACKUP=NONE_GIT_TRACKED_SOURCE\n'

printf '\nREPORT | HASHES\n'
sha256sum \
    "$PROGRESS" \
    "$HISTORY_MD" \
    "$HISTORY_SH" \
    "$SOURCE_ROOT/core/contracts/src/main/java/dev/bosz/ctrlui/core/contracts/template/TemplateRepository.kt" \
    "$SOURCE_ROOT/core/application/src/main/java/dev/bosz/ctrlui/core/application/build/LoadTemplatesUseCase.kt" \
    "$SOURCE_ROOT/core/application/src/main/java/dev/bosz/ctrlui/core/application/build/ValidateImageInputUseCase.kt" \
    "$SOURCE_ROOT/platform/android/src/main/java/dev/bosz/ctrlui/platform/android/media/AndroidSelectedImagePreview.kt"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | DIFF_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | NEXT=SEND_OUTPUT_FOR_REGRESSION_BUILD\n'
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"

```
