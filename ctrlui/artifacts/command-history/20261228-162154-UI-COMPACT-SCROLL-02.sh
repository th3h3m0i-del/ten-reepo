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
SESSION="20261228-162154-UI-COMPACT-SCROLL-02"
CLOUD_BASELINE="a3b74b1c294b22e13c6ee9d66ca12cb4c657f47b"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

SCRIPT_SOURCE="${BASH_SOURCE[0]}"
[[ -f "$SCRIPT_SOURCE" ]] || {
    printf 'SETUP_FAIL | SCRIPT_SOURCE_NOT_FILE=%s\n' "$SCRIPT_SOURCE"
    exit 2
}
SCRIPT_SOURCE="$(realpath -e "$SCRIPT_SOURCE")"

for tool in realpath git date mkdir chmod cp mktemp mv sha256sum python3; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf 'SETUP_FAIL | MISSING_TOOL=%s\n' "$tool"
        exit 2
    }
done

[[ -f "$BUILD_SCRIPT" ]] || {
    printf 'SETUP_FAIL | BUILD_SCRIPT_MISSING\n'
    exit 2
}

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
[[ "$LOCAL_HEAD" == "$CLOUD_BASELINE" ]] || {
    printf 'SETUP_FAIL | HEAD_MISMATCH | CLOUD=%s | LOCAL=%s\n' \
        "$CLOUD_BASELINE" "$LOCAL_HEAD"
    exit 2
}

git -C "$GIT_ROOT" diff --quiet -- \
    ctrlui/app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt \
    ctrlui/app/src/main/java/dev/bosz/ctrlui/features/shell/LiveTypeSelectionScreen.kt \
    ctrlui/app/src/main/java/dev/bosz/ctrlui/features/shell/FeaturePlaceholderScreen.kt \
    ctrlui/app/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt || {
        printf 'SETUP_FAIL | TARGET_FILES_HAVE_LOCAL_DIFF\n'
        exit 2
    }

mkdir -p "$HISTORY_DIR" "$BACKUP_DIR" "$RUN_DIR"
chmod 700 "$BACKUP_DIR" "$RUN_DIR"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

[[ ! -e "$HISTORY_MD" && ! -e "$HISTORY_SH" ]] || {
    printf 'SETUP_FAIL | HISTORY_ALREADY_EXISTS\n'
    exit 2
}

BUILD_LOG="$RUN_DIR/build-debug.log"
TEST_LOG="$RUN_DIR/unit-test.log"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | BACKUP_DIR=%s\n' "$BACKUP_DIR"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — UI-COMPACT-SCROLL\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf '%s\n' '- Objective: compact layout and vertical scrolling for approved screens.'
    printf -- '- Cloud baseline: th3h3m0i-del/ten-reepo main@%s\n' "$CLOUD_BASELINE"
    printf -- '- Local HEAD: %s\n' "$LOCAL_HEAD"
    printf '%s\n' '- Continues: 20261228-162154-UI-COMPACT-SCROLL-01 (matcher failure; no source changes).'
    printf '%s\n' '- Scope: BuildSourceScreen, LiveTypeSelectionScreen, FeaturePlaceholderScreen, BuildSourceReducerTest.'
    printf '%s\n' '- Backup: none; target files were clean and Git-tracked.'
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
    printf '%s\n\n' '- Status: GENERATED'
    printf '%s\n\n' '## Exact command'
    printf '%s\n' '```bash'
    cat "$HISTORY_SH"
    printf '\n%s\n' '```'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

python3 -c '
from pathlib import Path
import os
import tempfile

root = Path(os.environ["SOURCE_ROOT"])

files = {
    "build": root / "app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt",
    "live": root / "app/src/main/java/dev/bosz/ctrlui/features/shell/LiveTypeSelectionScreen.kt",
    "placeholder": root / "app/src/main/java/dev/bosz/ctrlui/features/shell/FeaturePlaceholderScreen.kt",
    "test": root / "app/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt",
}

original = {key: path.read_text(encoding="utf-8") for key, path in files.items()}
updated = dict(original)

def replace_once(key, old, new, label):
    count = updated[key].count(old)
    if count != 1:
        raise RuntimeError(label + ": expected 1 match, got " + str(count))
    updated[key] = updated[key].replace(old, new, 1)

def add_scroll_imports(key, anchor, label):
    replace_once(
        key,
        anchor,
        "import androidx.compose.foundation.rememberScrollState\n"
        "import androidx.compose.foundation.verticalScroll\n" + anchor,
        label
    )

add_scroll_imports(
    "build",
    "import androidx.compose.foundation.layout.Arrangement\n",
    "BuildSource scroll imports"
)
add_scroll_imports(
    "live",
    "import androidx.compose.foundation.layout.Arrangement\n",
    "LiveTypeSelection scroll imports"
)
add_scroll_imports(
    "placeholder",
    "import androidx.compose.foundation.layout.Column\n",
    "FeaturePlaceholder scroll imports"
)

replace_once(
    "build",
    ".padding(innerPadding)\n                .padding(horizontal = 20.dp, vertical = 18.dp)",
    ".padding(innerPadding)\n                .verticalScroll(rememberScrollState())\n                .padding(horizontal = 20.dp, vertical = 14.dp)",
    "BuildSource scroll modifier"
)

replace_once(
    "live",
    ".fillMaxSize()\n            .padding(22.dp),",
    ".fillMaxSize()\n            .padding(22.dp)\n            .verticalScroll(rememberScrollState()),",
    "LiveTypeSelection scroll modifier"
)

replace_once(
    "placeholder",
    ".fillMaxSize()\n            .padding(22.dp)\n    )",
    ".fillMaxSize()\n            .padding(22.dp)\n            .verticalScroll(rememberScrollState())\n    )",
    "FeaturePlaceholder scroll modifier"
)

replace_once(
    "build",
    "TextButton(onClick = onBack) {\n                Text(\"← Quay lại\", color = Color(0xFFA1AAB8))\n            }\n\n            Spacer(Modifier.height(18.dp))\n\n            Text(\n                text = if (state.isPreparing)",
    "TextButton(onClick = onBack) {\n                Text(\"← Quay lại\", color = Color(0xFFA1AAB8))\n            }\n\n            Spacer(Modifier.height(12.dp))\n\n            Text(\n                text = if (state.isPreparing)",
    "BuildSource header spacing"
)

replace_once(
    "build",
    "Spacer(Modifier.height(22.dp))\n\n                SourceCard(\n                    title = \"Ảnh chụp màn hình\"",
    "Spacer(Modifier.height(16.dp))\n\n                SourceCard(\n                    title = \"Ảnh chụp màn hình\"",
    "BuildSource first card spacing"
)

replace_once(
    "build",
    "onClick = onChooseImage\n                )\n\n                Spacer(Modifier.height(12.dp))\n\n                SourceCard(\n                    title = \"Mẫu có sẵn\"",
    "onClick = onChooseImage\n                )\n\n                Spacer(Modifier.height(10.dp))\n\n                SourceCard(\n                    title = \"Mẫu có sẵn\"",
    "BuildSource card separation"
)

replace_once(
    "build",
    "Spacer(Modifier.height(18.dp))\n\n                Button(\n                    onClick = onContinue,",
    "Spacer(Modifier.height(12.dp))\n\n                Button(\n                    onClick = onContinue,",
    "BuildSource action spacing"
)

replace_once(
    "live",
    "Spacer(Modifier.height(28.dp))\n\n        Text(\n            text = \"MỞ LIVE\"",
    "Spacer(Modifier.height(18.dp))\n\n        Text(\n            text = \"MỞ LIVE\"",
    "LiveTypeSelection header spacing"
)

replace_once(
    "live",
    "Spacer(Modifier.height(24.dp))\n\n        FeatureActionCard(\n            title = \"Xây dựng Live\"",
    "Spacer(Modifier.height(16.dp))\n\n        FeatureActionCard(\n            title = \"Xây dựng Live\"",
    "LiveTypeSelection first card spacing"
)

replace_once(
    "live",
    "onClick = { onNavigate(Destination.LIVE_BUILD_SETUP) }\n        )\n\n        Spacer(Modifier.height(14.dp))",
    "onClick = { onNavigate(Destination.LIVE_BUILD_SETUP) }\n        )\n\n        Spacer(Modifier.height(10.dp))",
    "LiveTypeSelection card separation"
)

replace_once(
    "placeholder",
    "Spacer(Modifier.height(30.dp))\n\n        Text(\n            text = destination.title.uppercase()",
    "Spacer(Modifier.height(18.dp))\n\n        Text(\n            text = destination.title.uppercase()",
    "FeaturePlaceholder header spacing"
)

replace_once(
    "placeholder",
    "Spacer(Modifier.height(24.dp))\n\n        Card(\n            shape = RoundedCornerShape(18.dp)",
    "Spacer(Modifier.height(16.dp))\n\n        Card(\n            shape = RoundedCornerShape(18.dp)",
    "FeaturePlaceholder card spacing"
)

test_anchor = (
    "    @Test\n"
    "    fun invalidReplacementImagePreservesPreviouslyValidSelection() {"
)
test_body = (
    "    @Test\n"
    "    fun pickerCancellationPreservesPreviouslyValidSelection() {\n"
    "        val selected = BuildSourceSelection.Image(\n"
    "            uri = \"content://images/valid\",\n"
    "            mimeType = \"image/png\"\n"
    "        )\n"
    "        val initial = BuildSourceUiState(selection = selected)\n"
    "        val opened = reduceBuildSourceState(\n"
    "            initial,\n"
    "            BuildSourceEvent.ImagePickerOpened\n"
    "        )\n"
    "        val cancelled = reduceBuildSourceState(\n"
    "            opened,\n"
    "            BuildSourceEvent.ImagePickerCancelled\n"
    "        )\n\n"
    "        assertEquals(selected, cancelled.selection)\n"
    "        assertFalse(cancelled.isImagePickerOpen)\n"
    "        assertTrue(cancelled.canContinue)\n"
    "    }\n\n"
    + test_anchor
)
replace_once(
    "test",
    test_anchor,
    test_body,
    "Picker cancellation regression test"
)

for key, path in files.items():
    if updated[key] == original[key]:
        raise RuntimeError("No effective change for " + str(path))

for key, path in files.items():
    data = updated[key]
    fd, temp_name = tempfile.mkstemp(prefix="." + path.name + ".", suffix=".tmp", dir=str(path.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as handle:
            handle.write(data)
            handle.flush()
            os.fsync(handle.fileno())
        os.chmod(temp_name, path.stat().st_mode & 0o777)
        os.replace(temp_name, path)
    except Exception:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise
    print("MUTATE | PATCHED=" + str(path.relative_to(root)))
'

export SOURCE_ROOT

printf 'MUTATE | SOURCE_PATCH=COMPLETED\n'
printf 'MUTATE | HISTORY_MD=%s\n' "$HISTORY_MD"
printf 'MUTATE | HISTORY_SH=%s\n' "$HISTORY_SH"

# ==================== REPORT ====================
BUILD_STATUS="NOT_RUN"
TEST_STATUS="NOT_RUN"
BUILD_RC=0
TEST_RC=0

if bash "$BUILD_SCRIPT" debug > "$BUILD_LOG" 2>&1; then
    BUILD_STATUS="PASS"
else
    BUILD_RC=$?
    BUILD_STATUS="FAIL"
fi

if bash "$BUILD_SCRIPT" test > "$TEST_LOG" 2>&1; then
    TEST_STATUS="PASS"
else
    TEST_RC=$?
    TEST_STATUS="FAIL"
fi

printf '\nREPORT | SETUP=PASS\n'
printf 'REPORT | MUTATE=COMPLETED\n'
printf 'REPORT | DEBUG_BUILD=%s | EXIT=%s\n' "$BUILD_STATUS" "$BUILD_RC"
printf 'REPORT | UNIT_TEST=%s | EXIT=%s\n' "$TEST_STATUS" "$TEST_RC"

if [[ "$BUILD_STATUS" != "PASS" ]]; then
    printf '\n--- DEBUG BUILD LOG TAIL ---\n'
    tail -n 45 "$BUILD_LOG" || true
fi

if [[ "$TEST_STATUS" != "PASS" ]]; then
    printf '\n--- UNIT TEST LOG TAIL ---\n'
    tail -n 45 "$TEST_LOG" || true
fi

printf '\nREPORT | TOUCHED_FILES\n'
printf '%s\n' \
    "ctrlui/app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt" \
    "ctrlui/app/src/main/java/dev/bosz/ctrlui/features/shell/LiveTypeSelectionScreen.kt" \
    "ctrlui/app/src/main/java/dev/bosz/ctrlui/features/shell/FeaturePlaceholderScreen.kt" \
    "ctrlui/app/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt" \
    "ctrlui/artifacts/command-history/$SESSION.md" \
    "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | BACKUP=NONE_GIT_TRACKED_CLEAN_BASELINE\n'
printf '\nREPORT | HASHES\n'
sha256sum \
    "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt" \
    "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/shell/LiveTypeSelectionScreen.kt" \
    "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/shell/FeaturePlaceholderScreen.kt" \
    "$SOURCE_ROOT/app/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt" \
    "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | DIFF_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | LOGS\n'
printf 'BUILD_LOG=%s\n' "$BUILD_LOG"
printf 'TEST_LOG=%s\n' "$TEST_LOG"

if [[ "$BUILD_STATUS" != "PASS" || "$TEST_STATUS" != "PASS" ]]; then
    exit 1
fi

printf '\nREPORT | RESULT=BUILD_AND_TEST_PASS\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
