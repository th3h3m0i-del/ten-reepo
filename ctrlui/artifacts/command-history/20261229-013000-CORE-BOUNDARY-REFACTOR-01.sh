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
SESSION="20261229-013000-CORE-BOUNDARY-REFACTOR-01"
CLOUD_BASELINE="180b89214adead936215fec292a9de427522255c"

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
    old_mode = path.stat().st_mode & 0o777 if path.exists() else 0o644

    fd, temp_name = tempfile.mkstemp(
        prefix=f".{path.name}.",
        suffix=".tmp",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(content)
            stream.flush()
            os.fsync(stream.fileno())
        os.chmod(temp_name, old_mode)
        os.replace(temp_name, path)
    except Exception:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise

    touched.append(str(path.relative_to(root)))

def read(relative):
    return (root / relative).read_text(encoding="utf-8")

def replace_once(content, old, new, label):
    count = content.count(old)
    if count != 1:
        raise RuntimeError(f"{label}: expected exactly one match, got {count}")
    return content.replace(old, new, 1)

# ----- 1. Dependency direction -----

p = "core/model/build.gradle.kts"
s = read(p)
s = replace_once(
    s,
    '    implementation(project(":core:common"))\n',
    '',
    "Model must be independent"
)
atomic_write(p, s)

p = "core/contracts/build.gradle.kts"
s = read(p)
s = replace_once(
    s,
    'dependencies {\n}\n',
    '''dependencies {
    implementation(project(":core:common"))
    implementation(project(":core:model"))
}
''',
    "Contracts dependencies"
)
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

# ----- 2. Repository contract -----

atomic_write(
    "core/contracts/src/main/java/dev/bosz/ctrlui/core/contracts/template/TemplateRepository.kt",
    '''package dev.bosz.ctrlui.core.contracts.template

import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.model.Template

/**
 * Contract for retrieving canonical Template records.
 * Implementations belong to Data; Core never assumes a storage technology.
 */
fun interface TemplateRepository {
    suspend fun getAll(): AppResult<List<Template>>
}
'''
)

# ----- 3. Application use cases -----

atomic_write(
    "core/application/src/main/java/dev/bosz/ctrlui/core/application/build/LoadTemplatesUseCase.kt",
    '''package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.contracts.template.TemplateRepository
import dev.bosz.ctrlui.core.model.Template

class LoadTemplatesUseCase(
    private val repository: TemplateRepository
) {
    suspend fun execute(): AppResult<List<Template>> =
        repository.getAll()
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

# ----- 4. Remove Application-owned UI projection/catalog -----

old_catalog = root / "core/application/src/main/java/dev/bosz/ctrlui/core/application/build/TemplateCatalog.kt"
if old_catalog.exists():
    old_catalog.unlink()
    touched.append(str(old_catalog.relative_to(root)))

# ----- 5. Feature-owned UI projection -----

p = "features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceState.kt"
s = read(p)
s = replace_once(
    s,
    'import dev.bosz.ctrlui.core.application.build.TemplateOption\n\n',
    '',
    "Remove Application UI projection import"
)
s = replace_once(
    s,
    'sealed interface BuildSourceSelection {\n',
    '''data class TemplateOption(
    val id: String,
    val displayName: String
)

sealed interface BuildSourceSelection {
''',
    "Move TemplateOption into Feature"
)
atomic_write(p, s)

p = "features/build/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt"
s = read(p)
s = replace_once(
    s,
    'import dev.bosz.ctrlui.core.application.build.TemplateOption\n',
    '',
    "Update reducer test projection import"
)
atomic_write(p, s)

# ----- 6. Refactor BuildSourceScreen orchestration and platform boundary -----

p = "features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
s = read(p)

remove_imports = [
    "import android.graphics.Bitmap\n",
    "import android.graphics.BitmapFactory\n",
    "import android.net.Uri\n",
    "import androidx.compose.foundation.Image\n",
    "import androidx.compose.foundation.layout.size\n",
    "import androidx.compose.ui.draw.clip\n",
    "import androidx.compose.ui.layout.ContentScale\n",
    "import androidx.compose.ui.graphics.asImageBitmap\n",
    "import androidx.compose.ui.platform.LocalContext\n",
    "import androidx.compose.runtime.produceState\n",
    "import java.io.IOException\n",
    "import kotlinx.coroutines.Dispatchers\n",
    "import kotlinx.coroutines.withContext\n",
    "import dev.bosz.ctrlui.core.application.build.TemplateCatalog\n",
    "import dev.bosz.ctrlui.core.application.build.TemplateCatalogResult\n",
    "import dev.bosz.ctrlui.core.application.build.TemplateOption\n",
]
for item in remove_imports:
    s = s.replace(item, "")

s = replace_once(
    s,
    'import dev.bosz.ctrlui.core.contracts.build.ImageInputValidator\n',
    '''import dev.bosz.ctrlui.core.application.build.LoadTemplatesUseCase
import dev.bosz.ctrlui.core.application.build.ValidateImageInputUseCase
import dev.bosz.ctrlui.core.common.AppError
import dev.bosz.ctrlui.core.common.AppResult
''',
    "Replace direct validator import with application use cases"
)

s = replace_once(
    s,
    '''    templateCatalog: TemplateCatalog,
    imageInputValidator: ImageInputValidator,
    sessionStore: BuildSourceSessionStore,
''',
    '''    loadTemplates: LoadTemplatesUseCase,
    validateImageInput: ValidateImageInputUseCase,
    sessionStore: BuildSourceSessionStore,
    imagePreview: @Composable (String, String, () -> Unit) -> Unit,
''',
    "BuildSourceScreen application boundary"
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
    "Pass platform preview renderer"
)

s = replace_once(
    s,
    'when (val result = imageInputValidator.validate(uri)) {',
    'when (val result = validateImageInput.execute(uri)) {',
    "Route image validation through Application"
)

s = replace_once(
    s,
    'when (val result = templateCatalog.loadAvailable()) {\n                    is TemplateCatalogResult.Available ->\n                        dispatch(BuildSourceEvent.TemplatesLoaded(result.templates))\n                    TemplateCatalogResult.NotConfigured ->\n                        dispatch(BuildSourceEvent.TemplatesUnavailable)\n                    is TemplateCatalogResult.Failed ->\n                        dispatch(BuildSourceEvent.TemplatesFailed(result.reason))\n                }',
    '''when (val result = loadTemplates.execute()) {
                    is AppResult.Success ->
                        dispatch(
                            BuildSourceEvent.TemplatesLoaded(
                                result.value.map { TemplateOption(it.id.value, it.name) }
                            )
                        )
                    is AppResult.Failure -> {
                        if (result.error is AppError.Unavailable) {
                            dispatch(BuildSourceEvent.TemplatesUnavailable)
                        } else {
                            dispatch(BuildSourceEvent.TemplatesFailed(result.error.message))
                        }
                    }
                    AppResult.Cancelled ->
                        dispatch(BuildSourceEvent.TemplatesFailed("Tác vụ tải mẫu đã bị hủy."))
                }''',
    "Route Template retrieval through Application"
)

s = replace_once(
    s,
    '''private fun BuildSourceContent(
    state: BuildSourceUiState,
    onBack: () -> Unit,
''',
    '''private fun BuildSourceContent(
    state: BuildSourceUiState,
    imagePreview: @Composable (String, String, () -> Unit) -> Unit,
    onBack: () -> Unit,
''',
    "Inject preview renderer into content"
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
    "Replace Android preview implementation with injected renderer"
)

marker = "\n\n@Composable\nprivate fun SelectedImagePreview("
index = s.find(marker)
if index < 0:
    raise RuntimeError("SelectedImagePreview component anchor not found")
s = s[:index].rstrip() + "\n"
atomic_write(p, s)

# ----- 7. Move Android image preview to Platform adapter -----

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
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.produceState
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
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
    val bitmap by produceState<Bitmap?>(initialValue = null, key1 = uri) {
        value = withContext(Dispatchers.IO) {
            try {
                val parsedUri = Uri.parse(uri)
                val bounds = BitmapFactory.Options().apply {
                    inJustDecodeBounds = true
                }

                // First pass reads dimensions only; second pass decodes a bounded preview.
                // ContentResolver access is supplied by the Uri's Android content provider.
                val resolver = androidx.compose.ui.platform.LocalContext.current.contentResolver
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
        modifier = Modifier,
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFF111720))
    ) {
        Row(
            modifier = Modifier.padding(10.dp),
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

# ----- 8. Platform dependencies for the extracted preview -----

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
    "Platform Compose preview dependencies"
)
atomic_write(p, s)

# ----- 9. Composition Root wiring -----

p = "app/src/main/java/dev/bosz/ctrlui/app/AppGraph.kt"
atomic_write(
    p,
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
    'import dev.bosz.ctrlui.platform.android.media.rememberSystemImagePicker\n',
    '''import dev.bosz.ctrlui.platform.android.media.rememberSystemImagePicker
import dev.bosz.ctrlui.platform.android.media.AndroidSelectedImagePreview
''',
    "Import Platform image preview"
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
    "Wire Application use cases and Platform preview"
)
atomic_write(p, s)

# ----- 10. Application use case tests -----

atomic_write(
    "core/application/src/test/java/dev/bosz/ctrlui/core/application/build/LoadTemplatesUseCaseTest.kt",
    '''package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.common.AppError
import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.contracts.template.TemplateRepository
import dev.bosz.ctrlui.core.model.Template
import dev.bosz.ctrlui.core.model.TemplateId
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

        val result = kotlinx.coroutines.runBlocking {
            LoadTemplatesUseCase(repository).execute()
        }

        assertEquals(AppResult.Success(expected), result)
    }

    @Test
    fun preservesRepositoryUnavailableInsteadOfReportingEmptyList() {
        val repository = TemplateRepository {
            AppResult.Failure(
                AppError.Unavailable(
                    message = "Repository chưa được cấu hình.",
                    code = "not_configured"
                )
            )
        }

        val result = kotlinx.coroutines.runBlocking {
            LoadTemplatesUseCase(repository).execute()
        }

        assertTrue(result is AppResult.Failure)
        assertTrue((result as AppResult.Failure).error is AppError.Unavailable)
    }

    @Test
    fun preservesARealEmptyRepositoryResult() {
        val repository = TemplateRepository {
            AppResult.Success(emptyList())
        }

        val result = kotlinx.coroutines.runBlocking {
            LoadTemplatesUseCase(repository).execute()
        }

        assertEquals(AppResult.Success(emptyList<Template>()), result)
    }
}
'''
)

# ----- 11. Progress: current tranche and next steps -----

p = "Progress.md"
s = read(p)

start = s.find("## Đang làm\n")
end = s.find("## Tiếp theo\n")
if start < 0 or end < 0 or end <= start:
    raise RuntimeError("Progress current-work section anchors not found")

doing = '''## Đang làm

- Core Boundary Refactor:
  - Chuẩn hóa dependency direction giữa Model, Contracts và Application.
  - Chuyển Template Repository contract về Contracts; Application điều phối qua Use Case.
  - Feature giữ UI projection và reducer; không gọi Repository/validator trực tiếp.
  - Android image preview được chuyển vào Platform adapter và App Composition Root wiring.
  - Unit Test và Regression Build/Unit Test đang chờ runtime evidence.
  - Chưa triển khai `:data:local`.

'''
s = s[:start] + doing + s[end:]

start = s.find("## Tiếp theo\n")
end = s.find("## Hồ sơ liên quan\n")
if start < 0 or end < 0 or end <= start:
    raise RuntimeError("Progress next-step section anchors not found")

next_steps = '''## Tiếp theo

1. Chạy Regression Build/Unit Test cho Core, Application, Features Build, Platform Android và App.
2. Sửa các lỗi compile/test phát sinh từ boundary refactor theo runtime evidence.
3. Thiết kế `:data:local`: Room3 schema, Repository implementation, migration và asset storage.
4. Thiết kế `:orchestration`: registry, capability resolution, cancellation và fallback policy.
5. Tạo Provider theo hợp đồng; không để Feature gọi Provider trực tiếp.
6. Tích hợp Build Source vào Application Use Case và Repository.
7. Chỉ nghiệm thu Feature khi đủ năm tiêu chí tại Sổ neo.

'''
s = s[:start] + next_steps + s[end:]

history_ref = f"- Core Boundary Refactor: {session}."
if history_ref not in s:
    s = s.replace(
        "## Hồ sơ liên quan\n",
        "## Hồ sơ liên quan\n\n" + history_ref + "\n",
        1
    )

atomic_write(p, s)

print("MUTATE | SOURCE_REFACTOR=WRITTEN")
print("MUTATE | MODEL_COMMON_DEPENDENCY=REMOVED")
print("MUTATE | CONTRACTS_MODEL_COMMON_DEPENDENCIES=ADDED")
print("MUTATE | APPLICATION_USE_CASES=ADDED")
print("MUTATE | TEMPLATE_REPOSITORY_CONTRACT=ADDED")
print("MUTATE | FEATURE_ANDROID_PREVIEW_LEAK=EXTRACTED")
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
    printf '# CtrlUi Command History — CORE-BOUNDARY-REFACTOR\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf '%s\n' '- Objective: implement the approved Core/Contracts/Application boundary refactor and remove Android media access from Feature Build.'
    printf -- '- Cloud baseline: main@%s\n' "$CLOUD_BASELINE"
    printf '%s\n' '- Scope: dependency direction, Template Repository contract, Application use cases, Feature UI projection, Android preview adapter, AppGraph wiring, Unit Tests and Progress.'
    printf '%s\n' '- Excluded: :data:local implementation, orchestration implementation, Provider implementation, Product Spec changes and Termux knowledge changes.'
    printf '%s\n' '- Backup: none; source files are Git-tracked.'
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

printf '\nREPORT | BACKUP=NONE_GIT_TRACKED_SOURCE\n'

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
