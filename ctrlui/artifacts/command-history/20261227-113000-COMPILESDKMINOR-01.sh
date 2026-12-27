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

# ==================== Setup ====================
SESSION="20261227-113000-COMPILESDKMINOR-01"
PREVIOUS="20261227-062100-ROOM3-LOG-DIAG-01"
COMPAT_SESSION="20261227-105539-COMPAT-01"
CLOUD_BASELINE="466c6b22b8444b41b12bd4e40132a3c2de8e4e51"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$1"
    exit 1
  }
}

for t in realpath git bash date mkdir chmod cp mv mktemp \
         find grep sed awk head tail stat sha256sum python3 \
         java keytool; do
  need "$t"
done

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
PROGRESS="$SOURCE_ROOT/Progress.md"
BUILD_SCRIPT="$SOURCE_ROOT/build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

TMP_ROOT="$HOME/None/tmp/ctrlui/$COMPAT_SESSION"
SRC="$TMP_ROOT/src"
TEMP_HOME="$TMP_ROOT/home"
LOG_DIR="$HOME/None/tmp/ctrlui/$SESSION/logs"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"

APP_GRADLE="$SRC/app/build.gradle.kts"
SDK_ROOT="$HOME/android-sdk"
JAVA_HOME="$PREFIX/lib/jvm/java-21-openjdk"
GRADLE_USER_HOME="$HOME/.gradle"
BUILD_TOOLS_VERSION="37.0.0"
PLATFORM_API="37.2"
GRADLE_BIN="$HOME/.gradle/wrapper/dists/gradle-9.9.4-bin/cz5288b31tb0e8cpplasp7z5l/gradle-9.9.4/bin/gradle"
AAPT2_BIN="$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt2"

[[ -d "$SOURCE_ROOT" && ! -L "$SOURCE_ROOT" ]]
[[ -f "$PROGRESS" && ! -L "$PROGRESS" ]]
[[ -f "$BUILD_SCRIPT" && ! -L "$BUILD_SCRIPT" ]]
[[ -d "$SRC" && ! -L "$SRC" ]]
[[ -f "$APP_GRADLE" && ! -L "$APP_GRADLE" ]]
[[ -d "$TEMP_HOME" ]]
[[ -x "$JAVA_HOME/bin/java" ]]
[[ -x "$GRADLE_BIN" ]]
[[ -x "$AAPT2_BIN" ]]
[[ -f "$SDK_ROOT/platforms/android-$PLATFORM_API/android.jar" ]]

GRADLE_VERSION="$("$GRADLE_BIN" --version 2>&1 |
  sed -n 's/^Gradle //p' | head -n 1)"
[[ "$GRADLE_VERSION" == "9.9.4" ]]

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | TEMP_PROJECT=%s\n' "$SRC"
printf 'SETUP | APP_GRADLE=%s\n' "$APP_GRADLE"
printf 'SETUP | GRADLE=%s\n' "$GRADLE_VERSION"
printf 'SETUP | JAVA=%s\n' "$("$JAVA_HOME/bin/java" -version 2>&1 | head -n 1)"
printf 'SETUP | SDK_PLATFORM=android-%s\n' "$PLATFORM_API"
printf 'SETUP | BUILD_TOOLS=%s\n' "$BUILD_TOOLS_VERSION"

# ==================== Mutate ====================
for p in "$HOME/None/backup" "$HOME/None/backup/ctrlui" \
         "$BACKUP_DIR" "$HOME/None/tmp/ctrlui" \
         "$HOME/None/tmp/ctrlui/$SESSION" "$LOG_DIR" \
         "$HISTORY_DIR"; do
  [[ ! -L "$p" ]] || {
    printf 'MUTATE | REFUSE_SYMLINK=%s\n' "$p"
    exit 1
  }
  mkdir -p "$p"
done

chmod 700 "$BACKUP_DIR" "$HOME/None/tmp/ctrlui/$SESSION" "$LOG_DIR"

write_atomic() {
  local target="$1"
  local candidate
  candidate="$(mktemp "$(dirname "$target")/.atomic.XXXXXX")"
  if cat > "$candidate"; then
    chmod --reference="$target" "$candidate" 2>/dev/null || true
    mv -f "$candidate" "$target"
  else
    rm -f "$candidate"
    return 1
  fi
}

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"
cp -p "$APP_GRADLE" "$BACKUP_DIR/app.build.gradle.kts.before"

python3 - "$APP_GRADLE" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
lines = text.splitlines(keepends=True)

out = []
found_compile = False
found_minor = False

for line in lines:
    stripped = line.strip()

    if stripped.startswith("compileSdkMinor"):
        indent = line[:len(line) - len(line.lstrip())]
        ending = "\r\n" if line.endswith("\r\n") else "\n"
        out.append(indent + "compileSdkMinor = 1" + ending)
        found_minor = True
        continue

    out.append(line)

    if stripped == "compileSdk = 37":
        found_compile = True
        if not found_minor:
            ending = "\r\n" if line.endswith("\r\n") else "\n"
            indent = line[:len(line) - len(line.lstrip())]
            out.append(indent + "compileSdkMinor = 1" + ending)
            found_minor = True

if not found_compile:
    raise SystemExit("MUTATE | STOP: exact compileSdk = 37 declaration not found")

if not found_minor:
    raise SystemExit("MUTATE | STOP: compileSdkMinor insertion failed")

updated = "".join(out)
fd, candidate = tempfile.mkstemp(
    prefix=".app-build.atomic.", dir=str(path.parent)
)
try:
    with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
        stream.write(updated)
    os.chmod(candidate, path.stat().st_mode)
    os.replace(candidate, path)
except Exception:
    try:
        os.unlink(candidate)
    except FileNotFoundError:
        pass
    raise

print("MUTATE | COMPILE_SDK_MINOR=1")
PY

# Sửa literal \n còn sót trong mục Room3 diagnosis.
python3 - "$PROGRESS" "$SESSION" "$COMPAT_SESSION" "$PREVIOUS" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
session, compat, previous = sys.argv[2:]
text = path.read_text(encoding="utf-8")

start_marker = "## Room3 log diagnosis — 20261227-062100-ROOM3-LOG-DIAG-01"
end_marker = "\n## "
start = text.find(start_marker)

if start >= 0:
    end = text.find(end_marker, start + len(start_marker))
    if end < 0:
        end = len(text)
    section = text[start:end]
    section = section.replace("\\n-", "\n-")
    text = text[:start] + section + text[end:]

marker = f"## Compatibility compileSdkMinor test — {session}"
if marker not in text:
    addition = (
        f"\n\n{marker}\n\n"
        f"- Continues: `{previous}`; compileSdk AAR metadata failure diagnosed.\n"
        f"- Temporary project: `~/None/tmp/ctrlui/{compat}/src/`.\n"
        "- Approved change: `compileSdkMinor = 1` alongside `compileSdk = 37`.\n"
        "- Runtime stages: toolchain-check, Debug, Release APK/AAB, explicit R8.\n"
        f"- Command history: `ctrlui/artifacts/command-history/{session}.md` "
        f"and `{session}.sh`.\n"
        "- Runtime status: GENERATED; awaiting Bosz output.\n"
        "- Product technical configuration remains Pending.\n"
    )
    text = text.rstrip() + addition

fd, candidate = tempfile.mkstemp(
    prefix=".Progress.atomic.", dir=str(path.parent)
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(text)
    os.chmod(candidate, path.stat().st_mode)
    os.replace(candidate, path)
except Exception:
    try:
        os.unlink(candidate)
    except FileNotFoundError:
        pass
    raise

print("MUTATE | PROGRESS_UPDATED")
print("MUTATE | ROOM3_LITERAL_NEWLINES_REPAIRED")
PY

# Chuẩn bị môi trường build, không cài hoặc tải công cụ.
export JAVA_HOME
export ANDROID_HOME="$SDK_ROOT"
export ANDROID_SDK_ROOT="$SDK_ROOT"
export GRADLE_USER_HOME
export PATH="$JAVA_HOME/bin:$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION:$PATH"

export LOCALFM_PROJ_DIR="$SRC"
export LOCALFM_SDK_ROOT="$SDK_ROOT"
export LOCALFM_JAVA_HOME="$JAVA_HOME"
export LOCALFM_GRADLE_BIN="$GRADLE_BIN"
export LOCALFM_BUILD_TOOLS_VERSION="$BUILD_TOOLS_VERSION"
export LOCALFM_PLATFORM_API="$PLATFORM_API"

export CTRLUI_TEST_KEYSTORE="$TMP_ROOT/compat-test.keystore"
export CTRLUI_TEST_STORE_PASSWORD="CtrlUiCompatStore2026"
export CTRLUI_TEST_KEY_ALIAS="ctrlui-compat"
export CTRLUI_TEST_KEY_PASSWORD="CtrlUiCompatKey2026"

[[ -s "$CTRLUI_TEST_KEYSTORE" ]]

run_stage() {
  local label="$1"
  shift
  local rc=0

  printf '\nMUTATE | STAGE_START=%s\n' "$label"
  set +e
  (
    export HOME="$TEMP_HOME"
    export GRADLE_USER_HOME JAVA_HOME ANDROID_HOME ANDROID_SDK_ROOT PATH
    export LOCALFM_PROJ_DIR LOCALFM_SDK_ROOT LOCALFM_JAVA_HOME
    export LOCALFM_GRADLE_BIN LOCALFM_BUILD_TOOLS_VERSION LOCALFM_PLATFORM_API
    export CTRLUI_TEST_KEYSTORE CTRLUI_TEST_STORE_PASSWORD
    export CTRLUI_TEST_KEY_ALIAS CTRLUI_TEST_KEY_PASSWORD
    "$@"
  ) > "$LOG_DIR/$label.log" 2>&1
  rc=$?
  set -e

  printf '%s | EXIT=%s | LOG=%s\n' "$label" "$rc" "$LOG_DIR/$label.log"
  printf '%s=%s\n' "$label" "$rc" >> "$LOG_DIR/stage-results.txt"
}

: > "$LOG_DIR/stage-results.txt"

run_stage "toolchain-check" bash "$BUILD_SCRIPT" --check
run_stage "debug-build" bash "$BUILD_SCRIPT" debug
run_stage "release-apk-aab" bash "$BUILD_SCRIPT" all
run_stage "explicit-r8" "$GRADLE_BIN" \
  -p "$SRC" \
  -Pandroid.aapt2FromMavenOverride="$AAPT2_BIN" \
  :app:minifyReleaseWithR8 \
  --no-daemon --console=plain --stacktrace

# Lưu đúng nguyên văn executable trong CTRL-11.
cp -p "${BASH_SOURCE[0]}" "$HISTORY_DIR/$SESSION.sh"
chmod 700 "$HISTORY_DIR/$SESSION.sh"

{
  printf '# %s\n\n' "$SESSION"
  printf '%s\n' \
    "- Status: GENERATED" \
    "- Continues: $PREVIOUS" \
    "- Cloud baseline: th3h3m0i-del/ten-reepo main @ $CLOUD_BASELINE" \
    "- Objective: Set compileSdkMinor = 1 and rerun compatibility build stages." \
    "- Scope: temporary compatibility project only; product technical configuration remains Pending." \
    "- Project: ~/None/tmp/ctrlui/$COMPAT_SESSION/src/" \
    "- Changed project file: app/build.gradle.kts" \
    "- Backup: ~/None/backup/ctrlui/$SESSION/" \
    "- Runtime logs: ~/None/tmp/ctrlui/$SESSION/logs/" \
    "- Stages: toolchain-check, debug-build, release-apk-aab, explicit-r8." \
    "- Build orchestrator: ctrlui/build.sh (read-only; invoked through bash)." \
    "- No dependency version, minSdk, targetSdk, product source or build script changes." \
    "- Runtime verdict: awaiting Bosz output." \
    "- Cloud status: LOCAL ONLY — awaiting user synchronization." \
    ""
  printf '## Exact executable\n\n```bash\n'
  cat "$HISTORY_DIR/$SESSION.sh"
  printf '\n```\n'
} | write_atomic "$HISTORY_DIR/$SESSION.md"

# ==================== Report ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"

printf '\nREPORT | COMPILE CONFIG:\n'
grep -n -A3 -B2 'compileSdk' "$APP_GRADLE"

printf '\nREPORT | STAGE_RESULTS:\n'
cat "$LOG_DIR/stage-results.txt"

printf '\nREPORT | AAR METADATA ERRORS:\n'
grep -n -E -A5 -B2 \
  'check(Debug|Release)AarMetadata FAILED|requires libraries|compiled against android-|BUILD FAILED|BUILD SUCCESSFUL|What went wrong' \
  "$LOG_DIR"/*.log || true

printf '\nREPORT | BUILD_OUTPUTS:\n'
find "$SRC/app/build/outputs" -type f \
  \( -name '*.apk' -o -name '*.aab' -o -name 'mapping.txt' \) \
  -exec ls -lh {} \; 2>/dev/null || true

printf '\nREPORT | GRADLE_FULL_LOGS:\n'
find "$TEMP_HOME/None/tmp/local-fm" -type f \
  \( -name 'gradle-full.log' -o -name 'gradle-version.log' \) \
  -print 2>/dev/null | sort || true

printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "$APP_GRADLE" \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh"

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$APP_GRADLE" \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=AWAITING_OUTPUT_REVIEW\n'

# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
