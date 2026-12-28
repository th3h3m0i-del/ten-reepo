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
EVIDENCE_ROOT="$SOURCE_ROOT/artifacts/runtime-evidence"
EVIDENCE_DIR="$EVIDENCE_ROOT/$SESSION"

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
mkdir -p "$EVIDENCE_DIR"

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

  # Archive the Gradle-only stage log, including failed stages.
  evidence_tmp="$EVIDENCE_DIR/.build-$label.log.tmp.$$"
  cp -- "$log" "$evidence_tmp"
  mv -f -- "$evidence_tmp" "$EVIDENCE_DIR/build-$label.log"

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

  if ! env -u LD_PRELOAD -u LD_AUDIT "$ZIPALIGN_BIN" -c -v 4 "$apk" \
      > "$log_prefix-zipalign.log" 2>&1; then
    warn "APK_ZIPALIGN=FAIL PATH=$apk"
    cat "$log_prefix-zipalign.log" >&2
    OVERALL_FAIL=1
    return 1
  fi

  if env -u LD_PRELOAD -u LD_AUDIT "$APKSIGNER_BIN" verify --verbose --print-certs "$apk" \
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

  env -u LD_PRELOAD -u LD_AUDIT "$AAPT2_BIN" dump badging "$apk" \
    > "$log_prefix-badging.log" 2>&1 || {
      warn "APK_BADGING=FAIL PATH=$apk"
      OVERALL_FAIL=1
      return 1
    }

  env -u LD_PRELOAD -u LD_AUDIT "$AAPT2_BIN" dump permissions "$apk" \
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

  if env -u LD_PRELOAD -u LD_AUDIT jarsigner -verify -verbose -certs "$aab" \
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
printf 'RUNTIME_EVIDENCE_DIR=%s\n' "$EVIDENCE_DIR"

printf '\nSTAGE_RESULTS:\n'
cat "$RESULTS"

printf '\nBUILD_OUTPUTS:\n'
find "$SOURCE_ROOT/app/build/outputs" -type f \
  \( -name '*.apk' -o -name '*.aab' -o -name 'mapping.txt' \) \
  -exec ls -lh {} \; 2>/dev/null || true

printf '\nRUNTIME_EVIDENCE_LOGS:\n'
find "$EVIDENCE_DIR" -maxdepth 1 -type f -name 'build-*.log' -print | sort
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
