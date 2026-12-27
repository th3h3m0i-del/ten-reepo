#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== Setup ====================
SESSION="${CTRLUI_SESSION:?}"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
PROGRESS="$SOURCE_ROOT/Progress.md"
BUILD_SCRIPT="$SOURCE_ROOT/build.sh"
HISTORY="$SOURCE_ROOT/artifacts/command-history"

PREVIOUS="20261227-105539-COMPAT-01"
TMP_ROOT="$HOME/None/tmp/ctrlui/$PREVIOUS"
SRC="$TMP_ROOT/src"
LOG_DIR="$TMP_ROOT/logs"
TEMP_HOME="$TMP_ROOT/home"

BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
NEW_LOG="$HOME/None/tmp/ctrlui/$SESSION/logs"
GRADLE_USER_HOME="$HOME/.gradle"

SDK_ROOT="$HOME/android-sdk"
JAVA_HOME="$PREFIX/lib/jvm/java-21-openjdk"
GRADLE_BIN="$HOME/.gradle/wrapper/dists/gradle-9.9.4-bin/cz5288b31tb0e8cpplasp7z5l/gradle-9.9.4/bin/gradle"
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
         find grep sed tail head sort sha256sum python3; do
  need "$t"
done

[[ -d "$SOURCE_ROOT" && ! -L "$SOURCE_ROOT" ]]
[[ -f "$PROGRESS" && ! -L "$PROGRESS" ]]
[[ -f "$BUILD_SCRIPT" && ! -L "$BUILD_SCRIPT" ]]
[[ -d "$SRC" && ! -L "$SRC" ]]
[[ -f "$SRC/settings.gradle.kts" ]]
[[ -f "$SRC/app/build.gradle.kts" ]]
[[ -d "$TEMP_HOME" ]]
[[ -d "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION" ]]
[[ -x "$JAVA_HOME/bin/java" ]]
[[ -x "$GRADLE_BIN" ]]
[[ -x "$AAPT2_BIN" ]]

GRADLE_VERSION="$("$GRADLE_BIN" --version 2>&1 |
  sed -n 's/^Gradle //p' | head -n 1)"
[[ "$GRADLE_VERSION" == "9.9.4" ]]

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=04af93d42c3f41b2ba6a62b312d4712f9f9e2326\n'
printf 'SETUP | PREVIOUS_SESSION=%s\n' "$PREVIOUS"
printf 'SETUP | PROJECT=%s\n' "$SRC"
printf 'SETUP | BUILD_SCRIPT_MODE=%s\n' \
  "$(stat -c '%a' "$BUILD_SCRIPT")"
printf 'SETUP | INVOCATION=bash BUILD_SCRIPT\n'
printf 'SETUP | GRADLE=%s\n' "$GRADLE_VERSION"
printf 'SETUP | JAVA=%s\n' "$("$JAVA_HOME/bin/java" -version 2>&1 | head -n 1)"
printf 'SETUP | AAPT2=%s\n' "$AAPT2_BIN"

# ==================== Mutate ====================
mkdir -p "$BACKUP_DIR" "$NEW_LOG" "$HISTORY"
chmod 700 "$BACKUP_DIR" "$NEW_LOG"

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

# Giữ nguyên log lỗi trước đó để đối chiếu.
for name in toolchain-check debug-build release-apk-aab explicit-r8; do
  old="$LOG_DIR/$name.log"
  if [[ -f "$old" ]]; then
    {
      printf '\n===== PREVIOUS %s =====\n' "$name"
      tail -n 100 "$old"
    } >> "$NEW_LOG/previous-logs.txt"
  fi
done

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
  ) > "$NEW_LOG/$label.log" 2>&1
  rc=$?
  set -e

  printf '%s | EXIT=%s | LOG=%s\n' \
    "$label" "$rc" "$NEW_LOG/$label.log"
  printf '%s=%s\n' "$label" "$rc" >> "$NEW_LOG/stage-results.txt"
}

# Lỗi 126 trước đó được sửa bằng cách gọi script qua Bash.
run_stage "toolchain-check" bash "$BUILD_SCRIPT" --check
run_stage "debug-build" bash "$BUILD_SCRIPT" debug
run_stage "release-apk-aab" bash "$BUILD_SCRIPT" all

# Chạy riêng R8 với stacktrace để lấy nguyên nhân gốc nếu thất bại.
run_stage "explicit-r8" "$GRADLE_BIN" \
  -p "$SRC" \
  -Pandroid.aapt2FromMavenOverride="$AAPT2_BIN" \
  :app:minifyReleaseWithR8 \
  --no-daemon --console=plain --stacktrace

# Lưu nguyên văn script repair vào CTRL-11.
cp -p "${BASH_SOURCE[0]}" "$HISTORY/$SESSION.sh"
chmod 700 "$HISTORY/$SESSION.sh"

cat > "$NEW_LOG/metadata.md" <<EOF
# $SESSION

- Status: GENERATED
- Continues: $PREVIOUS
- Previous outcome: toolchain-check/debug/release exit 126 due to direct execution of non-executable build.sh (Git mode 100644).
- Previous R8 outcome: exit 1; exact cause not yet established.
- Objective: rerun compatibility project using bash invocation and capture R8 stacktrace.
- Cloud baseline: th3h3m0i-del/ten-reepo main @ 04af93d42c3f41b2ba6a62b312d4712f9f9e2326
- Project: ~/None/tmp/ctrlui/$PREVIOUS/src
- Build orchestrator: ctrlui/build.sh (read-only)
- No ELF patch, preload change, package install, or product source mutation.
- Logs: ~/None/tmp/ctrlui/$SESSION/logs/
- Backup: ~/None/backup/ctrlui/$SESSION/Progress.md.before
- Exact script: ctrlui/artifacts/command-history/$SESSION.sh
- Runtime status: GENERATED — awaiting output review.
EOF

python3 - "$PROGRESS" "$SESSION" "$PREVIOUS" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
session, previous = sys.argv[2], sys.argv[3]
text = path.read_text(encoding="utf-8")
marker = f"## Compatibility repair — {session}"

if marker not in text:
    addition = (
        f"\n\n{marker}\n\n"
        f"- Continues: `{previous}`; previous build-script invocations failed with exit 126.\n"
        f"- Repair command: `ctrlui/artifacts/command-history/{session}.sh`.\n"
        f"- Runtime logs: `~/None/tmp/ctrlui/{session}/logs/`.\n"
        "- R8 cause remains undetermined until stacktrace output is reviewed.\n"
        "- Product technical configuration remains Pending.\n"
    )
    fd, candidate = tempfile.mkstemp(
        prefix=".Progress.atomic.", dir=str(path.parent)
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

cat > "$HISTORY/$SESSION.md" <<EOF
# $SESSION

- Status: GENERATED
- Continues: $PREVIOUS
- Cloud baseline: th3h3m0i-del/ten-reepo main @ 04af93d42c3f41b2ba6a62b312d4712f9f9e2326
- Objective: Correct build.sh invocation and isolate R8 failure.
- Scope: Existing temporary compatibility project only.
- Project: ~/None/tmp/ctrlui/$PREVIOUS/src
- Previous failure: build.sh mode 100644 was invoked directly, causing exit 126.
- Repair: invoke build.sh through bash; capture explicit R8 stacktrace.
- No product source/config changes; no ELF patch; no preload mutation; no installs.
- Runtime logs: ~/None/tmp/ctrlui/$SESSION/logs/
- Backup: ~/None/backup/ctrlui/$SESSION/Progress.md.before
- Exact executable: $SESSION.sh
- Runtime status: GENERATED — awaiting Bosz output.
EOF

# ==================== Report ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"

printf '\nREPORT | STAGE_RESULTS:\n'
cat "$NEW_LOG/stage-results.txt"

printf '\nREPORT | PREVIOUS_R8_LOG:\n'
if [[ -s "$LOG_DIR/explicit-r8.log" ]]; then
  tail -n 100 "$LOG_DIR/explicit-r8.log"
else
  printf 'PREVIOUS_R8_LOG=EMPTY_OR_MISSING\n'
fi

printf '\nREPORT | NEW_R8_LOG:\n'
if [[ -s "$NEW_LOG/explicit-r8.log" ]]; then
  tail -n 120 "$NEW_LOG/explicit-r8.log"
else
  printf 'NEW_R8_LOG=EMPTY_OR_MISSING\n'
fi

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

printf '\nREPORT | GRADLE_LOGS:\n'
find "$TEMP_HOME/None/tmp/local-fm" -type f \
  \( -name 'gradle-full.log' -o -name 'gradle-version.log' \) \
  -print 2>/dev/null | sort || true

printf '\nREPORT | LOG_FILES:\n'
find "$NEW_LOG" -maxdepth 1 -type f -print | sort

printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "$PROGRESS" \
  "$HISTORY/$SESSION.md" \
  "$HISTORY/$SESSION.sh"

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$PROGRESS" \
  "$HISTORY/$SESSION.md" \
  "$HISTORY/$SESSION.sh"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=OUTPUT_REQUIRED_FOR_VERDICT\n'
