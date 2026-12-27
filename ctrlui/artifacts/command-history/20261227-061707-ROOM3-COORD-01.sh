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
SESSION="$(date -u +%Y%m%d-%H%M%S)-ROOM3-COORD-01"
PREVIOUS="20261227-105539-COMPAT-01"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
BUILD_SCRIPT="$SOURCE_ROOT/build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

TMP_ROOT="$HOME/None/tmp/ctrlui/$PREVIOUS"
SRC="$TMP_ROOT/src"
TEMP_HOME="$TMP_ROOT/home"
APP_BUILD="$SRC/app/build.gradle.kts"

LOG_DIR="$HOME/None/tmp/ctrlui/$SESSION/logs"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"

SDK_ROOT="$HOME/android-sdk"
JAVA_HOME="$PREFIX/lib/jvm/java-21-openjdk"
GRADLE_USER_HOME="$HOME/.gradle"
BUILD_TOOLS_VERSION="37.0.0"
PLATFORM_API="37.2"
AAPT2_BIN="$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt2"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$1"
    exit 1
  }
}

for t in realpath git bash date mkdir chmod cp mv mktemp \
         find sort grep sed awk head tail stat sha256sum \
         java keytool timeout unzip zipinfo jarsigner tee \
         python3 cat dirname; do
  need "$t"
done

[[ -d "$SOURCE_ROOT" && ! -L "$SOURCE_ROOT" ]]
[[ -f "$PROGRESS" && ! -L "$PROGRESS" ]]
[[ -f "$BUILD_SCRIPT" && ! -L "$BUILD_SCRIPT" ]]
[[ -d "$SRC" && ! -L "$SRC" ]]
[[ -f "$APP_BUILD" && ! -L "$APP_BUILD" ]]
[[ -d "$TEMP_HOME" ]]
[[ -s "$TMP_ROOT/compat-test.keystore" ]]
[[ -x "$JAVA_HOME/bin/java" ]]
[[ -x "$AAPT2_BIN" ]]
[[ -f "$SDK_ROOT/platforms/android-$PLATFORM_API/android.jar" ]]

WRAPPER_CACHE="$HOME/.gradle/wrapper/dists/gradle-9.9.4-bin"
GRADLE_BIN="$(
  find "$WRAPPER_CACHE" -type f \
    -path '*/bin/gradle' -perm -u+x 2>/dev/null |
    head -n 1
)"
[[ -n "$GRADLE_BIN" && -x "$GRADLE_BIN" ]]

GRADLE_VERSION="$(
  "$GRADLE_BIN" --version 2>&1 |
    sed -n 's/^Gradle //p' | head -n 1
)"
[[ "$GRADLE_VERSION" == "9.9.4" ]]

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=3a35e9cedee5463853f4f2d83752efab32835f3a\n'
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | TEMP_PROJECT=%s\n' "$SRC"
printf 'SETUP | APP_BUILD=%s\n' "$APP_BUILD"
printf 'SETUP | BUILD_SCRIPT=%s\n' "$BUILD_SCRIPT"
printf 'SETUP | GRADLE=%s (%s)\n' "$GRADLE_BIN" "$GRADLE_VERSION"
printf 'SETUP | JAVA=%s\n' "$("$JAVA_HOME/bin/java" -version 2>&1 | head -n 1)"
printf 'SETUP | AAPT2=%s\n' "$AAPT2_BIN"

# ==================== Mutate ====================
mkdir -p "$BACKUP_DIR" "$LOG_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$LOG_DIR"

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"
cp -p "$APP_BUILD" "$BACKUP_DIR/app-build.gradle.kts.before"

write_atomic() {
  local target="$1"
  local parent candidate
  parent="$(dirname "$target")"
  candidate="$(mktemp "$parent/.atomic.XXXXXX")"

  if cat > "$candidate"; then
    chmod --reference="$target" "$candidate" 2>/dev/null || true
    mv -f "$candidate" "$target"
  else
    return 1
  fi
}

# Lưu nguyên văn script thực thi vào CTRL-11.
HISTORY_TMP="$HISTORY_DIR/.$SESSION.sh.tmp"
cp -p "${BASH_SOURCE[0]}" "$HISTORY_TMP"
chmod 700 "$HISTORY_TMP"
mv -f "$HISTORY_TMP" "$HISTORY_DIR/$SESSION.sh"

# Chỉ sửa đúng hai artifact ID; giữ nguyên version 3.0.3.
python3 - "$APP_BUILD" <<'PY'
from pathlib import Path
import os
import stat
import sys
import tempfile

path = Path(sys.argv[1])
content = path.read_text(encoding="utf-8")

replacements = {
    'implementation("androidx.room3:room-runtime:3.0.3")':
    'implementation("androidx.room3:room3-runtime:3.0.3")',

    'ksp("androidx.room3:room-compiler:3.0.3")':
    'ksp("androidx.room3:room3-compiler:3.0.3")',
}

for old, new in replacements.items():
    count = content.count(old)
    if count != 1:
        raise SystemExit(
            f"PATCH_ABORT | expected exactly 1 occurrence, found {count}: {old}"
        )
    content = content.replace(old, new, 1)

fd, candidate = tempfile.mkstemp(
    prefix=".room3-atomic.",
    dir=str(path.parent)
)

try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(content)

    os.chmod(candidate, stat.S_IMODE(path.stat().st_mode))
    os.replace(candidate, path)
except Exception:
    try:
        os.unlink(candidate)
    except FileNotFoundError:
        pass
    raise

print("MUTATE | ROOM3_RUNTIME=androidx.room3:room3-runtime:3.0.3")
print("MUTATE | ROOM3_COMPILER=androidx.room3:room3-compiler:3.0.3")
print(f"MUTATE | PATCHED={path}")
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

# Dùng Bash vì ctrlui/build.sh có Git mode 100644.
run_stage "toolchain-check" bash "$BUILD_SCRIPT" --check
run_stage "debug-build" bash "$BUILD_SCRIPT" debug
run_stage "release-apk-aab" bash "$BUILD_SCRIPT" all

# R8 riêng để thu bằng chứng mapping.txt.
run_stage "explicit-r8" "$GRADLE_BIN" \
  -p "$SRC" \
  -Pandroid.aapt2FromMavenOverride="$AAPT2_BIN" \
  :app:minifyReleaseWithR8 \
  --no-daemon --console=plain --stacktrace

write_atomic "$HISTORY_DIR/$SESSION.md" <<EOF
# $SESSION

- Status: GENERATED
- Continues: $PREVIOUS
- Objective: Correct Room3 artifact coordinates and rerun compatibility checks.
- Cloud baseline: th3h3m0i-del/ten-reepo main @ 3a35e9cedee5463853f4f2d83752efab32835f3a
- Approved scope: existing temporary compatibility project only.
- Project: ~/None/tmp/ctrlui/$PREVIOUS/src
- Changed file: app/build.gradle.kts
- Room3 runtime: androidx.room3:room3-runtime:3.0.3
- Room3 compiler: androidx.room3:room3-compiler:3.0.3
- Test stages: toolchain-check, debug-build, release-apk-aab, explicit-r8.
- Build orchestrator: ctrlui/build.sh (read-only; invoked through bash).
- Logs: ~/None/tmp/ctrlui/$SESSION/logs/
- Backup: ~/None/backup/ctrlui/$SESSION/
- Exact executable: $SESSION.sh
- Runtime status: GENERATED — awaiting output review.
- Product technical configuration remains Pending.
- Cloud status: LOCAL ONLY — awaiting Bosz synchronization.
EOF

python3 - "$PROGRESS" "$SESSION" "$PREVIOUS" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
session, previous = sys.argv[2], sys.argv[3]
text = path.read_text(encoding="utf-8")
marker = f"## Room3 coordinate correction — {session}"

if marker not in text:
    addition = (
        f"\n\n{marker}\n\n"
        f"- Continues: `{previous}`; corrects the two Room3 artifact IDs.\\n"
        f"- Temporary project: `~/None/tmp/ctrlui/{previous}/src/`.\\n"
        f"- Changed file: `app/build.gradle.kts` in the temporary project only.\\n"
        f"- Command history: `ctrlui/artifacts/command-history/{session}.md` "
        f"and `{session}.sh`.\\n"
        f"- Runtime logs: `~/None/tmp/ctrlui/{session}/logs/`.\\n"
        "- Test stages: toolchain-check, Debug, Release APK/AAB and explicit R8.\\n"
        "- Runtime result: awaiting Bosz output review.\\n"
        "- Product technical configuration remains Pending.\\n"
    )
    fd, candidate = tempfile.mkstemp(
        prefix=".Progress.atomic.",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as stream:
            stream.write(text.rstrip() + addition)
        os.replace(candidate, path)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise
PY

# ==================== Report ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"

printf '\nREPORT | STAGE_RESULTS:\n'
cat "$LOG_DIR/stage-results.txt"

printf '\nREPORT | ROOM3_DEPENDENCIES:\n'
grep -nE 'room3-(runtime|compiler)' "$APP_BUILD"

printf '\nREPORT | R8_MAPPING:\n'
MAPPING="$SRC/app/build/outputs/mapping/release/mapping.txt"
if [[ -s "$MAPPING" ]]; then
  printf 'R8_MAPPING=FOUND\n'
  sha256sum "$MAPPING"
else
  printf 'R8_MAPPING=NOT_FOUND_OR_EMPTY\n'
fi

printf '\nREPORT | BUILD_OUTPUTS:\n'
find "$SRC/app/build/outputs" -type f \
  \( -name '*.apk' -o -name '*.aab' -o -name 'mapping.txt' \) \
  -exec ls -lh {} \; 2>/dev/null || true

printf '\nREPORT | LOG_FILES:\n'
find "$LOG_DIR" -maxdepth 1 -type f -print | sort

printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "$APP_BUILD" \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh"

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$APP_BUILD" \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=OUTPUT_REQUIRED_FOR_VERDICT\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
