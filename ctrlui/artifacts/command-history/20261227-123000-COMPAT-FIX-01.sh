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
SESSION="20261227-123000-COMPAT-FIX-01"
CLOUD_BASELINE="7da0fa7fe14ab0340b1110f204301ee96d355a68"
COMPAT_SESSION="20261227-105539-COMPAT-01"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$1"
    exit 1
  }
}

for t in realpath git bash date mkdir chmod cp mv mktemp \
         find grep sed awk head tail stat sha256sum python3 \
         java keytool file timeout unzip zipinfo jarsigner tee; do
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
KEYSTORE="$TMP_ROOT/compat-test.keystore"

SDK_ROOT="$HOME/android-sdk"
JAVA_HOME="$PREFIX/lib/jvm/java-21-openjdk"
GRADLE_USER_HOME="$HOME/.gradle"
BUILD_TOOLS_VERSION="37.0.0"
PLATFORM_API="37.2"
GRADLE_CACHE="$HOME/.gradle/wrapper/dists/gradle-9.9.4-bin"

GRADLE_BIN="$(find "$GRADLE_CACHE" -type f \
  -path '*/bin/gradle' -perm -u+x 2>/dev/null | head -n 1 || true)"

[[ -n "$GRADLE_BIN" && -x "$GRADLE_BIN" ]] || {
  printf 'SETUP | STOP=Gradle 9.9.4 unavailable; no installation permitted\n'
  exit 1
}

[[ -d "$SOURCE_ROOT" && ! -L "$SOURCE_ROOT" ]]
[[ -f "$PROGRESS" && ! -L "$PROGRESS" ]]
[[ -f "$BUILD_SCRIPT" && ! -L "$BUILD_SCRIPT" ]]
[[ -d "$SRC" && ! -L "$SRC" ]]
[[ -f "$APP_GRADLE" && ! -L "$APP_GRADLE" ]]
[[ -d "$TEMP_HOME" ]]
[[ -x "$JAVA_HOME/bin/java" ]]
[[ -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt2" ]]
[[ -f "$SDK_ROOT/platforms/android-$PLATFORM_API/android.jar" ]]
[[ -s "$KEYSTORE" ]]

GRADLE_VERSION="$("$GRADLE_BIN" --version 2>&1 |
  sed -n 's/^Gradle //p' | head -n 1)"
[[ "$GRADLE_VERSION" == "9.9.4" ]]

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
[[ "$LOCAL_HEAD" == "$CLOUD_BASELINE" ]] || {
  printf 'SETUP | STOP=LOCAL_HEAD_MISMATCH\n'
  printf 'SETUP | EXPECTED=%s\nACTUAL=%s\n' "$CLOUD_BASELINE" "$LOCAL_HEAD"
  exit 1
}

AAPT2_BIN="$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt2"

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

export CTRLUI_TEST_KEYSTORE="$KEYSTORE"
export CTRLUI_TEST_STORE_PASSWORD="CtrlUiCompatStore2026"
export CTRLUI_TEST_KEY_ALIAS="ctrlui-compat"

# PKCS12 không hỗ trợ key password tách biệt trong trường hợp này.
export CTRLUI_TEST_KEY_PASSWORD="$CTRLUI_TEST_STORE_PASSWORD"

SCRIPT_FILE="$(realpath -e "${BASH_SOURCE[0]}")"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | TEMP_PROJECT=%s\n' "$SRC"
printf 'SETUP | GRADLE=%s\n' "$GRADLE_VERSION"
printf 'SETUP | JAVA=%s\n' "$("$JAVA_HOME/bin/java" -version 2>&1 | head -n 1)"
printf 'SETUP | SDK_PLATFORM=android-%s\n' "$PLATFORM_API"
printf 'SETUP | KEYSTORE=EXISTING_READ_ONLY\n'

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

KEYSTORE_HASH_BEFORE="$(sha256sum "$KEYSTORE" | awk '{print $1}')"

: > "$LOG_DIR/stage-results.txt"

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
  return 0
}

# 1. Tạo Manifest Merger report và dependencyInsight trước khi sửa dependency.
run_stage "manifest-dependency-diagnosis" "$GRADLE_BIN" \
  -p "$SRC" \
  -Pandroid.aapt2FromMavenOverride="$AAPT2_BIN" \
  :app:processDebugMainManifest \
  :app:dependencyInsight \
  --dependency androidx.work:work-runtime \
  --configuration debugRuntimeClasspath \
  --no-daemon --console=plain --stacktrace

MANIFEST_REPORT="$(find "$SRC/app/build/outputs" -type f \
  -name 'manifest-merger-debug-report.txt' -print -quit 2>/dev/null || true)"

printf '%s\n' "$MANIFEST_REPORT" > "$LOG_DIR/manifest-report-path.txt"

# Chỉ loại dependency khi đủ cả ba bằng chứng:
# - Dependency graph xác nhận WorkManager.
# - Manifest Merger xác nhận quyền ACCESS_NETWORK_STATE đến từ WorkManager.
# - Source thử nghiệm không sử dụng API WorkManager.
python3 - "$APP_GRADLE" "$SRC/app/src" \
  "$MANIFEST_REPORT" "$LOG_DIR/manifest-dependency-diagnosis.log" \
  "$LOG_DIR/dependency-decision.txt" <<'PY'
from pathlib import Path
import os
import re
import sys
import tempfile

gradle_file = Path(sys.argv[1])
source_root = Path(sys.argv[2])
manifest_file = Path(sys.argv[3]) if sys.argv[3] else None
dependency_log = Path(sys.argv[4])
decision_file = Path(sys.argv[5])

dependency_text = dependency_log.read_text(
    encoding="utf-8", errors="replace"
) if dependency_log.exists() else ""

manifest_text = manifest_file.read_text(
    encoding="utf-8", errors="replace"
) if manifest_file and manifest_file.is_file() else ""

permission_header = (
    "uses-permission#android.permission.ACCESS_NETWORK_STATE"
)

lines = manifest_text.splitlines()
start = next(
    (i for i, line in enumerate(lines) if permission_header in line),
    None
)

permission_block = []
if start is not None:
    for line in lines[start:]:
        if permission_block and "uses-permission#" in line:
            break
        permission_block.append(line)

origins = [
    line for line in permission_block
    if re.search(r"(ADDED|INJECTED|MERGED) from", line, re.I)
]

work_dependency = bool(re.search(
    r"androidx\.work:work-runtime(?::|[- ])",
    dependency_text,
    re.I
))

work_manifest_origin = (
    bool(origins)
    and all("androidx.work" in line.lower() for line in origins)
)

usage_pattern = re.compile(
    r"androidx\.work|WorkManager|Worker|WorkRequest|"
    r"PeriodicWorkRequest|OneTimeWorkRequest|WorkManagerInitializer"
)

usage_files = []
if source_root.is_dir():
    for path in source_root.rglob("*"):
        if not path.is_file() or path.suffix not in {
            ".kt", ".java", ".xml"
        }:
            continue
        try:
            content = path.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        if usage_pattern.search(content):
            usage_files.append(str(path))

text = gradle_file.read_text(encoding="utf-8")
dependency_line = (
    'implementation("androidx.work:work-runtime-ktx:2.12.0")'
)
occurrences = text.count(dependency_line)

decision = []
decision.append(f"WORK_DEPENDENCY_IN_GRAPH={work_dependency}")
decision.append(f"MANIFEST_REPORT_FOUND={bool(manifest_text)}")
decision.append(f"ACCESS_NETWORK_STATE_BLOCK_FOUND={start is not None}")
decision.append(f"WORK_MANAGER_MANIFEST_ORIGIN={work_manifest_origin}")
decision.append(f"WORK_MANAGER_SOURCE_USAGE_COUNT={len(usage_files)}")
decision.extend(f"WORK_MANAGER_SOURCE_USAGE={p}" for p in usage_files)
decision.append(f"EXACT_DEPENDENCY_DECLARATION_COUNT={occurrences}")

if (
    work_dependency
    and work_manifest_origin
    and not usage_files
    and occurrences == 1
):
    updated = text.replace(dependency_line + "\n", "", 1)
    if updated == text:
        updated = text.replace(dependency_line, "", 1)

    fd, candidate = tempfile.mkstemp(
        prefix=".app-build.atomic.", dir=str(gradle_file.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as stream:
            stream.write(updated)
        os.chmod(candidate, gradle_file.stat().st_mode)
        os.replace(candidate, gradle_file)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise

    decision.append("ACTION=REMOVED_UNUSED_WORKMANAGER_FROM_COMPAT_PROJECT")
else:
    decision.append("ACTION=KEEP_DEPENDENCY_NO_SAFE_REMOVAL_PROOF")

decision_file.write_text("\n".join(decision) + "\n", encoding="utf-8")
print("\n".join(decision))
PY

# 2. Tái tạo Manifest Merger report sau quyết định dependency.
run_stage "manifest-after-decision" "$GRADLE_BIN" \
  -p "$SRC" \
  -Pandroid.aapt2FromMavenOverride="$AAPT2_BIN" \
  :app:processDebugMainManifest \
  --rerun-tasks --no-daemon --console=plain --stacktrace

# 3. Chạy build mới; không dùng kết quả UP-TO-DATE làm bằng chứng.
run_stage "toolchain-check" bash "$BUILD_SCRIPT" --check

run_stage "debug-build" bash "$BUILD_SCRIPT" debug -- --rerun-tasks

run_stage "release-apk-aab" bash "$BUILD_SCRIPT" all -- --rerun-tasks

# R8 chạy lại bắt buộc, không chấp nhận trạng thái UP-TO-DATE.
run_stage "explicit-r8" "$GRADLE_BIN" \
  -p "$SRC" \
  -Pandroid.aapt2FromMavenOverride="$AAPT2_BIN" \
  :app:minifyReleaseWithR8 \
  --rerun-tasks --no-daemon --console=plain --stacktrace

# Lưu lịch sử CTRL-11; không ghi đè bản ghi cũ.
cp -p "$SCRIPT_FILE" "$HISTORY_DIR/$SESSION.sh"
chmod 700 "$HISTORY_DIR/$SESSION.sh"

{
  printf '# %s\n\n' "$SESSION"
  printf '%s\n' \
    "- Status: GENERATED; runtime verdict pending output review." \
    "- Continues: compatibility project $COMPAT_SESSION." \
    "- Cloud baseline: th3h3m0i-del/ten-reepo main @ $CLOUD_BASELINE." \
    "- Scope: isolated compatibility project only." \
    "- Diagnosis: Manifest Merger + WorkManager dependencyInsight." \
    "- Conditional change: remove unused WorkManager only with manifest provenance and no source API usage." \
    "- Signing: existing PKCS12 keystore; keyPassword aligned with storePassword." \
    "- Build: toolchain-check, Debug, Release APK/AAB, explicit R8 with --rerun-tasks." \
    "- Production build.sh, product source/config and keystore are not modified." \
    "- Backup: ~/None/backup/ctrlui/$SESSION/." \
    "- Logs: ~/None/tmp/ctrlui/$SESSION/logs/." \
    "- Cloud status: LOCAL ONLY — awaiting Bosz synchronization." \
    ""
  printf '## Exact executable\n\n```bash\n'
  cat "$HISTORY_DIR/$SESSION.sh"
  printf '\n```\n'
} | write_atomic "$HISTORY_DIR/$SESSION.md"

python3 - "$PROGRESS" "$SESSION" "$COMPAT_SESSION" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
session, compat = sys.argv[2:]
text = path.read_text(encoding="utf-8")
marker = f"## Compatibility signing and manifest repair — {session}"

if marker not in text:
    text = text.rstrip() + (
        f"\n\n{marker}\n\n"
        f"- Continues isolated compatibility project `{compat}`.\n"
        "- Scope: Manifest Merger diagnosis, conditional unused WorkManager removal, PKCS12 signing correction and fresh build/R8.\n"
        f"- Command history: `ctrlui/artifacts/command-history/{session}.md` and `{session}.sh`.\n"
        f"- Logs: `~/None/tmp/ctrlui/{session}/logs/`.\n"
        f"- Backup: `~/None/backup/ctrlui/{session}/`.\n"
        "- Runtime status: GENERATED; awaiting Bosz output review.\n"
        "- Product technical configuration remains Pending.\n"
    )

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
PY

# ==================== Report ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"

printf '\nREPORT | STAGE_RESULTS:\n'
cat "$LOG_DIR/stage-results.txt"

printf '\nREPORT | DEPENDENCY_DECISION:\n'
cat "$LOG_DIR/dependency-decision.txt"

printf '\nREPORT | MANIFEST_MERGER_PERMISSION_PROVENANCE:\n'
FINAL_MANIFEST_REPORT="$(find "$SRC/app/build/outputs" -type f \
  -name 'manifest-merger-debug-report.txt' -print -quit 2>/dev/null || true)"

if [[ -n "$FINAL_MANIFEST_REPORT" ]]; then
  grep -n -A12 -B2 \
    'uses-permission#android.permission.ACCESS_NETWORK_STATE' \
    "$FINAL_MANIFEST_REPORT" || true
else
  printf 'MANIFEST_REPORT=NOT_FOUND\n'
fi

printf '\nREPORT | WORKMANAGER_DEPENDENCY_INSIGHT:\n'
grep -n -A8 -B4 -i 'androidx.work' \
  "$LOG_DIR/manifest-dependency-diagnosis.log" || true

printf '\nREPORT | APK_PERMISSIONS:\n'
find "$SRC/app/build/outputs/apk" -type f -name '*.apk' -print0 2>/dev/null |
while IFS= read -r -d '' apk; do
  printf '\nAPK=%s\n' "$apk"
  "$AAPT2_BIN" dump permissions "$apk" 2>&1 |
    grep -E 'ACCESS_NETWORK_STATE|WAKE_LOCK|RECEIVE_BOOT_COMPLETED|FOREGROUND_SERVICE' ||
    true
done

printf '\nREPORT | BUILD_OUTPUTS:\n'
find "$SRC/app/build/outputs" -type f \
  \( -name '*.apk' -o -name '*.aab' -o -name 'mapping.txt' \) \
  -exec ls -lh {} \; 2>/dev/null || true

printf '\nREPORT | R8_EVIDENCE:\n'
grep -n -E -A3 -B3 \
  'minifyReleaseWithR8|BUILD SUCCESSFUL|BUILD FAILED|UP-TO-DATE' \
  "$LOG_DIR/explicit-r8.log" || true

printf '\nREPORT | KEYSTORE_INTEGRITY:\n'
KEYSTORE_HASH_AFTER="$(sha256sum "$KEYSTORE" | awk '{print $1}')"
printf 'KEYSTORE_HASH_BEFORE=%s\n' "$KEYSTORE_HASH_BEFORE"
printf 'KEYSTORE_HASH_AFTER=%s\n' "$KEYSTORE_HASH_AFTER"
if [[ "$KEYSTORE_HASH_BEFORE" == "$KEYSTORE_HASH_AFTER" ]]; then
  printf 'KEYSTORE_UNCHANGED=PASS\n'
else
  printf 'KEYSTORE_UNCHANGED=FAIL\n'
fi

printf '\nREPORT | LOG_FILES:\n'
find "$LOG_DIR" -maxdepth 1 -type f -print | sort

printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh" \
  "$APP_GRADLE (temporary project only)"

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh" \
  "$APP_GRADLE"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=AWAITING_RUNTIME_OUTPUT_REVIEW\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
