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

# ==================== SETUP ====================
SESSION="20261227-CTRLUI-BUILD-ORCHESTRATOR-01"
CLOUD_BASELINE="558dc60c48781beb8bbfbac933297e805b6e2d5a"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$1"
    exit 1
  }
}

for t in realpath git bash date mkdir chmod cp mv rm mktemp \
         python3 cat stat sha256sum; do
  need "$t"
done

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"

OLD_SCRIPT="$SOURCE_ROOT/build.sh"
NEW_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
APP_GRADLE="$SOURCE_ROOT/app/build.gradle.kts"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
TMP_DIR="$HOME/None/tmp/ctrlui/$SESSION"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

[[ -d "$GIT_ROOT" && ! -L "$GIT_ROOT" ]]
[[ -d "$SOURCE_ROOT" && ! -L "$SOURCE_ROOT" ]]
[[ -f "$OLD_SCRIPT" && ! -L "$OLD_SCRIPT" ]]
[[ -f "$APP_GRADLE" && ! -L "$APP_GRADLE" ]]
[[ -f "$PROGRESS" && ! -L "$PROGRESS" ]]
[[ ! -e "$NEW_SCRIPT" ]]
[[ ! -e "$HISTORY_MD" && ! -e "$HISTORY_SH" ]]

BASELINE="$(git -C "$GIT_ROOT" rev-parse HEAD)"
BRANCH="$(git -C "$GIT_ROOT" branch --show-current)"
COMMAND_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | LOCAL_BASELINE=%s\n' "$BASELINE"
printf 'SETUP | BRANCH=%s\n' "$BRANCH"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | OLD_SCRIPT=%s\n' "$OLD_SCRIPT"
printf 'SETUP | NEW_SCRIPT=%s\n' "$NEW_SCRIPT"
printf 'SETUP | APP_GRADLE=%s\n' "$APP_GRADLE"

# ==================== MUTATE ====================
for p in \
  "$HOME/None/backup" \
  "$HOME/None/backup/ctrlui" \
  "$BACKUP_DIR" \
  "$HOME/None/tmp/ctrlui" \
  "$TMP_DIR" \
  "$SOURCE_ROOT/artifacts" \
  "$HISTORY_DIR"; do
  [[ ! -L "$p" ]] || {
    printf 'MUTATE | REFUSE_SYMLINK=%s\n' "$p"
    exit 1
  }
  mkdir -p "$p"
done

chmod 700 "$BACKUP_DIR" "$TMP_DIR"

cp -p "$OLD_SCRIPT" "$BACKUP_DIR/build.sh.before"
cp -p "$APP_GRADLE" "$BACKUP_DIR/app.build.gradle.kts.before"

SCRIPT_TMP="$(mktemp "$SOURCE_ROOT/.ctrlui-build.atomic.XXXXXX")"

cat > "$SCRIPT_TMP" <<'CTRLUI_BUILD_SCRIPT'
#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# CtrlUi Build Orchestrator
# Source root: directory containing this script.
# Build stack is pinned to the approved CtrlUi compatibility baseline.

# ==================== SETUP ====================
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
SOURCE_ROOT="$SCRIPT_DIR"
GIT_ROOT="$(git -C "$SOURCE_ROOT" rev-parse --show-toplevel)"

SESSION="$(date -u +%Y%m%dT%H%M%SZ)-$$"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
LOG_DIR="$RUN_DIR/logs"
RESULTS="$RUN_DIR/stage-results.txt"

BUILD_TOOLS_VERSION="${CTRLUI_BUILD_TOOLS_VERSION:-37.0.0}"
PLATFORM_API="${CTRLUI_PLATFORM_API:-37.2}"
GRADLE_REQUIRED="9.9.4"
JAVA_REQUIRED="21"

SDK_ROOT="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/android-sdk}}"
JAVA_HOME="${JAVA_HOME:-${PREFIX:-}/lib/jvm/java-21-openjdk}"

MODE="debug"
CHECK_ONLY=0
FRESH=0
EXTRA_ARGS=()
OVERALL_FAIL=0
LAST_STAGE_RC=0

info() { printf '[INFO] %s\n' "$*"; }
ok()   { printf '[OK] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*" >&2; }
die()  { printf '[FAIL] %s\n' "$*" >&2; exit 2; }

need_cmd() {
  local item
  for item in "$@"; do
    command -v "$item" >/dev/null 2>&1 ||
      die "Thiếu công cụ bắt buộc: $item"
  done
}

usage() {
  cat <<'USAGE'
CtrlUi Build Orchestrator

Cách dùng:
  ./ctrlui-build.sh --check
  ./ctrlui-build.sh debug
  ./ctrlui-build.sh test
  ./ctrlui-build.sh release
  ./ctrlui-build.sh bundle
  ./ctrlui-build.sh r8
  ./ctrlui-build.sh all

Chế độ:
  --check   Kiểm tra toolchain và AAPT2, không build.
  debug     Build APK Debug và hậu kiểm.
  test      Chạy :app:testDebugUnitTest.
  release   Build Release APK và hậu kiểm.
  bundle    Build Release AAB và hậu kiểm.
  r8        Chạy fresh :app:minifyReleaseWithR8 và kiểm tra mapping.
  all       Debug → Unit Test → Release APK → Release AAB → Fresh R8.

Tùy chọn:
  --fresh   Buộc Gradle chạy lại task bằng --rerun-tasks.
  --        Truyền các tham số tiếp theo trực tiếp cho Gradle.

Không tự cài SDK/JDK/Gradle, không cài APK, không sửa Source nghiệp vụ.
USAGE
}

while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --help|-h) usage; exit 0 ;;
    --check) CHECK_ONLY=1; shift ;;
    --fresh) FRESH=1; shift ;;
    debug|test|release|bundle|r8|all)
      MODE="$1"
      shift
      ;;
    --)
      shift
      while [[ "$#" -gt 0 ]]; do
        EXTRA_ARGS+=("$1")
        shift
      done
      ;;
    *)
      die "Tham số không hợp lệ: $1"
      ;;
  esac
done

need_cmd realpath git date mkdir chmod find sort head sed grep \
  file env java timeout sha256sum unzip zipalign

[[ -d "$SOURCE_ROOT" ]] || die "Không tìm thấy Source root."
[[ -f "$SOURCE_ROOT/settings.gradle.kts" ]] ||
  die "Không tìm thấy settings.gradle.kts."
[[ -f "$SOURCE_ROOT/app/build.gradle.kts" ]] ||
  die "Không tìm thấy app/build.gradle.kts."

[[ -d "$SDK_ROOT" ]] || die "Không tìm thấy Android SDK: $SDK_ROOT"
[[ -x "$JAVA_HOME/bin/java" ]] ||
  die "Không tìm thấy JDK tại: $JAVA_HOME"

BT_DIR="$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION"
PLATFORM_DIR="$SDK_ROOT/platforms/android-$PLATFORM_API"

[[ -d "$BT_DIR" ]] || die "Thiếu Build Tools: $BT_DIR"
[[ -f "$PLATFORM_DIR/android.jar" ]] ||
  die "Thiếu Android platform: $PLATFORM_DIR/android.jar"

AAPT_BIN="$BT_DIR/aapt"
AAPT2_BIN="$BT_DIR/aapt2"
ZIPALIGN_BIN="$BT_DIR/zipalign"
APKSIGNER_BIN="$BT_DIR/apksigner"

for item in "$AAPT_BIN" "$AAPT2_BIN" "$ZIPALIGN_BIN" "$APKSIGNER_BIN"; do
  [[ -x "$item" ]] || die "Thiếu executable: $item"
done

is_arm64_elf() {
  local description
  description="$(file -Lb "$1" 2>/dev/null || true)"
  [[ "$description" == *"ARM aarch64"* ]]
}

for item in "$AAPT_BIN" "$AAPT2_BIN" "$ZIPALIGN_BIN"; do
  is_arm64_elf "$item" ||
    die "Executable không phải ELF ARM64: $item"
done

GRADLE_BIN=""

if [[ -x "$SOURCE_ROOT/gradlew" ]]; then
  GRADLE_BIN="$SOURCE_ROOT/gradlew"
else
  WRAPPER_CACHE="$HOME/.gradle/wrapper/dists/gradle-$GRADLE_REQUIRED-bin"
  if [[ -d "$WRAPPER_CACHE" ]]; then
    GRADLE_BIN="$(
      find "$WRAPPER_CACHE" -type f -path '*/bin/gradle' \
        -perm -u+x 2>/dev/null | head -n 1 || true
    )"
  fi

  if [[ -z "$GRADLE_BIN" ]]; then
    GRADLE_BIN="$(command -v gradle || true)"
  fi
fi

[[ -n "$GRADLE_BIN" && -x "$GRADLE_BIN" ]] ||
  die "Không tìm thấy Gradle $GRADLE_REQUIRED; không tự cài."

mkdir -p "$LOG_DIR"
chmod 700 "$RUN_DIR" "$LOG_DIR"

JAVA_VERSION="$(
  env -u LD_PRELOAD -u LD_AUDIT \
    "$JAVA_HOME/bin/java" -version 2>&1 | head -n 1
)"

GRADLE_VERSION="$(
  env -u LD_PRELOAD -u LD_AUDIT \
    "$GRADLE_BIN" --version 2>&1 |
    sed -n 's/^Gradle //p' | head -n 1
)"

[[ "$GRADLE_VERSION" == "$GRADLE_REQUIRED" ]] ||
  die "Sai Gradle version: yêu cầu $GRADLE_REQUIRED, nhận $GRADLE_VERSION."

[[ "$JAVA_VERSION" == *"version \"$JAVA_REQUIRED"* ]] ||
  die "JDK không đúng baseline: yêu cầu JDK $JAVA_REQUIRED, nhận $JAVA_VERSION."

export JAVA_HOME
export ANDROID_HOME="$SDK_ROOT"
export ANDROID_SDK_ROOT="$SDK_ROOT"
export PATH="$JAVA_HOME/bin:$BT_DIR:$PATH"

AAPT2_VERSION_LOG="$LOG_DIR/aapt2-version.log"
set +e
env -u LD_PRELOAD -u LD_AUDIT \
  "$AAPT2_BIN" version > "$AAPT2_VERSION_LOG" 2>&1
AAPT2_RC=$?
set -e

[[ "$AAPT2_RC" -eq 0 ]] || {
  cat "$AAPT2_VERSION_LOG" >&2
  die "SDK AAPT2 không khởi chạy được trong môi trường đã bỏ LD_PRELOAD/LD_AUDIT."
}

info "SESSION=$SESSION"
info "GIT_ROOT=$GIT_ROOT"
info "SOURCE_ROOT=$SOURCE_ROOT"
info "SDK_ROOT=$SDK_ROOT"
info "BUILD_TOOLS=$BUILD_TOOLS_VERSION"
info "PLATFORM=android-$PLATFORM_API"
info "JAVA=$JAVA_HOME ($JAVA_VERSION)"
info "GRADLE=$GRADLE_BIN ($GRADLE_VERSION)"
info "AAPT2=$AAPT2_BIN"
info "AAPT2_ENV=LD_PRELOAD_CLEARED;LD_AUDIT_CLEARED"
info "MODE=$MODE"

if [[ "$CHECK_ONLY" -eq 1 ]]; then
  cat "$AAPT2_VERSION_LOG"
  ok "CTRLUI_TOOLCHAIN_CHECK=PASS"
  printf 'CTRLUI_AAPT2=%s\n' "$AAPT2_BIN"
  printf 'CTRLUI_GRADLE=%s\n' "$GRADLE_BIN"
  printf 'CTRLUI_RUN_DIR=%s\n' "$RUN_DIR"
  exit 0
fi

: > "$RESULTS"

run_gradle_stage() {
  local label="$1"
  shift

  local log="$LOG_DIR/$label.log"
  local rc=0
  local -a rerun_args=()

  if [[ "$FRESH" -eq 1 || "$label" == "r8" ]]; then
    rerun_args+=(--rerun-tasks)
  fi

  printf '\n[STAGE] %s\n' "$label"

  set +e
  (
    cd "$SOURCE_ROOT"
    env -u LD_PRELOAD -u LD_AUDIT \
      "$GRADLE_BIN" \
      -p "$SOURCE_ROOT" \
      "-Pandroid.aapt2FromMavenOverride=$AAPT2_BIN" \
      --no-daemon \
      --console=plain \
      --stacktrace \
      "${rerun_args[@]}" \
      "${EXTRA_ARGS[@]}" \
      "$@"
  ) > "$log" 2>&1
  rc=$?
  set -e

  LAST_STAGE_RC="$rc"
  printf '%s | EXIT=%s | LOG=%s\n' "$label" "$rc" "$log"
  printf '%s=%s\n' "$label" "$rc" >> "$RESULTS"

  if [[ "$rc" -eq 0 ]]; then
    ok "STAGE_$label=PASS"
  else
    warn "STAGE_$label=FAIL EXIT=$rc"
    tail -n 45 "$log" >&2 || true
    OVERALL_FAIL=1
  fi
}

verify_apk() {
  local variant="$1"
  local apk="$2"
  local log_prefix="$LOG_DIR/verify-$variant"

  [[ -s "$apk" ]] || {
    warn "APK_NOT_FOUND=$apk"
    OVERALL_FAIL=1
    return 1
  }

  if ! "$ZIPALIGN_BIN" -c -v 4 "$apk" \
      > "$log_prefix-zipalign.log" 2>&1; then
    warn "APK_ZIPALIGN=FAIL PATH=$apk"
    cat "$log_prefix-zipalign.log" >&2
    OVERALL_FAIL=1
    return 1
  fi

  if "$APKSIGNER_BIN" verify --verbose --print-certs "$apk" \
      > "$log_prefix-signature.log" 2>&1; then
    printf 'APK_SIGNATURE_%s=VERIFIED\n' "$variant"
  elif [[ "$variant" == "debug" ]]; then
    warn "DEBUG_APK_SIGNATURE=FAIL"
    cat "$log_prefix-signature.log" >&2
    OVERALL_FAIL=1
    return 1
  else
    printf 'APK_SIGNATURE_%s=NOT_VERIFIED (Release chưa cấu hình signing)\n' "$variant"
  fi

  "$AAPT2_BIN" dump badging "$apk" \
    > "$log_prefix-badging.log" 2>&1 || {
      warn "APK_BADGING=FAIL PATH=$apk"
      OVERALL_FAIL=1
      return 1
    }

  "$AAPT2_BIN" dump permissions "$apk" \
    > "$log_prefix-permissions.log" 2>&1 || {
      warn "APK_PERMISSION_DUMP=FAIL PATH=$apk"
      OVERALL_FAIL=1
      return 1
    }

  ok "APK_STRUCTURE_$variant=PASS"
  printf 'APK_PATH=%s\n' "$apk"
  printf 'APK_SIZE=%s\n' "$(stat -c '%s' "$apk")"
  sha256sum "$apk"
  printf 'APK_PERMISSIONS_LOG=%s\n' "$log_prefix-permissions.log"
}

find_release_apk() {
  local signed="$SOURCE_ROOT/app/build/outputs/apk/release/app-release.apk"
  local unsigned="$SOURCE_ROOT/app/build/outputs/apk/release/app-release-unsigned.apk"

  if [[ -s "$signed" ]]; then
    printf '%s\n' "$signed"
  elif [[ -s "$unsigned" ]]; then
    printf '%s\n' "$unsigned"
  else
    return 1
  fi
}

verify_aab() {
  local aab="$SOURCE_ROOT/app/build/outputs/bundle/release/app-release.aab"
  local log="$LOG_DIR/verify-aab.log"

  [[ -s "$aab" ]] || {
    warn "AAB_NOT_FOUND=$aab"
    OVERALL_FAIL=1
    return 1
  }

  unzip -tq "$aab" > "$log" 2>&1 || {
    warn "AAB_ARCHIVE=FAIL"
    cat "$log" >&2
    OVERALL_FAIL=1
    return 1
  }

  local entries
  entries="$(unzip -Z1 "$aab")"

  for required in \
    BundleConfig.pb \
    base/manifest/AndroidManifest.xml \
    base/resources.pb; do
    if ! printf '%s\n' "$entries" | grep -Fxq "$required"; then
      warn "AAB_MISSING_ENTRY=$required"
      OVERALL_FAIL=1
      return 1
    fi
  done

  if ! printf '%s\n' "$entries" |
      grep -Eq '^base/dex/classes([0-9]+)?\.dex$'; then
    warn "AAB_BASE_DEX=NOT_FOUND"
    OVERALL_FAIL=1
    return 1
  fi

  if jarsigner -verify -verbose -certs "$aab" \
      > "$LOG_DIR/verify-aab-signature.log" 2>&1; then
    printf 'AAB_SIGNATURE=VERIFIED\n'
  else
    printf 'AAB_SIGNATURE=NOT_VERIFIED (Release chưa cấu hình signing)\n'
  fi

  ok "AAB_STRUCTURE=PASS"
  printf 'AAB_PATH=%s\n' "$aab"
  printf 'AAB_SIZE=%s\n' "$(stat -c '%s' "$aab")"
  sha256sum "$aab"
}

verify_r8() {
  local mapping="$SOURCE_ROOT/app/build/outputs/mapping/release/mapping.txt"

  [[ -s "$mapping" ]] || {
    warn "R8_MAPPING=NOT_FOUND_OR_EMPTY"
    OVERALL_FAIL=1
    return 1
  }

  ok "R8_MAPPING=FOUND"
  printf 'R8_MAPPING_PATH=%s\n' "$mapping"
  printf 'R8_MAPPING_SIZE=%s\n' "$(stat -c '%s' "$mapping")"
  sha256sum "$mapping"
}

run_debug() {
  run_gradle_stage debug :app:assembleDebug
  if [[ "$LAST_STAGE_RC" -eq 0 ]]; then
    verify_apk debug \
      "$SOURCE_ROOT/app/build/outputs/apk/debug/app-debug.apk"
  fi
}

run_test() {
  run_gradle_stage unit-test :app:testDebugUnitTest
}

run_release() {
  run_gradle_stage release :app:assembleRelease
  if [[ "$LAST_STAGE_RC" -eq 0 ]]; then
    local apk
    apk="$(find_release_apk || true)"
    if [[ -n "$apk" ]]; then
      verify_apk release "$apk"
    else
      warn "RELEASE_APK=NOT_FOUND"
      OVERALL_FAIL=1
    fi
  fi
}

run_bundle() {
  run_gradle_stage bundle :app:bundleRelease
  if [[ "$LAST_STAGE_RC" -eq 0 ]]; then
    verify_aab
  fi
}

run_r8() {
  run_gradle_stage r8 :app:minifyReleaseWithR8
  if [[ "$LAST_STAGE_RC" -eq 0 ]]; then
    verify_r8
  fi
}

case "$MODE" in
  debug)
    run_debug
    ;;
  test)
    run_test
    ;;
  release)
    run_release
    ;;
  bundle)
    run_bundle
    ;;
  r8)
    run_r8
    ;;
  all)
    run_debug
    run_test
    run_release
    run_bundle
    run_r8
    ;;
esac

# ==================== REPORT ====================
printf '\n========== CTRLUI BUILD REPORT ==========\n'
printf 'SESSION=%s\n' "$SESSION"
printf 'MODE=%s\n' "$MODE"
printf 'SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'RUN_DIR=%s\n' "$RUN_DIR"

printf '\nSTAGE_RESULTS:\n'
cat "$RESULTS"

printf '\nBUILD_OUTPUTS:\n'
find "$SOURCE_ROOT/app/build/outputs" -type f \
  \( -name '*.apk' -o -name '*.aab' -o -name 'mapping.txt' \) \
  -exec ls -lh {} \; 2>/dev/null || true

printf '\nLOG_FILES:\n'
find "$LOG_DIR" -maxdepth 1 -type f -print | sort

printf '\nGIT_STATUS:\n'
git -C "$GIT_ROOT" status -s

printf '\nGIT_DIFF_STAT:\n'
git -C "$GIT_ROOT" diff HEAD --stat

if [[ "$OVERALL_FAIL" -eq 0 ]]; then
  ok "CTRLUI_BUILD_PIPELINE=PASS"
  exit 0
fi

warn "CTRLUI_BUILD_PIPELINE=FAIL"
exit 1
CTRLUI_BUILD_SCRIPT

chmod 755 "$SCRIPT_TMP"
mv -f "$SCRIPT_TMP" "$NEW_SCRIPT"

python3 - "$APP_GRADLE" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")

needle = """    buildFeatures {
        compose = true
    }
"""

replacement = needle + """
    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
"""

if text.count(needle) != 1:
    raise SystemExit("MUTATE | STOP: buildFeatures block không khớp Source baseline.")

if "isMinifyEnabled" in text or "buildTypes {" in text:
    raise SystemExit("MUTATE | STOP: buildTypes/Minify đã tồn tại; không tự ghi đè.")

updated = text.replace(needle, replacement, 1)

fd, candidate = tempfile.mkstemp(
    prefix=".app-build.atomic.",
    dir=str(path.parent)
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

print("MUTATE | RELEASE_R8_ENABLED")
print("MUTATE | RESOURCE_SHRINKING_ENABLED")
PY

rm -f "$OLD_SCRIPT"

cp -p "$COMMAND_SOURCE" "$HISTORY_SH"
chmod 700 "$HISTORY_SH"

cat > "$HISTORY_MD" <<EOF
# $SESSION

- Status: GENERATED — chờ Bosz chạy và gửi output.
- Repository: th3h3m0i-del/ten-reepo.
- Branch: $BRANCH.
- Cloud baseline: $CLOUD_BASELINE.
- Local baseline trước mutate: $BASELINE.
- Objective: thay build.sh bằng ctrlui-build.sh và chuẩn hóa build pipeline riêng cho CtrlUi.
- Scope:
  - Rename và viết lại build orchestrator theo Source root CtrlUi.
  - Pin Gradle 9.9.4, JDK 21, Build Tools 37.0.0, platform android-37.2.
  - Dùng SDK AAPT2 override; bỏ LD_PRELOAD và LD_AUDIT khỏi tiến trình Gradle/AAPT2.
  - Bổ sung Debug, Unit Test, Release APK, Release AAB, fresh R8 và hậu kiểm artifact.
  - Bật minify và resource shrinking cho Release variant.
  - Không tự cài tool, không cài APK, không đổi dependency/version, không sửa nghiệp vụ.
- Files changed:
  - ctrlui/build.sh: renamed and replaced by ctrlui/ctrlui-build.sh.
  - ctrlui/app/build.gradle.kts: enable Release R8/resource shrinking.
- Backups:
  - $BACKUP_DIR/build.sh.before
  - $BACKUP_DIR/app.build.gradle.kts.before
- Build logs: generated under ~/None/tmp/ctrlui/<build-session>/logs/.
- Exact executable: $SESSION.sh.
- Runtime status: GENERATED — chưa có bằng chứng build/test sau thay đổi.
- Cloud status: LOCAL ONLY — chờ Bosz đồng bộ.
EOF

# ==================== REPORT ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | OLD_SCRIPT=REMOVED_AFTER_BACKUP\n'
printf 'REPORT | NEW_SCRIPT=%s\n' "$NEW_SCRIPT"
printf 'REPORT | RELEASE_R8=ENABLED\n'

printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  ctrlui/build.sh \
  ctrlui/ctrlui-build.sh \
  ctrlui/app/build.gradle.kts \
  "ctrlui/artifacts/command-history/$SESSION.md" \
  "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$NEW_SCRIPT" \
  "$APP_GRADLE" \
  "$HISTORY_MD" \
  "$HISTORY_SH" \
  "$BACKUP_DIR/build.sh.before" \
  "$BACKUP_DIR/app.build.gradle.kts.before"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=GENERATED_AWAITING_RUNTIME_OUTPUT\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
