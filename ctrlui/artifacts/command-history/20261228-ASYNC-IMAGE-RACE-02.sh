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
SESSION="20261228-ASYNC-IMAGE-RACE-02"
EXPECTED_HEAD="961eb87400404c4862b0e3288c89ed6c33e4a9fd"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

STATE="$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceState.kt"
SCREEN="$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
TEST="$SOURCE_ROOT/app/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt"
PROGRESS="$SOURCE_ROOT/Progress.md"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"

for TOOL in realpath git date mkdir chmod mktemp cp mv sha256sum python3 bash; do
    command -v "$TOOL" >/dev/null 2>&1 || {
        printf 'SETUP_FAIL | MISSING_TOOL=%s\n' "$TOOL"
        exit 2
    }
done

[[ "$(git -C "$GIT_ROOT" branch --show-current)" == "main" ]] || {
    printf 'SETUP_FAIL | BRANCH_NOT_MAIN\n'
    exit 2
}

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
[[ "$LOCAL_HEAD" == "$EXPECTED_HEAD" ]] || {
    printf 'SETUP_FAIL | BASELINE_MISMATCH\nEXPECTED=%s\nACTUAL=%s\n' "$EXPECTED_HEAD" "$LOCAL_HEAD"
    exit 2
}

[[ -z "$(git -C "$GIT_ROOT" status --porcelain)" ]] || {
    printf 'SETUP_FAIL | WORKTREE_NOT_CLEAN\n'
    git -C "$GIT_ROOT" status -s
    exit 2
}

for FILE in "$STATE" "$SCREEN" "$TEST" "$PROGRESS" "$BUILD_SCRIPT"; do
    [[ -f "$FILE" ]] || {
        printf 'SETUP_FAIL | FILE_MISSING=%s\n' "$FILE"
        exit 2
    }
done

mkdir -p "$RUN_DIR" "$HISTORY_DIR"
chmod 700 "$RUN_DIR"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
BUILD_LOG="$RUN_DIR/build.log"
TEST_LOG="$RUN_DIR/test.log"

[[ ! -e "$HISTORY_MD" && ! -e "$HISTORY_SH" ]] || {
    printf 'SETUP_FAIL | HISTORY_COLLISION\n'
    exit 2
}

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | BASELINE=%s\n' "$LOCAL_HEAD"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "${BASH_SOURCE[0]}" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
printf '# %s\n\n- Objective: Prevent stale asynchronous image validation from overwriting newer selections.\n- Cloud baseline: %s\n- Source: BuildSourceState.kt, BuildSourceScreen.kt, BuildSourceReducerTest.kt\n- Backup: none; tracked files protected by clean Git baseline.\n- Temp/log: %s\n- Status: GENERATED\n' "$SESSION" "$EXPECTED_HEAD" "$RUN_DIR" > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

python3 - "$SOURCE_ROOT" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

root = Path(sys.argv[1])

state_path = root / "app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceState.kt"
screen_path = root / "app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
test_path = root / "app/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt"

state = state_path.read_text()
screen = screen_path.read_text()
tests = test_path.read_text()

def replace_once(source, old, new, label):
    count = source.count(old)
    if count != 1:
        raise SystemExit("PATCH_ANCHOR_MISMATCH: " + label + " count=" + str(count))
    return source.replace(old, new, 1)

state = replace_once(
    state,
    "    val isValidatingImage: Boolean = false,\n    val templateLoadState:",
    "    val isValidatingImage: Boolean = false,\n    val activeImageValidationId: String? = null,\n    val templateLoadState:",
    "state validation field"
)

state = replace_once(
    state,
    "    data class ImagePicked(val uri: String) : BuildSourceEvent\n"
    "    data class ImageValidated(val uri: String, val mimeType: String) : BuildSourceEvent\n"
    "    data class ImageRejected(val message: String) : BuildSourceEvent",
    "    data class ImagePicked(val requestId: String, val uri: String) : BuildSourceEvent\n"
    "    data class ImageValidated(val requestId: String, val uri: String, val mimeType: String) : BuildSourceEvent\n"
    "    data class ImageRejected(val requestId: String, val message: String) : BuildSourceEvent",
    "state image event declarations"
)

state = replace_once(
    state,
    """    is BuildSourceEvent.ImagePicked -> state.copy(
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
    )""",
    """    is BuildSourceEvent.ImagePicked -> state.copy(
        isImagePickerOpen = false,
        isValidatingImage = true,
        activeImageValidationId = event.requestId,
        errorMessage = null,
        isPreparing = false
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
            isPreparing = false
        )

    is BuildSourceEvent.ImageRejected ->
        if (state.activeImageValidationId != event.requestId) state
        else state.copy(
            isImagePickerOpen = false,
            isValidatingImage = false,
            activeImageValidationId = null,
            errorMessage = event.message
        )""",
    "state reducer validation handling"
)

state = replace_once(
    state,
    """        isValidatingImage = false,
        isImagePickerOpen = false,
        errorMessage = null,
        isPreparing = false
    )

    BuildSourceEvent.SelectionCleared -> state.copy(
        selection = null,
        errorMessage = null,
        isPreparing = false
    )""",
    """        isValidatingImage = false,
        activeImageValidationId = null,
        isImagePickerOpen = false,
        errorMessage = null,
        isPreparing = false
    )

    BuildSourceEvent.SelectionCleared -> state.copy(
        selection = null,
        isValidatingImage = false,
        activeImageValidationId = null,
        errorMessage = null,
        isPreparing = false
    )""",
    "state invalidation on template and clear"
)

screen = replace_once(
    screen,
    "import kotlinx.coroutines.launch\n",
    "import kotlinx.coroutines.launch\nimport java.util.UUID\n",
    "screen UUID import"
)

screen = replace_once(
    screen,
    """                dispatch(BuildSourceEvent.ImagePicked(uri))
                scope.launch {
                    when (val result = imageInputValidator.validate(uri)) {
                        is ImageInputValidationResult.Valid ->
                            dispatch(BuildSourceEvent.ImageValidated(uri, result.mimeType))
                        is ImageInputValidationResult.Invalid ->
                            dispatch(BuildSourceEvent.ImageRejected(result.reason))
                    }
                }""",
    """                val requestId = UUID.randomUUID().toString()
                dispatch(BuildSourceEvent.ImagePicked(requestId, uri))
                scope.launch {
                    when (val result = imageInputValidator.validate(uri)) {
                        is ImageInputValidationResult.Valid ->
                            dispatch(BuildSourceEvent.ImageValidated(requestId, uri, result.mimeType))
                        is ImageInputValidationResult.Invalid ->
                            dispatch(BuildSourceEvent.ImageRejected(requestId, result.reason))
                    }
                }""",
    "screen request correlation"
)

tests = replace_once(
    tests,
    'BuildSourceEvent.ImagePicked("content://images/broken")',
    'BuildSourceEvent.ImagePicked("request-broken", "content://images/broken")',
    "test broken image picked"
)
tests = replace_once(
    tests,
    'BuildSourceEvent.ImageRejected("Không đọc được ảnh.")',
    'BuildSourceEvent.ImageRejected("request-broken", "Không đọc được ảnh.")',
    "test broken image rejected"
)
tests = replace_once(
    tests,
    'BuildSourceEvent.ImagePicked("content://images/one")',
    'BuildSourceEvent.ImagePicked("request-one", "content://images/one")',
    "test image picked"
)
tests = replace_once(
    tests,
    'BuildSourceEvent.ImageValidated("content://images/one", "image/jpeg")',
    'BuildSourceEvent.ImageValidated("request-one", "content://images/one", "image/jpeg")',
    "test image validated"
)

if "fun staleImageValidationCannotReplaceTemplateSelection()" in tests:
    raise SystemExit("TESTS_ALREADY_PATCHED")

addition = """
    @Test
    fun staleImageValidationCannotReplaceTemplateSelection() {
        val option = TemplateOption("template-1", "Mẫu đăng nhập")
        val pending = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ImagePicked("old", "content://images/old")
        )
        val template = reduceBuildSourceState(
            pending,
            BuildSourceEvent.TemplateSelected(option)
        )
        val stale = reduceBuildSourceState(
            template,
            BuildSourceEvent.ImageValidated("old", "content://images/old", "image/png")
        )

        assertEquals(BuildSourceSelection.Template(option), stale.selection)
        assertFalse(stale.isValidatingImage)
    }

    @Test
    fun staleRejectionCannotCancelNewerValidation() {
        val first = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ImagePicked("first", "content://images/first")
        )
        val second = reduceBuildSourceState(
            first,
            BuildSourceEvent.ImagePicked("second", "content://images/second")
        )
        val stale = reduceBuildSourceState(
            second,
            BuildSourceEvent.ImageRejected("first", "old failure")
        )

        assertTrue(stale.isValidatingImage)
        assertEquals("second", stale.activeImageValidationId)
        assertNull(stale.errorMessage)
    }

    @Test
    fun clearingSelectionInvalidatesPendingValidation() {
        val pending = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ImagePicked("pending", "content://images/pending")
        )
        val cleared = reduceBuildSourceState(pending, BuildSourceEvent.SelectionCleared)
        val stale = reduceBuildSourceState(
            cleared,
            BuildSourceEvent.ImageValidated("pending", "content://images/pending", "image/png")
        )

        assertNull(stale.selection)
        assertFalse(stale.isValidatingImage)
        assertNull(stale.activeImageValidationId)
    }

    @Test
    fun onlyLatestImageValidationCanBecomeSelection() {
        val first = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ImagePicked("first", "content://images/first")
        )
        val second = reduceBuildSourceState(
            first,
            BuildSourceEvent.ImagePicked("second", "content://images/second")
        )
        val stale = reduceBuildSourceState(
            second,
            BuildSourceEvent.ImageValidated("first", "content://images/first", "image/png")
        )
        val latest = reduceBuildSourceState(
            stale,
            BuildSourceEvent.ImageValidated("second", "content://images/second", "image/jpeg")
        )

        assertEquals(
            BuildSourceSelection.Image("content://images/second", "image/jpeg"),
            latest.selection
        )
    }
"""

trimmed = tests.rstrip()
if not trimmed.endswith("}"):
    raise SystemExit("TEST_FILE_FINAL_BRACE_MISSING")
tests = trimmed[:-1] + addition + "}\n"

def atomic_write(path, content):
    fd, temp_name = tempfile.mkstemp(prefix="." + path.name + ".", dir=str(path.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(content)
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(temp_name, path)
    except BaseException:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise

atomic_write(state_path, state)
atomic_write(screen_path, screen)
atomic_write(test_path, tests)
print("SOURCE_PATCH=PASS")
PY

BUILD_RC=125
TEST_RC=125

set +e
bash "$BUILD_SCRIPT" debug > "$BUILD_LOG" 2>&1
BUILD_RC=$?
if [[ "$BUILD_RC" -eq 0 ]]; then
    bash "$BUILD_SCRIPT" test > "$TEST_LOG" 2>&1
    TEST_RC=$?
fi
set -e

if [[ "$BUILD_RC" -eq 0 && "$TEST_RC" -eq 0 ]]; then
    python3 - "$PROGRESS" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
text = path.read_text()
old = """## Đang làm

- Runtime test Build Source:"""
new = """## Đang làm

- Async image validation race:
  - Reducer dùng request ID để chỉ nhận kết quả của lượt kiểm tra hiện hành.
  - Chọn Template, bỏ chọn nguồn hoặc chọn ảnh mới sẽ vô hiệu hóa request cũ.
  - Regression tests bao phủ kết quả cũ đến muộn, request mới và thao tác hủy.
  - Debug Build và Unit Test: PASS; chờ runtime regression test.
- Runtime test Build Source:"""
if text.count(old) != 1:
    raise SystemExit("PROGRESS_ANCHOR_MISMATCH")
updated = text.replace(old, new, 1)
fd, temp_name = tempfile.mkstemp(prefix=".Progress.md.", dir=str(path.parent))
try:
    with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temp_name, path)
except BaseException:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise
print("PROGRESS_UPDATE=PASS")
PY
fi

# ==================== REPORT ====================
printf '\n========== REPORT ==========\n'
printf 'SESSION=%s\n' "$SESSION"
printf 'BUILD_DEBUG_EXIT=%s\n' "$BUILD_RC"
printf 'UNIT_TEST_EXIT=%s\n' "$TEST_RC"

printf '\n===== BUILD SUMMARY =====\n'
grep -E 'STAGE_|CTRLUI_BUILD_PIPELINE=|BUILD SUCCESSFUL|BUILD FAILED|BUILD SUCCESS' "$BUILD_LOG" | tail -n 40 || true

printf '\n===== TEST SUMMARY =====\n'
grep -E 'BUILD SUCCESSFUL|BUILD FAILED|tests completed|FAILED|PASSED' "$TEST_LOG" | tail -n 40 || true

printf '\n===== FILES TOUCHED =====\n'
git -C "$GIT_ROOT" status -s

printf '\n===== BACKUP =====\n'
printf 'NONE | tracked source protected by Git baseline\n'

printf '\n===== HISTORY =====\n'
printf 'MD=%s\nSH=%s\n' "$HISTORY_MD" "$HISTORY_SH"

printf '\n===== HASHES =====\n'
sha256sum "$STATE" "$SCREEN" "$TEST" "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH"

printf '\n===== GIT DIFF STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

if [[ "$BUILD_RC" -eq 0 && "$TEST_RC" -eq 0 ]]; then
    printf '\nREPORT_RESULT=PASS_BUILD_AND_UNIT_TEST\n'
else
    printf '\nREPORT_RESULT=FAIL_OR_SKIPPED_STAGE\n'
fi
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
