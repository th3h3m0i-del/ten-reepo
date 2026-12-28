# CtrlUi Command History — CORE-BOUNDARY-REPAIR-03

- Session: 20261229-033000-CORE-BOUNDARY-REPAIR-03
- Time: 2026-12-29 01:05:21 +0700
- Cloud baseline: 9dc969d02b7ca4fe437e1bb673c88cb795892a38
- Objective: complete Application DTO projection and update Feature DTO consumption.
- Changes: map Template to TemplateSummary in Application; consume String ID in Feature; rename projection test.
- Regression: fresh Core, Application, Feature Build, Platform Android compile and App unit tests.
- Build result: FAIL (exit 1)
- Backup: none; all changed source files are Git-tracked.
- Temp: /data/data/com.termux/files/home/None/tmp/ctrlui/20261229-033000-CORE-BOUNDARY-REPAIR-03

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
SESSION="20261229-033000-CORE-BOUNDARY-REPAIR-03"
CLOUD_BASELINE="9dc969d02b7ca4fe437e1bb673c88cb795892a38"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

USE_CASE="$SOURCE_ROOT/core/application/src/main/java/dev/bosz/ctrlui/core/application/build/LoadTemplatesUseCase.kt"
FEATURE="$SOURCE_ROOT/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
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

python3 - "$USE_CASE" "$FEATURE" "$TEST" <<'PY'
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

use_case, feature, test = map(Path, sys.argv[1:])

# Application: explicitly map canonical Model to boundary DTO.
content = use_case.read_text(encoding="utf-8")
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
    raise RuntimeError("UseCase Success mapping anchor mismatch")
atomic_write(use_case, content.replace(old, new, 1))
print("MUTATE | APPLICATION_MODEL_TO_DTO_MAPPING=UPDATED")

# Feature: consume DTO String ID, not Model typed ID.
content = feature.read_text(encoding="utf-8")
old = "TemplateOption(it.id.value, it.name)"
new = "TemplateOption(it.id, it.name)"
if old not in content:
    raise RuntimeError("Feature TemplateOption mapping anchor mismatch")
atomic_write(feature, content.replace(old, new, 1))
print("MUTATE | FEATURE_DTO_CONSUMPTION=UPDATED")

# Test: verify the DTO projection from canonical Model values.
content = test.read_text(encoding="utf-8")
old = "fun returnsCanonicalTemplatesFromRepository()"
new = "fun mapsCanonicalTemplatesToApplicationSummaries()"
if old not in content:
    raise RuntimeError("Application test name anchor mismatch")
atomic_write(test, content.replace(old, new, 1))
print("MUTATE | APPLICATION_TEST_NAME=UPDATED")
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
    printf '# CtrlUi Command History — CORE-BOUNDARY-REPAIR-03\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf -- '- Cloud baseline: %s\n' "$CLOUD_BASELINE"
    printf '%s\n' '- Objective: complete Application DTO projection and update Feature DTO consumption.'
    printf '%s\n' '- Changes: map Template to TemplateSummary in Application; consume String ID in Feature; rename projection test.'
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
sha256sum "$USE_CASE" "$FEATURE" "$TEST" "$HISTORY_MD" "$HISTORY_SH"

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
