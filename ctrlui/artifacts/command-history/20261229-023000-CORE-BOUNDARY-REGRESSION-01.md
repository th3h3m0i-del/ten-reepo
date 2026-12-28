# CtrlUi Command History — CORE-BOUNDARY-REGRESSION

- Session: 20261229-023000-CORE-BOUNDARY-REGRESSION-01
- Time: 2026-12-29 01:01:23 +0700
- Cloud baseline: 70dc2fd1aae13403a2e609e1e572fb7327492bee
- Objective: repair the missing Compose weight import and run fresh regression tests.
- Scope: Android preview import; Core Common/Model/Domain/Application tests; Features Build tests; App unit tests.
- Build runner: ctrlui/ctrlui-build.sh --fresh test.
- Build result: FAIL (exit 1)
- Backup: none; source file is Git-tracked.
- Temp: /data/data/com.termux/files/home/None/tmp/ctrlui/20261229-023000-CORE-BOUNDARY-REGRESSION-01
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
SESSION="20261229-023000-CORE-BOUNDARY-REGRESSION-01"
CLOUD_BASELINE="70dc2fd1aae13403a2e609e1e572fb7327492bee"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
TARGET="$SOURCE_ROOT/platform/android/src/main/java/dev/bosz/ctrlui/platform/android/media/AndroidSelectedImagePreview.kt"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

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
printf 'SETUP | BUILD_SCRIPT=%s\n' "$BUILD_SCRIPT"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"

HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp "${BASH_SOURCE[0]}" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

python3 - "$TARGET" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
content = path.read_text(encoding="utf-8")
anchor = "import androidx.compose.foundation.layout.size\n"
addition = "import androidx.compose.foundation.layout.weight\n"

if addition not in content:
    if content.count(anchor) != 1:
        raise RuntimeError("Preview import anchor mismatch")
    updated = content.replace(anchor, anchor + addition, 1)

    fd, tmp = tempfile.mkstemp(
        prefix=f".{path.name}.",
        suffix=".tmp",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(updated)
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

    print("MUTATE | PREVIEW_WEIGHT_IMPORT=ADDED")
else:
    print("MUTATE | PREVIEW_WEIGHT_IMPORT=ALREADY_PRESENT")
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
        :features:build:testDebugUnitTest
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
    printf '# CtrlUi Command History — CORE-BOUNDARY-REGRESSION\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf -- '- Cloud baseline: %s\n' "$CLOUD_BASELINE"
    printf '%s\n' '- Objective: repair the missing Compose weight import and run fresh regression tests.'
    printf '%s\n' '- Scope: Android preview import; Core Common/Model/Domain/Application tests; Features Build tests; App unit tests.'
    printf '%s\n' '- Build runner: ctrlui/ctrlui-build.sh --fresh test.'
    printf -- '- Build result: %s (exit %s)\n' "$BUILD_STATUS" "$BUILD_RC"
    printf '%s\n' '- Backup: none; source file is Git-tracked.'
    printf -- '- Temp: %s\n' "$RUN_DIR"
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
sha256sum "$TARGET" "$HISTORY_MD" "$HISTORY_SH"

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
