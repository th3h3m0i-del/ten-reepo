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

# ==================== Setup ====================
SESSION="${CTRLUI_SESSION:-$(date -u +%Y%m%d-%H%M%S)-AGP96-RC01-01}"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
PROGRESS="$SOURCE_ROOT/Progress.md"
BUILD_SCRIPT="$SOURCE_ROOT/build.sh"
HISTORY="$SOURCE_ROOT/artifacts/command-history"

PREVIOUS="20261227-052850-AGP96-RECON-01"
REPAIR_SESSION="20261227-105904-COMPAT-REPAIR-01"
TMP_ROOT="$HOME/None/tmp/ctrlui/20261227-105539-COMPAT-01"
SRC="$TMP_ROOT/src"
LOG_DIR="$HOME/None/tmp/ctrlui/$SESSION/logs"
TEMP_HOME="$TMP_ROOT/home"

BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
GRADLE_USER_HOME="$HOME/.gradle"

SDK_ROOT="$HOME/android-sdk"
JAVA_HOME="$PREFIX/lib/jvm/java-21-openjdk"
GRADLE_BIN="$HOME/.gradle/wrapper/dists/gradle-9.9.4-bin/cz5288b31tb0e8cpplasp7z5l/gradle-9.9.4/bin/gradle"
BUILD_TOOLS_VERSION="37.0.0"
PLATFORM_API="37.2"
AAPT2_BIN="$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt2"

ROOT_BUILD="$SRC/build.gradle.kts"
MAPPING="$SRC/app/build/outputs/mapping/release/mapping.txt"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$1"
    exit 1
  }
}

for t in bash realpath git date mkdir chmod cp mv mktemp \
         find grep sed head tail stat sha256sum python3; do
  need "$t"
done

[[ -d "$SOURCE_ROOT" && ! -L "$SOURCE_ROOT" ]]
[[ -f "$PROGRESS" && ! -L "$PROGRESS" ]]
[[ -f "$BUILD_SCRIPT" && ! -L "$BUILD_SCRIPT" ]]
[[ -d "$HISTORY" && ! -L "$HISTORY" ]]
[[ -d "$SRC" && ! -L "$SRC" ]]
[[ -f "$ROOT_BUILD" && ! -L "$ROOT_BUILD" ]]
[[ -f "$SRC/settings.gradle.kts" ]]
[[ -f "$SRC/app/build.gradle.kts" ]]
[[ -d "$TEMP_HOME" ]]
[[ -x "$JAVA_HOME/bin/java" ]]
[[ -x "$GRADLE_BIN" ]]
[[ -x "$AAPT2_BIN" ]]
[[ -d "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION" ]]

GRADLE_VERSION="$("$GRADLE_BIN" --version 2>&1 |
  sed -n 's/^Gradle //p' | head -n 1)"
[[ "$GRADLE_VERSION" == "9.9.4" ]]

[[ ! -e "$HISTORY/$SESSION.md" ]]
[[ ! -e "$HISTORY/$SESSION.sh" ]]

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=beff3f82d85be8fce2f689aadc9a5b78d8e6c91b\n'
printf 'SETUP | PREVIOUS_RECON=%s\n' "$PREVIOUS"
printf 'SETUP | PREVIOUS_REPAIR=%s\n' "$REPAIR_SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | TEMP_PROJECT=%s\n' "$SRC"
printf 'SETUP | AGP_TARGET=9.6.0-rc01\n'
printf 'SETUP | GRADLE=%s\n' "$GRADLE_VERSION"
printf 'SETUP | JAVA=%s\n' "$("$JAVA_HOME/bin/java" -version 2>&1 | head -n 1)"
printf 'SETUP | BUILD_TOOLS=%s\n' "$BUILD_TOOLS_VERSION"
printf 'SETUP | AAPT2=%s\n' "$AAPT2_BIN"
printf 'SETUP | PRODUCT_SOURCE_MUTATION=NONE\n'

# ==================== Mutate ====================
mkdir -p "$BACKUP_DIR" "$LOG_DIR"
chmod 700 "$BACKUP_DIR" "$LOG_DIR"

# Backup đúng hai file hồ sơ/config sẽ được cập nhật.
cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"
cp -p "$ROOT_BUILD" "$BACKUP_DIR/build.gradle.kts.before"

# Chuyển duy nhất phiên bản AGP trong root build.gradle.kts.
python3 - "$ROOT_BUILD" <<'PY'
from pathlib import Path
import os
import stat
import sys
import tempfile

path = Path(sys.argv[1])
old = 'id("com.android.application") version "9.6.0" apply false'
new = 'id("com.android.application") version "9.6.0-rc01" apply false'

text = path.read_text(encoding="utf-8")
updated = text.replace(old, new)

if updated == text:
    raise SystemExit("MUTATE | AGP_TARGET_LINE_NOT_FOUND")

fd, candidate = tempfile.mkstemp(
    prefix=".build.gradle.atomic.",
    dir=str(path.parent)
)
try:
    os.fchmod(fd, stat.S_IMODE(path.stat().st_mode))
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(candidate, path)
except Exception:
    try:
        os.unlink(candidate)
    except FileNotFoundError:
        pass
    raise

print("MUTATE | AGP_VERSION_UPDATED=9.6.0-rc01")
PY

# Lưu nguyên văn script thực thi vào CTRL-11.
SCRIPT_PATH="$(realpath -e "${BASH_SOURCE[0]:-$0}")"
SCRIPT_STAGE="$HISTORY/.$SESSION.sh.stage"
cp -p "$SCRIPT_PATH" "$SCRIPT_STAGE"
chmod 700 "$SCRIPT_STAGE"
mv -f "$SCRIPT_STAGE" "$HISTORY/$SESSION.sh"

cat > "$HISTORY/.$SESSION.md.stage" <<EOF
# $SESSION

- Status: GENERATED
- Continues: $PREVIOUS
- Supersedes test configuration: AGP 9.6.0 in compatibility project.
- Cloud baseline: th3h3m0i-del/ten-reepo main @ beff3f82d85be8fce2f689aadc9a5b78d8e6c91b
- Approval: Bosz approved AGP 9.6.0-rc01 for isolated compatibility testing.
- Objective: Replace unavailable AGP 9.6.0 with Google Maven-listed AGP 9.6.0-rc01 and rerun build checks.
- Scope: Existing temporary compatibility project only.
- Project: ~/None/tmp/ctrlui/20261227-105539-COMPAT-01/src
- Changed file: src/build.gradle.kts; only com.android.application plugin version.
- Previous version: 9.6.0
- New version: 9.6.0-rc01
- Unchanged: Gradle 9.9.4, Kotlin plugins 2.5.0, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3 and other dependencies.
- Test stages: toolchain-check, debug-build, release-apk-aab, explicit-r8.
- Build orchestrator: ctrlui/build.sh, invoked through bash; read-only.
- No dependency installation, no product source/config changes, no ELF patch, no preload mutation.
- Runtime logs: ~/None/tmp/ctrlui/$SESSION/logs/
- Backup: ~/None/backup/ctrlui/$SESSION/
- Exact executable: $SESSION.sh
- Runtime status: GENERATED — awaiting Bosz output.
EOF
mv -f "$HISTORY/.$SESSION.md.stage" "$HISTORY/$SESSION.md"

python3 - "$PROGRESS" "$SESSION" "$PREVIOUS" <<'PY'
from pathlib import Path
import os
import stat
import sys
import tempfile

path = Path(sys.argv[1])
session, previous = sys.argv[2], sys.argv[3]
text = path.read_text(encoding="utf-8")
marker = f"## AGP 9.6.0-rc01 compatibility test — {session}"

if marker not in text:
    addition = (
        f"\n\n{marker}\n\n"
        f"- Continues Google Maven recon `{previous}`; Bosz approved RC01 for isolated testing.\n"
        f"- Test project: `~/None/tmp/ctrlui/20261227-105539-COMPAT-01/src/`.\n"
        "- Only the temporary project's root `build.gradle.kts` AGP version changes from `9.6.0` to `9.6.0-rc01`.\n"
        f"- Command history: `ctrlui/artifacts/command-history/{session}.md` and `{session}.sh`.\n"
        f"- Runtime logs: `~/None/tmp/ctrlui/{session}/logs/`.\n"
        "- Test stages: toolchain-check, Debug, Release APK/AAB and explicit R8.\n"
        "- Product technical configuration remains Pending; no CtrlUi product source/config is changed.\n"
        "- Runtime result pending Bosz output.\n"
    )

    fd, candidate = tempfile.mkstemp(
        prefix=".Progress.atomic.",
        dir=str(path.parent)
    )
    try:
        os.fchmod(fd, stat.S_IMODE(path.stat().st_mode))
        with os.fdopen(fd, "w", encoding="utf-8") as stream:
            stream.write(text.rstrip() + addition)
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(candidate, path)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise

print("MUTATE | PROGRESS_UPDATED")
PY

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

  printf '%s | EXIT=%s | LOG=%s\n' \
    "$label" "$rc" "$LOG_DIR/$label.log"
  printf '%s=%s\n' "$label" "$rc" >> "$LOG_DIR/stage-results.txt"
}

# 1. Kiểm tra toolchain và cấu hình build orchestrator.
run_stage "toolchain-check" bash "$BUILD_SCRIPT" --check

# 2. Build Debug.
run_stage "debug-build" bash "$BUILD_SCRIPT" debug

# 3. Build Release APK và AAB.
run_stage "release-apk-aab" bash "$BUILD_SCRIPT" all

# 4. Gọi riêng R8 để lấy stacktrace độc lập.
run_stage "explicit-r8" "$GRADLE_BIN" \
  -p "$SRC" \
  -Pandroid.aapt2FromMavenOverride="$AAPT2_BIN" \
  :app:minifyReleaseWithR8 \
  --no-daemon --console=plain --stacktrace

# ==================== Report ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"

printf '\nREPORT | AGP_CONFIGURATION:\n'
grep -n 'com.android.application' "$ROOT_BUILD"

printf '\nREPORT | STAGE_RESULTS:\n'
cat "$LOG_DIR/stage-results.txt"

printf '\nREPORT | R8_MAPPING:\n'
if [[ -s "$MAPPING" ]]; then
  printf 'R8_MAPPING=FOUND\n'
  sha256sum "$MAPPING"
else
  printf 'R8_MAPPING=NOT_FOUND_OR_EMPTY\n'
fi

printf '\nREPORT | BUILD_OUTPUTS:\n'
if [[ -d "$SRC/app/build/outputs" ]]; then
  find "$SRC/app/build/outputs" -type f \
    \( -name '*.apk' -o -name '*.aab' -o -name 'mapping.txt' \) \
    -exec ls -lh {} \;
else
  printf 'BUILD_OUTPUTS=NOT_CREATED\n'
fi

printf '\nREPORT | LOG_FILES:\n'
find "$LOG_DIR" -maxdepth 1 -type f -print | sort

printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "$ROOT_BUILD" \
  "$PROGRESS" \
  "$HISTORY/$SESSION.md" \
  "$HISTORY/$SESSION.sh"

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$ROOT_BUILD" \
  "$PROGRESS" \
  "$HISTORY/$SESSION.md" \
  "$HISTORY/$SESSION.sh"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=OUTPUT_REQUIRED_FOR_VERDICT\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
