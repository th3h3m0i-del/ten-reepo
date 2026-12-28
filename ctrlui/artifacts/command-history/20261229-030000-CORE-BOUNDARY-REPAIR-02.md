# CtrlUi Command History — CORE-BOUNDARY-REPAIR-02

- Session: 20261229-030000-CORE-BOUNDARY-REPAIR-02
- Time: 2026-12-29 01:03:13 +0700
- Cloud baseline: 435513f7757cbde1a939edc59ddff5bb5120c7e7
- Objective: correct Android RowScope weight import and remove Core Model leakage across Application boundary.
- Changes: remove invalid weight import; introduce TemplateSummary DTO; map canonical Template in Application; update UseCase test.
- Regression: fresh Core, Application, Feature Build, Platform Android compile and App unit tests.
- Build result: FAIL (exit 1)
- Backup: none; all changed source files are Git-tracked.
- Temp: /data/data/com.termux/files/home/None/tmp/ctrlui/20261229-030000-CORE-BOUNDARY-REPAIR-02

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
SESSION="20261229-030000-CORE-BOUNDARY-REPAIR-02"
CLOUD_BASELINE="435513f7757cbde1a939edc59ddff5bb5120c7e7"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

PREVIEW="$SOURCE_ROOT/platform/android/src/main/java/dev/bosz/ctrlui/platform/android/media/AndroidSelectedImagePreview.kt"
USE_CASE="$SOURCE_ROOT/core/application/src/main/java/dev/bosz/ctrlui/core/application/build/LoadTemplatesUseCase.kt"
TEST="$SOURCE_ROOT/core/application/src/test/java/dev/bosz/ctrlui/core/application/build/LoadTemplatesUseCaseTest.kt"

for tool in realpath git date mkdir chmod cp mktemp mv sha256sum python3 bash; do
    command -v "$tool" >/dev/null 2>&1 || exit 2
done

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
mkdir -p "$HISTORY_DIR" "$RUN_DIR"
chmod 700 "$RUN_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"

HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp "${BASH_SOURCE[0]}" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

python3 - "$PREVIEW" "$USE_CASE" "$TEST" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

def atomic_write(path: Path, content: str):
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
        os.chmod(tmp, path.stat().st_mode & 0o777)
        os.replace(tmp, path)
    except Exception:
        try:
            os.unlink(tmp)
        except FileNotFoundError:
            pass
        raise

preview, use_case, test = map(Path, sys.argv[1:])

# Platform: weight is provided by the RowScope receiver.
content = preview.read_text(encoding="utf-8")
wrong_import = "import androidx.compose.foundation.layout.weight\n"
if wrong_import in content:
    atomic_write(preview, content.replace(wrong_import, "", 1))
    print("MUTATE | PLATFORM_WEIGHT_IMPORT=REMOVED")
else:
    print("MUTATE | PLATFORM_WEIGHT_IMPORT=ABSENT")

# Application boundary: expose a stable DTO, not Core Model entities.
content = use_case.read_text(encoding="utf-8")
old = """import dev.bosz.ctrlui.core.model.Template

sealed interface LoadTemplatesResult {
    data class Available(val templates: List<Template>) : LoadTemplatesResult
"""
new = """import dev.bosz.ctrlui.core.model.Template

data class TemplateSummary(
    val id: String,
    val name: String
)

sealed interface LoadTemplatesResult {
    data class Available(val templates: List<TemplateSummary>) : LoadTemplatesResult
"""
if old not in content:
    raise RuntimeError("UseCase result declaration anchor mismatch")
content = content.replace(old, new, 1)

old = """            is AppResult.Success ->
                LoadTemplatesResult.Available(result.value)
"""
new = """            is AppResult.Success ->
                LoadTemplatesResult.Available(
                    result.value.map { template ->
                        TemplateSummary(
                            id = template.id.value,
                            name = template.name
                        )
                    }
                )
"""
if old not in content:
    raise RuntimeError("UseCase success mapping anchor mismatch")
atomic_write(use_case, content)
print("MUTATE | APPLICATION_TEMPLATE_DTO=UPDATED")

# Application test: assert the public DTO, while repository still returns canonical Models.
content = test.read_text(encoding="utf-8")
old = """        val expected = listOf(
            Template(
                id = TemplateId("template-1"),
                name = "Mẫu đăng nhập"
            )
        )
        val repository = TemplateRepository {
            AppResult.Success(expected)
        }
"""
new = """        val canonicalTemplates = listOf(
            Template(
                id = TemplateId("template-1"),
                name = "Mẫu đăng nhập"
            )
        )
        val expected = listOf(
            TemplateSummary(
                id = "template-1",
                name = "Mẫu đăng nhập"
            )
        )
        val repository = TemplateRepository {
            AppResult.Success(canonicalTemplates)
        }
"""
if old not in content:
    raise RuntimeError("Application test fixture anchor mismatch")
content = content.replace(old, new, 1)
atomic_write(test, content)
print("MUTATE | APPLICATION_DTO_TEST=UPDATED")
PY

printf 'MUTATE | REGRESSION=START\n'
set +e
(
    cd "$SOURCE_ROOT"
    bash "$BUILD_SCRIPT" --fresh test -- \
        :core:common:test \
        :core:model:test \
        :core:domain:test \
        :core:application:test \
        :features:build:testDebugUnitTest \
        :platform:android:compileDebugKotlin
)
BUILD_RC=$?
set -e

if [ "$BUILD_RC" -eq 0 ]; then
    BUILD_STATUS="PASS"
else
    BUILD_STATUS="FAIL"
fi

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — CORE-BOUNDARY-REPAIR-02\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf -- '- Cloud baseline: %s\n' "$CLOUD_BASELINE"
    printf '%s\n' '- Objective: correct Android RowScope weight import and remove Core Model leakage across Application boundary.'
    printf '%s\n' '- Changes: remove invalid weight import; introduce TemplateSummary DTO; map canonical Template in Application; update UseCase test.'
    printf '%s\n' '- Regression: fresh Core, Application, Feature Build, Platform Android compile and App unit tests.'
    printf -- '- Build result: %s (exit %s)\n' "$BUILD_STATUS" "$BUILD_RC"
    printf '%s\n' '- Backup: none; all changed source files are Git-tracked.'
    printf -- '- Temp: %s\n' "$RUN_DIR"
    printf '\n%s\n' '## Exact command'
    printf '%s\n' '```bash'
    cat "$HISTORY_SH"
    printf '\n%s\n' '```'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

# ==================== REPORT ====================
printf '\nREPORT | SETUP=PASS\n'
printf 'REPORT | MUTATE=COMPLETED\n'
printf 'REPORT | REGRESSION=%s\n' "$BUILD_STATUS"
printf 'REPORT | BUILD_EXIT=%s\n' "$BUILD_RC"

printf '\nREPORT | TOUCHED_FILES\n'
git -C "$GIT_ROOT" status --short

printf '\nREPORT | HISTORY_FILES\n'
printf '%s\n' \
    "ctrlui/artifacts/command-history/$SESSION.md" \
    "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | BACKUP=NONE_GIT_TRACKED_SOURCE\n'

printf '\nREPORT | HASHES\n'
sha256sum "$PREVIEW" "$USE_CASE" "$TEST" "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | DIFF_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | NEXT=SEND_FULL_RUNTIME_OUTPUT\n'
exit "$BUILD_RC"
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"

```
