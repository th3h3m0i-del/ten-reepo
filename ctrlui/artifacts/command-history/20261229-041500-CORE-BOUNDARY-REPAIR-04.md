# CtrlUi Command History — CORE-BOUNDARY-REPAIR-04

- Session: 20261229-041500-CORE-BOUNDARY-REPAIR-04
- Time: 2026-12-29 07:20:20 +0700
- Cloud baseline: 5241f4304d3f9f46bb58bae9ac36770f94cf18e6
- Objective: repair App Composition Root compile classpath.
- Change: add direct :core:common and :core:model dependencies to :app.
- Regression: PASS (exit 0)
- Backup: none; changed files are Git-tracked.
- Temp/log: /data/data/com.termux/files/home/None/tmp/ctrlui/20261229-041500-CORE-BOUNDARY-REPAIR-04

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
SESSION="20261229-041500-CORE-BOUNDARY-REPAIR-04"
CLOUD_BASELINE="5241f4304d3f9f46bb58bae9ac36770f94cf18e6"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

APP_GRADLE="$SOURCE_ROOT/app/build.gradle.kts"
PROGRESS="$SOURCE_ROOT/Progress.md"

for tool in realpath git date mkdir chmod cp mktemp mv sha256sum python3 bash tee; do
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

python3 - "$APP_GRADLE" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
content = path.read_text(encoding="utf-8")

old = '''dependencies {
    implementation(project(":core:contracts"))
    implementation(project(":core:application"))'''

new = '''dependencies {
    implementation(project(":core:common"))
    implementation(project(":core:model"))
    implementation(project(":core:contracts"))
    implementation(project(":core:application"))'''

if old not in content:
    raise RuntimeError("App dependency anchor mismatch; no Gradle mutation applied")

fd, tmp = tempfile.mkstemp(
    prefix=f".{path.name}.",
    suffix=".tmp",
    dir=str(path.parent)
)
try:
    with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
        stream.write(content.replace(old, new, 1))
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

print("MUTATE | APP_DIRECT_CORE_DEPENDENCIES=UPDATED")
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
) 2>&1 | tee "$RUN_DIR/regression.log"
BUILD_RC=${PIPESTATUS[0]}
set -e

if [ "$BUILD_RC" -eq 0 ]; then
    BUILD_STATUS="PASS"
else
    BUILD_STATUS="FAIL"
fi

python3 - "$PROGRESS" "$BUILD_STATUS" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
status = sys.argv[2]
content = path.read_text(encoding="utf-8")

old_status = "- Unit Test và Regression Build/Unit Test chưa có runtime evidence."
if old_status not in content:
    raise RuntimeError("Progress current regression status anchor mismatch")

if status == "PASS":
    new_status = "- Regression Build/Unit Test: PASS; Core, Application, Features Build, Platform Android và App đã chạy qua."
else:
    new_status = "- Regression Build/Unit Test: FAIL tại lần chạy mới; xem runtime evidence và log tương ứng để xử lý tiếp."

content = content.replace(old_status, new_status, 1)

old_next = "1. Chạy Regression Build/Unit Test cho Core, Application, Features Build, Platform Android và App."
if old_next not in content:
    raise RuntimeError("Progress next-step anchor mismatch")

if status == "PASS":
    new_next = "1. Rà soát kết quả regression và chốt Core Boundary Refactor; chưa triển khai data:local."
else:
    new_next = "1. Chẩn đoán lỗi regression mới nhất từ Gradle log và sửa đúng dependency/source gây lỗi."
content = content.replace(old_next, new_next, 1)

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

print(f"MUTATE | PROGRESS_REGRESSION_STATUS={status}")
PY

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — CORE-BOUNDARY-REPAIR-04\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf -- '- Cloud baseline: %s\n' "$CLOUD_BASELINE"
    printf '%s\n' '- Objective: repair App Composition Root compile classpath.'
    printf '%s\n' '- Change: add direct :core:common and :core:model dependencies to :app.'
    printf -- '- Regression: %s (exit %s)\n' "$BUILD_STATUS" "$BUILD_RC"
    printf '%s\n' '- Backup: none; changed files are Git-tracked.'
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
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
sha256sum "$APP_GRADLE" "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH" "$RUN_DIR/regression.log"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | DIFF_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | REGRESSION_LOG=%s\n' "$RUN_DIR/regression.log"
printf 'REPORT | NEXT=%s\n' "$([ "$BUILD_RC" -eq 0 ] && echo REVIEW_RESULT || echo SEND_FULL_RUNTIME_OUTPUT)"

exit "$BUILD_RC"
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"

```
