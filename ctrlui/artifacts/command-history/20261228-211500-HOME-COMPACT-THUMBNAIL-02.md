# 20261228-211500-HOME-COMPACT-THUMBNAIL-02

- Session: `20261228-211500-HOME-COMPACT-THUMBNAIL-02`
- Thời điểm ghi: `2026-12-28T13:59:44.979478+00:00`
- Mục tiêu: Thu gọn Home; đưa thumbnail và thao tác bỏ chọn ảnh lên gần khu vực chọn ảnh trong Build Source.
- Phạm vi: Home compact + Build Source image preview.
- Trạng thái: `GENERATED`
- Baseline cloud: `th3h3m0i-del/ten-reepo`, branch `main`, commit `783a19d90c35603315da3bd1cd467655160f2c9e`.
- File dự kiến chạm:
  - `ctrlui/app/src/main/java/dev/bosz/ctrlui/features/shell/AppShellScreen.kt`
  - `ctrlui/app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt`
  - `ctrlui/Progress.md`
- History script: `20261228-211500-HOME-COMPACT-THUMBNAIL-02.sh`
- Backup: Không tạo; source được yêu cầu ở trạng thái Git sạch trước khi chạy.
- Temp/log: `~/None/tmp/ctrlui/20261228-211500-HOME-COMPACT-THUMBNAIL-02/`

## Nguyên văn khối lệnh

~~~bash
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
SESSION="20261228-211500-HOME-COMPACT-THUMBNAIL-02"
EXPECTED_HEAD="783a19d90c35603315da3bd1cd467655160f2c9e"
SELF="$(realpath -e "${BASH_SOURCE[0]}")"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
LOG_DIR="$RUN_DIR/logs"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
DEVICE="127.0.0.1:5555"

need_cmd() {
    for tool in "$@"; do
        command -v "$tool" >/dev/null 2>&1 || {
            printf 'SETUP_FAIL | missing=%s\n' "$tool"
            exit 1
        }
    done
}

need_cmd realpath git python3 adb date mkdir sha256sum

[[ "$(git -C "$GIT_ROOT" rev-parse HEAD)" == "$EXPECTED_HEAD" ]] || {
    printf 'SETUP_FAIL | unexpected_HEAD=%s\n' \
        "$(git -C "$GIT_ROOT" rev-parse HEAD)"
    exit 1
}

[[ -z "$(git -C "$GIT_ROOT" status --porcelain)" ]] || {
    printf 'SETUP_FAIL | worktree_not_clean\n'
    git -C "$GIT_ROOT" status -s
    exit 1
}

[[ -f "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/shell/AppShellScreen.kt" ]]
[[ -f "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt" ]]
[[ -f "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/designsystem/components/FeatureActionCard.kt" ]]
[[ -f "$SOURCE_ROOT/Progress.md" ]]
[[ -f "$SOURCE_ROOT/ctrlui-build.sh" ]]

mkdir -p "$LOG_DIR" "$HISTORY_DIR"
chmod 700 "$RUN_DIR" "$LOG_DIR"

ADB_DEVICES="$(adb devices | awk 'NR>1 && $2=="device" {print $1}')"
[[ "$ADB_DEVICES" == "$DEVICE" ]] || {
    printf 'SETUP_FAIL | expected_device=%s | found=%s\n' "$DEVICE" "$ADB_DEVICES"
    exit 1
}

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$EXPECTED_HEAD"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | DEVICE=%s\n' "$DEVICE"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# Ghi history trước khi chạm source.
cp "$SELF" "$HISTORY_DIR/$SESSION.sh"
chmod 644 "$HISTORY_DIR/$SESSION.sh"

python3 - "$SELF" "$HISTORY_DIR/$SESSION.md" "$SESSION" "$EXPECTED_HEAD" <<'PY'
import pathlib
import sys
from datetime import datetime, timezone

script = pathlib.Path(sys.argv[1]).read_text()
target = pathlib.Path(sys.argv[2])
session = sys.argv[3]
baseline = sys.argv[4]

content = f"""# {session}

- Session: `{session}`
- Thời điểm ghi: `{datetime.now(timezone.utc).isoformat()}`
- Mục tiêu: Thu gọn Home; đưa thumbnail và thao tác bỏ chọn ảnh lên gần khu vực chọn ảnh trong Build Source.
- Phạm vi: Home compact + Build Source image preview.
- Trạng thái: `GENERATED`
- Baseline cloud: `th3h3m0i-del/ten-reepo`, branch `main`, commit `{baseline}`.
- File dự kiến chạm:
  - `ctrlui/app/src/main/java/dev/bosz/ctrlui/features/shell/AppShellScreen.kt`
  - `ctrlui/app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt`
  - `ctrlui/Progress.md`
- History script: `{session}.sh`
- Backup: Không tạo; source được yêu cầu ở trạng thái Git sạch trước khi chạy.
- Temp/log: `~/None/tmp/ctrlui/{session}/`

## Nguyên văn khối lệnh

~~~bash
{script.rstrip()}
~~~
"""
tmp = target.with_name(target.name + ".tmp")
tmp.write_text(content)
tmp.replace(target)
PY

printf 'SETUP | HISTORY=%s\n' "$SESSION"

# ==================== MUTATE ====================
python3 - "$SOURCE_ROOT" <<'PY'
import os
import pathlib
import sys
import tempfile

root = pathlib.Path(sys.argv[1])

def atomic_write(path, content):
    path = root / path
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(
        prefix="." + path.name + ".",
        suffix=".tmp",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w") as stream:
            stream.write(content)
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(tmp_name, path)
    except BaseException:
        try:
            os.unlink(tmp_name)
        except FileNotFoundError:
            pass
        raise

def replace_exact(text, old, new, expected, label):
    count = text.count(old)
    if count != expected:
        raise RuntimeError(
            f"{label}: expected {expected} matches, found {count}"
        )
    return text.replace(old, new)

# ----- Home compact -----
home_path = pathlib.Path(
    "app/src/main/java/dev/bosz/ctrlui/features/shell/AppShellScreen.kt"
)
home = (root / home_path).read_text()

home = replace_exact(
    home,
    ".padding(horizontal = 20.dp, vertical = 18.dp)",
    ".padding(horizontal = 20.dp, vertical = 12.dp)",
    1,
    "home outer padding"
)
home = replace_exact(
    home,
    "Spacer(Modifier.height(34.dp))",
    "Spacer(Modifier.height(16.dp))",
    1,
    "home header gap"
)
home = replace_exact(
    home,
    "Spacer(Modifier.height(24.dp))",
    "Spacer(Modifier.height(14.dp))",
    1,
    "home hero gap"
)
home = replace_exact(
    home,
    "Spacer(Modifier.height(13.dp))",
    "Spacer(Modifier.height(8.dp))",
    2,
    "home card gaps"
)
home = replace_exact(
    home,
    "Spacer(Modifier.height(22.dp))",
    "Spacer(Modifier.height(12.dp))",
    1,
    "home live gap"
)
home = replace_exact(
    home,
    "Spacer(Modifier.height(18.dp))",
    "Spacer(Modifier.height(10.dp))",
    1,
    "home bottom gap"
)
home = replace_exact(
    home,
    "primary = true,\n                onClick",
    "primary = true,\n                compact = true,\n                onClick",
    1,
    "home primary compact"
)
for eyebrow in ("QUY TRÌNH", "LƯU TRỮ", "KIỂM THỬ", "ĐIỀU KHIỂN TRỰC TIẾP"):
    home = replace_exact(
        home,
        f'eyebrow = "{eyebrow}",',
        f'eyebrow = "{eyebrow}",\n                    compact = true,',
        1,
        f"home compact {eyebrow}"
    )

atomic_write(home_path, home)

# ----- Build Source thumbnail + clear action -----
build_path = pathlib.Path(
    "app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
)
build = (root / build_path).read_text()

imports = """import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.size
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.platform.LocalContext
import androidx.compose.runtime.produceState
import java.io.IOException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
"""

build = replace_exact(
    build,
    "package dev.bosz.ctrlui.features.build\n",
    "package dev.bosz.ctrlui.features.build\n\n" + imports,
    1,
    "Build Source imports"
)

image_card_anchor = """                SourceCard(
                    title = "Ảnh chụp màn hình",
                    description = "Chọn một ảnh từ trình chọn ảnh hệ thống.",
                    actionLabel = "Chọn ảnh",
                    onClick = onChooseImage
                )

                Spacer(Modifier.height(10.dp))
"""

image_card_replacement = """                SourceCard(
                    title = "Ảnh chụp màn hình",
                    description = "Chọn một ảnh từ trình chọn ảnh hệ thống.",
                    actionLabel = "Chọn ảnh",
                    onClick = onChooseImage
                )

                when (val selection = state.selection) {
                    is BuildSourceSelection.Image -> {
                        Spacer(Modifier.height(8.dp))
                        SelectedImagePreview(
                            uri = selection.uri,
                            mimeType = selection.mimeType,
                            onClearSelection = onClearSelection
                        )
                    }
                    else -> Unit
                }

                Spacer(Modifier.height(10.dp))
"""

build = replace_exact(
    build,
    image_card_anchor,
    image_card_replacement,
    1,
    "insert selected image preview"
)

old_selection_block = """                state.selection?.let { selection ->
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

"""
build = replace_exact(
    build,
    old_selection_block,
    """                if (state.selection is BuildSourceSelection.Template) {
                    Spacer(Modifier.height(10.dp))
                    InfoCard(
                        "Đã chọn mẫu · " +
                            state.selection.option.displayName
                    )
                    TextButton(onClick = onClearSelection) {
                        Text("Bỏ chọn mẫu")
                    }
                }

""",
    1,
    "replace old selection block"
)

preview_function = """
@Composable
private fun SelectedImagePreview(
    uri: String,
    mimeType: String,
    onClearSelection: () -> Unit
) {
    val context = LocalContext.current
    val resolver = context.contentResolver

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

"""

build = build.rstrip() + "\n\n" + preview_function
atomic_write(build_path, build)

# ----- Progress -----
progress_path = pathlib.Path("Progress.md")
progress = (root / progress_path).read_text()

start = progress.index("## Đang làm")
end = progress.index("## Tiếp theo", start)

new_doing = """## Đang làm

- Home compact: thu gọn khoảng cách và thẻ chức năng để giảm cuộn không cần thiết.
- Build Source: hiển thị thumbnail ảnh đã chọn và thao tác bỏ chọn ngay dưới khu vực chọn ảnh.
- Sau khi source thay đổi: chạy Debug Build, Unit Test, cài và mở ứng dụng để kiểm tra runtime.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa được duyệt/triển khai.
- Bước chuẩn bị hiện chỉ là UI/điều hướng; chưa có xử lý phân tích thực tế.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.

"""
progress = progress[:start] + new_doing + progress[end:]

progress = replace_exact(
    progress,
    "1. Hoàn tất UI smoke test trên thiết bị: kiểm tra hiển thị, điều hướng và thao tác cuộn tại Build Source, Live Type Selection, Feature Placeholder.",
    "1. Kiểm tra trực quan Home compact và thumbnail Build Source; sau đó hoàn tất UI smoke test tại các màn hình liên quan.",
    1,
    "Progress next step"
)

atomic_write(progress_path, progress)

print("MUTATE | AppShellScreen.kt=UPDATED")
print("MUTATE | BuildSourceScreen.kt=UPDATED")
print("MUTATE | Progress.md=UPDATED")
PY

# ==================== REPORT ====================
BUILD_LOG="$LOG_DIR/build-debug.log"
TEST_LOG="$LOG_DIR/unit-test.log"
INSTALL_LOG="$LOG_DIR/install.log"
LAUNCH_LOG="$LOG_DIR/launch.log"

BUILD_RC=1
TEST_RC=1
INSTALL_RC=125
LAUNCH_RC=125

set +e
bash "$SOURCE_ROOT/ctrlui-build.sh" debug >"$BUILD_LOG" 2>&1
BUILD_RC=$?

if [[ "$BUILD_RC" -eq 0 ]]; then
    bash "$SOURCE_ROOT/ctrlui-build.sh" test >"$TEST_LOG" 2>&1
    TEST_RC=$?
else
    TEST_RC=125
fi

APK="$SOURCE_ROOT/app/build/outputs/apk/debug/app-debug.apk"

if [[ "$BUILD_RC" -eq 0 && "$TEST_RC" -eq 0 && -s "$APK" ]]; then
    adb -s "$DEVICE" install -r "$APK" >"$INSTALL_LOG" 2>&1
    INSTALL_RC=$?
else
    INSTALL_RC=125
fi

if [[ "$INSTALL_RC" -eq 0 ]]; then
    adb -s "$DEVICE" shell am force-stop dev.bosz.ctrlui
    adb -s "$DEVICE" shell am start -n dev.bosz.ctrlui/.app.MainActivity \
        >"$LAUNCH_LOG" 2>&1
    LAUNCH_RC=$?
fi
set -e

printf '\n========== CTRLUI REPORT ==========\n'
printf 'SESSION=%s\n' "$SESSION"
printf 'CLOUD_BASELINE=%s\n' "$EXPECTED_HEAD"
printf 'BUILD_DEBUG_EXIT=%s\n' "$BUILD_RC"
printf 'UNIT_TEST_EXIT=%s\n' "$TEST_RC"
printf 'ADB_INSTALL_EXIT=%s\n' "$INSTALL_RC"
printf 'APP_LAUNCH_EXIT=%s\n' "$LAUNCH_RC"

printf '\nFILES_TOUCHED:\n'
printf '%s\n' \
    "ctrlui/app/src/main/java/dev/bosz/ctrlui/features/shell/AppShellScreen.kt" \
    "ctrlui/app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt" \
    "ctrlui/Progress.md" \
    "ctrlui/artifacts/command-history/$SESSION.md" \
    "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nBACKUP=NONE (Git baseline clean before mutation)\n'

printf '\nHASHES:\n'
sha256sum \
    "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/shell/AppShellScreen.kt" \
    "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt" \
    "$SOURCE_ROOT/Progress.md" \
    "$HISTORY_DIR/$SESSION.md" \
    "$HISTORY_DIR/$SESSION.sh"

printf '\nLOGS:\n'
find "$LOG_DIR" -maxdepth 1 -type f -print | sort

printf '\nGIT_STATUS:\n'
git -C "$GIT_ROOT" status -s

printf '\nGIT_DIFF_STAT:\n'
git -C "$GIT_ROOT" diff HEAD --stat

if [[ "$BUILD_RC" -eq 0 && "$TEST_RC" -eq 0 &&
      "$INSTALL_RC" -eq 0 && "$LAUNCH_RC" -eq 0 ]]; then
    printf '\nREPORT_RESULT=PASS_BUILD_TEST_INSTALL_LAUNCH\n'
else
    printf '\nREPORT_RESULT=FAIL_OR_SKIPPED_STAGE\n'
fi
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
~~~
