#!/data/data/com.termux/files/usr/bin/bash
# cc-build.sh: build chuẩn cho ceiling-canvas. Trỏ vào ~/android-build, không sửa nó.
set -u
set -o pipefail

H="${HOME:-/data/data/com.termux/files/home}"
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
JAVA_HOME="${JAVA_HOME:-$PREFIX/lib/jvm/java-21-openjdk}"
SDK_ROOT="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$H/android-sdk}}"
GRADLE_BIN="${CC_GRADLE_BIN:-$PREFIX/bin/gradle}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
PROJ="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"
PKG="dev.bosz.ceilingcanvas"
TMB="$H/None/tmp/ceiling-canvas"
PLATFORM_DIR=""; BUILD_TOOLS=""; AAPT2=""
PLATFORM_VERSION=""; BUILD_TOOLS_VERSION=""
COLD_MS_MAX="${CC_COLD_MS_MAX:-500}"
RUNS=1; ALLOW_DRIFT=0; SERIAL=""; APK=""; APK_SHA=""; ABH=""
TESTS_RUN=""; TESTS_FAILED=""; TESTS_ERRORS=""; TESTS_SKIPPED=""; TEST_REPORTS=""; COLD_MED=""; UI_DRIVER=""; UI_SRC=""
EXTRA=(); RESULT="PASS"; STAGE="init"; NEED_SKEL=0
RAW_BUILD_LOG_TEST=""; RAW_BUILD_LOG_DEBUG=""

say()  { printf '%s\n' "$*"; }
pass() { say "PASS    | $*"; }
warn() { say "WARN    | $*"; }
unk()  { say "UNKNOWN | $*"; [ "$RESULT" = "PASS" ] && RESULT="UNKNOWN"; return 0; }
usage() {
  cat <<'U'
Dùng: cc-build.sh <check|test|debug|install|smoke|all> [tùy chọn] [-- gradle-args]
  --project DIR     mặc định tự xác định từ vị trí scripts/cc-build.sh
  --serial IP:PORT  mặc định dò động thiết bị :5555
  --apk FILE        install/smoke: APK cần cài (mặc định lấy từ lần build PASS gần nhất)
  --runs N          số lần đo khởi động nguội (mặc định 1)
U
}
finish() {
  if [ "$RESULT" = "PASS" ] && [ -n "$APK" ]; then
    local pointer="$TMB/.last.tmp.$$"
    if ! printf '%s\n' "$SES" > "$pointer"; then
      RESULT="FAIL"
      rm -f "$pointer"
      say "FAIL | pointer write failed"
    elif ! python3 -c 'import os,sys; os.replace(sys.argv[1],sys.argv[2])' "$pointer" "$TMB/last"; then
      RESULT="FAIL"
      rm -f "$pointer"
      say "FAIL | pointer update failed"
    fi
  fi
  {
    echo "RESULT=$RESULT"; echo "STAGE=$STAGE"; echo "TIME=$(date '+%F %T %z')"
    echo "PROJECT=$PROJ"; echo "TOOLCHAIN=$JAVA_HOME|$SDK_ROOT|$GRADLE_BIN"; echo "APK=$APK"; echo "APK_SHA256=$APK_SHA"
    echo "RAW_BUILD_LOG_TEST=$RAW_BUILD_LOG_TEST"
    echo "RAW_BUILD_LOG_DEBUG=$RAW_BUILD_LOG_DEBUG"
    echo "TESTS_RUN=$TESTS_RUN"; echo "TESTS_FAILED=$TESTS_FAILED"; echo "TESTS_ERRORS=$TESTS_ERRORS"; echo "TESTS_SKIPPED=$TESTS_SKIPPED"; echo "TEST_REPORTS=$TEST_REPORTS"
    echo "COLD_START_MS_MEDIAN=$COLD_MED"; echo "UI_CHECK=${UI_DRIVER}:${UI_SRC}"; echo "SESSION_DIR=$SES"
  } > "$SES/summary.env"
  say "CC_RESULT=$RESULT STAGE=$STAGE SESSION=$SES"
  case "$RESULT" in PASS) exit 0 ;; UNKNOWN) exit 3 ;; *) exit 1 ;; esac
}
fail() { say "FAIL    | $*"; RESULT="FAIL"; finish; }

snapshot_src() {
  (cd "$PROJ" && find . -type f -not -path './.git/*' -not -path '*/build/*' \
    -not -path './.gradle/*' -not -path './.kotlin/*' -print0 | sort -z | xargs -0 -r sha256sum) > "$1" 2>&1
}
need_adb() {
  command -v adb >/dev/null 2>&1 || fail "thiếu adb"
  [ -n "$SERIAL" ] || SERIAL="$(adb devices 2>/dev/null | awk 'NR>1 && $2=="device" && $1 ~ /:5555$/ {print $1; exit}')"
  [ -n "$SERIAL" ] || SERIAL="$(adb devices 2>/dev/null | awk 'NR>1 && $2=="device" {print $1; exit}')"
  if [ -z "$SERIAL" ]; then unk "không có thiết bị adb ở trạng thái device"; finish; fi
  say "ADB_SERIAL=$SERIAL"
}

setup_toolchain() {
  local tool desc
  command -v file >/dev/null 2>&1 || fail "thiếu file"
  command -v grep >/dev/null 2>&1 || fail "thiếu grep"
  command -v sort >/dev/null 2>&1 || fail "thiếu sort"
  command -v sha256sum >/dev/null 2>&1 || fail "thiếu sha256sum"
  command -v realpath >/dev/null 2>&1 || fail "thiếu realpath"

  JAVA_HOME="$(realpath -e "$JAVA_HOME")"
  SDK_ROOT="$(realpath -e "$SDK_ROOT")"
  GRADLE_BIN="$(command -v "$GRADLE_BIN")"
  GRADLE_BIN="$(realpath -e "$GRADLE_BIN")"

  [ -x "$JAVA_HOME/bin/java" ] || fail "thiếu Java: $JAVA_HOME/bin/java"
  [ -x "$JAVA_HOME/bin/javac" ] || fail "thiếu javac: $JAVA_HOME/bin/javac"
  [ -x "$GRADLE_BIN" ] || fail "Gradle không thực thi được: $GRADLE_BIN"

  export JAVA_HOME
  export ANDROID_HOME="$SDK_ROOT"
  export ANDROID_SDK_ROOT="$SDK_ROOT"
  export PATH="$JAVA_HOME/bin:$PREFIX/bin:$PATH"

  PLATFORM_VERSION="$(
    find "$SDK_ROOT/platforms" -mindepth 1 -maxdepth 1 \
      -type d -name 'android-*' -exec basename {} \; 2>/dev/null |
      sort -V | tail -n 1
  )"
  BUILD_TOOLS_VERSION="$(
    find "$SDK_ROOT/build-tools" -mindepth 1 -maxdepth 1 \
      -type d -exec basename {} \; 2>/dev/null |
      sort -V | tail -n 1
  )"

  [ -n "$PLATFORM_VERSION" ] || fail "không tìm thấy Android SDK platform"
  [ -n "$BUILD_TOOLS_VERSION" ] || fail "không tìm thấy Android Build Tools"

  PLATFORM_DIR="$SDK_ROOT/platforms/$PLATFORM_VERSION"
  BUILD_TOOLS="$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION"
  AAPT2="$BUILD_TOOLS/aapt2"

  [ -f "$PLATFORM_DIR/android.jar" ] || fail "thiếu android.jar: $PLATFORM_DIR"
  for tool in aapt aapt2 aidl zipalign; do
    [ -x "$BUILD_TOOLS/$tool" ] || fail "thiếu Build Tool: $tool"
    desc="$(file -Lb "$BUILD_TOOLS/$tool" 2>/dev/null || true)"
    printf '%s' "$desc" | grep -qi 'ARM aarch64' ||
      fail "Build Tool không phải ARM64: $BUILD_TOOLS/$tool"
  done
  for tool in d8 apksigner; do
    [ -x "$BUILD_TOOLS/$tool" ] || fail "thiếu Build Tool: $tool"
  done

  say "JAVA_HOME=$JAVA_HOME"
  say "ANDROID_SDK_ROOT=$ANDROID_SDK_ROOT"
  say "GRADLE_BIN=$GRADLE_BIN"
  say "RESOLVED_PLATFORM=$PLATFORM_VERSION"
  say "RESOLVED_BUILD_TOOLS=$BUILD_TOOLS_VERSION"
  say "AAPT2_OVERRIDE=$AAPT2"

  java -version 2>&1 | head -n 3
  "$GRADLE_BIN" --version | head -n 8
}

stage_check() {
  STAGE="check"; say "--- CHECK ---"
  setup_toolchain

  local mem disk code
  mem="$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)"
  disk="$(df -Pk "$H" | awk 'NR==2 {print int($4/1048576)}')"

  if [ "$mem" -lt 2500 ]; then fail "RAM trống ${mem}MB (<2500)"
  elif [ "$mem" -lt 3500 ]; then warn "RAM trống ${mem}MB (<3500)"
  else pass "RAM trống ${mem}MB"; fi

  if [ "$disk" -lt 5 ]; then fail "đĩa trống ${disk}GB (<5)"
  else pass "đĩa trống ${disk}GB"; fi

  code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 8 \
    https://dl.google.com/dl/android/maven2/androidx/core/core-ktx/maven-metadata.xml 2>/dev/null)"
  if [ "$code" = "200" ]; then pass "Google Maven truy cập được"
  else warn "Google Maven HTTP=${code:-none} (build đầu cần mạng)"; fi

  local CAT="$PROJ/gradle/libs.versions.toml"
  local GP="$PROJ/gradle.properties"
  local k v got

  if [ ! -f "$PROJ/settings.gradle.kts" ] || [ ! -f "$CAT" ]; then
    if [ "$NEED_SKEL" -eq 1 ]; then fail "chưa có khung project ($PROJ)"
    else unk "chưa có khung project, bỏ qua kiểm catalog"; fi
    return 0
  fi

  while read -r k v; do
    got="$(grep -E "^$k[[:space:]]*=" "$CAT" |
      head -n 1 | sed -E 's/^[^"]*"([^"]*)".*/\1/')"
    if [ -z "$got" ]; then warn "catalog thiếu $k (chốt $v)"
    elif [ "$got" = "$v" ]; then pass "catalog $k=$got"
    else fail "catalog lệch: $k=$got (chốt $v)"; fi
  done <<'E'
agp 9.5.3
kotlin 2.5.0
ksp 2.3.15
composeBom 2026.12.00
material3 1.5.0
navigation3 1.2.2
lifecycle 2.11.1
activity 1.13.0
room3 3.0.3
datastore 1.3.0
serialization 1.13.0
coroutines 1.11.0
collectionsImmutable 0.5.2
coil 3.7.0
litertlm 0.20.1
E

  for k in 'org.gradle.parallel=false' 'org.gradle.caching=true' \
    'kotlin.incremental=true' 'android.useAndroidX=true'; do
    if grep -qxF "$k" "$GP" 2>/dev/null; then pass "gradle.properties: $k"
    else fail "gradle.properties thiếu: $k"; fi
  done

  if grep -qE '^org\.gradle\.jvmargs=.*-Xmx3g' "$GP" 2>/dev/null; then
    pass "gradle.properties: -Xmx3g"
  else
    fail "gradle.properties thiếu -Xmx3g"
  fi
}


run_gradle_with_heartbeat() {
  local stage="$1"
  shift

  local interval="${CC_HEARTBEAT_SEC:-20}"
  local pid rc=0 started="$SECONDS" last=0 elapsed task=""
  local out_file="$SES/${stage}.gradle.out"

  case "$interval" in
    ''|*[!0-9]*) fail "CC_HEARTBEAT_SEC phải là số nguyên dương" ;;
  esac
  [ "$interval" -gt 0 ] || fail "CC_HEARTBEAT_SEC phải lớn hơn 0"

  : > "$out_file"
  say "GRADLE_START | stage=$stage heartbeat=${interval}s"

  "$@" > "$out_file" 2>&1 &
  pid=$!

  while kill -0 "$pid" 2>/dev/null; do
    task="$(grep '^> Task ' "$out_file" 2>/dev/null | tail -n 1 || true)"
    elapsed=$((SECONDS - started))
    if [ $((elapsed - last)) -ge "$interval" ]; then
      say "GRADLE_HEARTBEAT | stage=$stage elapsed=${elapsed}s task=${task:-starting}"
      last="$elapsed"
    fi
    sleep 2
  done

  wait "$pid" || rc=$?

  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      "> Task "*|*WARN*|*warning:*|*ERROR*|*error:*|*Exception*|\
      *FAIL*|*failed*|*BUILD\ SUCCESSFUL*|*BUILD\ FAILED*|*AAPT2*)
        say "$line"
        ;;
    esac
  done < "$out_file"

  elapsed=$((SECONDS - started))
  say "GRADLE_BUILD=$([ "$rc" -eq 0 ] && printf PASS || printf FAIL)"
  say "GRADLE_LOG=$out_file"
  say "GRADLE_EXIT | stage=$stage rc=$rc elapsed=${elapsed}s"
  return "$rc"
}

stage_test() {
  STAGE="test"
  say "--- TEST ---"
  local parser
  snapshot_src "$SES/src_before_t.txt"
  run_gradle_with_heartbeat test \
    "$GRADLE_BIN" -p "$PROJ" \
    "-Pandroid.aapt2FromMavenOverride=$AAPT2" \
    testDebugUnitTest --no-daemon --console=plain "${EXTRA[@]}" ||
    fail "Gradle test rc=$?"

  RAW_BUILD_LOG_TEST="$SES/test.gradle.out"
  [ -s "$RAW_BUILD_LOG_TEST" ] ||
    fail "raw Gradle log test rỗng"

  snapshot_src "$SES/src_after_t.txt"
  diff -q "$SES/src_before_t.txt" "$SES/src_after_t.txt" >/dev/null ||
    fail "test làm đổi source"

  find "$PROJ" -type f \
    -path '*/build/test-results/testDebugUnitTest/*.xml' \
    -print0 > "$SES/test-xml-files.list"

  if [ ! -s "$SES/test-xml-files.list" ]; then
    unk "Gradle thành công nhưng không có XML report testDebugUnitTest"
    return 0
  fi

  parser="$SES/parse-test-xml.py"
  cat > "$parser" <<'PYXML'
import sys
import xml.etree.ElementTree as ET

paths = [p for p in sys.stdin.buffer.read().split(b"\0") if p]
if not paths:
    print("XML_ERROR=no_new_xml_reports")
    raise SystemExit(2)

totals = {"tests": 0, "failures": 0, "errors": 0, "skipped": 0}
bad = []

def add_suite(node):
    for key in totals:
        value = node.attrib.get(key)
        if value is None:
            value = str(sum(1 for x in node.iter("testcase"))) if key == "tests" else "0"
        totals[key] += int(value)

for raw in paths:
    path = raw.decode()
    try:
        root = ET.parse(path).getroot()
        if root.tag == "testsuite":
            add_suite(root)
        elif root.tag == "testsuites":
            if any(k in root.attrib for k in totals):
                add_suite(root)
            else:
                suites = list(root.findall("testsuite"))
                if not suites:
                    raise ValueError("testsuites has no testsuite children")
                for suite in suites:
                    add_suite(suite)
        else:
            raise ValueError(f"unexpected root tag {root.tag!r}")
    except Exception as exc:
        bad.append(f"{path}: {exc}")

if bad:
    for item in bad:
        print("XML_ERROR=" + item)
    raise SystemExit(3)

print(f"TEST_REPORTS={len(paths)}")
print(f"TESTS_RUN={totals['tests']}")
print(f"TESTS_FAILED={totals['failures']}")
print(f"TESTS_ERRORS={totals['errors']}")
print(f"TESTS_SKIPPED={totals['skipped']}")
PYXML

  python3 "$parser" < "$SES/test-xml-files.list" > "$SES/test-counts.env" ||
    fail "XML report lỗi hoặc không hợp lệ"

  source "$SES/test-counts.env"
  say "TEST_REPORTS=$TEST_REPORTS TESTS_RUN=$TESTS_RUN TESTS_FAILED=$TESTS_FAILED TESTS_ERRORS=$TESTS_ERRORS TESTS_SKIPPED=$TESTS_SKIPPED"

  [ "$TESTS_RUN" -gt 0 ] || { unk "không có test case trong XML report"; return 0; }
  [ "$((TESTS_FAILED + TESTS_ERRORS))" -eq 0 ] ||
    fail "unit test có failures/errors: $TESTS_FAILED/$TESTS_ERRORS"

  pass "unit test: $TESTS_RUN chạy, 0 failures, 0 errors, skipped=$TESTS_SKIPPED"
}


verify_apk() {
  local apk="$1"
  local zout sout mout

  [ -s "$apk" ] || return 1
  say "APK=$apk (bytes=$(stat -c '%s' "$apk"))"

  zout="$("$BUILD_TOOLS/zipalign" -c -v 4 "$apk" 2>&1)" || {
    say "$zout"
    return 1
  }
  say "ZIPALIGN=PASS"

  sout="$("$BUILD_TOOLS/apksigner" verify --verbose --print-certs "$apk" 2>&1)" || {
    say "$sout"
    return 1
  }
  printf '%s\n' "$sout" |
    grep -E 'Verifies|Verified using|Number of signers|Signer #.*certificate (DN|SHA-256)' || true
  say "SIGNATURE=PASS"

  mout="$("$BUILD_TOOLS/aapt" dump badging "$apk" 2>&1)" || {
    say "$mout"
    return 1
  }
  printf '%s\n' "$mout" |
    grep -E "^package:|^sdkVersion:|^targetSdkVersion:|^native-code:|^application-label:" |
    head -n 8 || true

  grep -q "package: name='$PKG'" <<<"$mout" || {
    say "FAIL | package không phải $PKG"
    return 1
  }
  grep -q "^sdkVersion:'37'" <<<"$mout" || {
    say "FAIL | sdkVersion không phải 37"
    return 1
  }
  grep -q "^targetSdkVersion:'37'" <<<"$mout" || {
    say "FAIL | targetSdkVersion không phải 37"
    return 1
  }

  APK_SHA="$(sha256sum "$apk" | awk '{print $1}')"
  say "METADATA=PASS"
  say "ARTIFACT_VERIFY=PASS"
  say "SHA256=$APK_SHA"
}

stage_debug() {
  STAGE="debug"
  say "--- DEBUG ---"
  local rc=0 mine

  snapshot_src "$SES/src_before.txt"
  : > "$SES/.stamp_d"

  run_gradle_with_heartbeat debug \
    "$GRADLE_BIN" -p "$PROJ" \
    "-Pandroid.aapt2FromMavenOverride=$AAPT2" \
    :app:assembleDebug --no-daemon --console=plain "${EXTRA[@]}" || rc=$?

  [ "$rc" -eq 0 ] || fail "Gradle debug rc=$rc"

  RAW_BUILD_LOG_DEBUG="$SES/debug.gradle.out"
  [ -s "$RAW_BUILD_LOG_DEBUG" ] ||
    fail "raw Gradle log debug rỗng"

  APK="$(
    find "$PROJ" -path '*/build/outputs/apk/*.apk' -type f \
      -newer "$SES/.stamp_d" 2>/dev/null | sort | tail -n 1
  )"

  if [ -z "$APK" ]; then
    APK="$(
      find "$PROJ" -path '*/build/outputs/apk/*.apk' -type f \
        2>/dev/null | sort | tail -n 1
    )"
  fi

  [ -n "$APK" ] && [ -s "$APK" ] ||
    fail "không tìm thấy APK sau Gradle build"

  verify_apk "$APK" > "$SES/debug.verify.out" 2>&1 ||
    fail "xác minh APK thất bại"

  cat "$SES/debug.verify.out"

  if grep -m1 'native-code:' "$SES/debug.verify.out" |
    grep -qE 'x86|armeabi'; then
    warn "APK có ABI ngoài arm64-v8a"
  fi

  snapshot_src "$SES/src_after.txt"
  diff -q "$SES/src_before.txt" "$SES/src_after.txt" >/dev/null ||
    fail "build làm đổi source ngoài build/.gradle/.kotlin"

  pass "debug APK: $APK ($APK_SHA)"
}

stage_install() {
  STAGE="install"; say "--- INSTALL ---"
  local out
  need_adb
  if [ -z "$APK" ]; then
    local last_session=""
    if [ -d "$TMB/last" ]; then
      last_session="$TMB/last"
    elif [ -f "$TMB/last" ]; then
      last_session="$(cat "$TMB/last")"
    fi
    if [ -n "$last_session" ] && [ -f "$last_session/summary.env" ]; then
      APK="$(grep -m1 '^APK=' "$last_session/summary.env" | cut -d= -f2-)"
    fi
  fi
  [ -f "$APK" ] || fail "chưa có APK để cài (chạy debug trước hoặc dùng --apk)"
  out="$(timeout 120 adb -s "$SERIAL" install -r "$APK" 2>&1)"
  say "$out" | tail -n 3
  if grep -q '^Success' <<<"$out"; then pass "đã cài $PKG"; else fail "adb install không Success"; fi
}

ui_check() {
  local out urc info src fb
  UI_DRIVER=""; UI_SRC=""
  if command -v ui-auto >/dev/null 2>&1; then
    out="$(timeout 120 ui-auto --serial "$SERIAL" find --text "Ceiling Canvas" --exact --scroll 0 2>/dev/null)"; urc=$?
    info="$(UI_JSON="$out" python3 -c 'import os,json
try:
    d=json.loads(os.environ["UI_JSON"])
except Exception:
    print("PARSE_FAIL")
    raise SystemExit
if d.get("found"):
    m=d.get("match",{})
    s=d.get("stats",{})
    print("FOUND|%s|%s|%s|%s|%s"%(m.get("source"),m.get("center"),s.get("tree_driver"),s.get("vision_driver"),s.get("t_total_ms")))
elif "error" in d:
    print("ERROR|%s"%str(d.get("error"))[:120])
else:
    print("NOTFOUND|%s|%s"%(d.get("stop_reason"),d.get("scrolls_done")))
' 2>/dev/null)"
    case "$info" in
      FOUND\|*)
        src="$(cut -d'|' -f2 <<<"$info")"
        UI_DRIVER="ui-auto"; UI_SRC="$src"
        case "$src" in
          tree|fused) pass "UI hiển thị chữ Ceiling Canvas (ui-auto: nguồn=$src, tâm=$(cut -d'|' -f3 <<<"$info"), cây=$(cut -d'|' -f4 <<<"$info"), ảnh=$(cut -d'|' -f5 <<<"$info"), $(cut -d'|' -f6 <<<"$info") ms)" ;;
          *) warn "ui-auto chỉ thấy chữ bằng OCR (nguồn=$src), chữ không nằm trong cây trợ năng" ;;
        esac
        return 0 ;;
      NOTFOUND\|*)
        UI_DRIVER="ui-auto"; UI_SRC="notfound"
        fail "ui-auto không thấy chữ Ceiling Canvas (stop_reason=$(cut -d'|' -f2 <<<"$info"), scrolls_done=$(cut -d'|' -f3 <<<"$info"))" ;;
      *) say "INFO    | ui-auto không dùng được (rc=$urc, info=${info:-rỗng}), chuyển sang uiautomator exec-out" ;;
    esac
  else
    say "INFO    | không có ui-auto, dùng uiautomator exec-out"
  fi
  fb="$(timeout 20 adb -s "$SERIAL" exec-out uiautomator dump /dev/stdout 2>/dev/null | tr -d '\r')"
  UI_DRIVER="uiautomator"
  if grep -q 'text="Ceiling Canvas"' <<<"$fb"; then UI_SRC="tree"; pass "UI hiển thị chữ Ceiling Canvas (uiautomator exec-out dự phòng)"
  elif grep -q '<hierarchy' <<<"$fb"; then UI_SRC="notfound"; fail "UI có cây giao diện nhưng thiếu chữ Ceiling Canvas"
  else UI_SRC="none"; warn "không lấy được cây giao diện (ui-auto và uiautomator đều không dùng được)"; fi
}

fg_component() {
  adb -s "$SERIAL" shell "dumpsys window | grep mCurrentFocus" 2>/dev/null | tr -d '\r' \
    | sed -nE 's/.* ([A-Za-z0-9_.]+\/[A-Za-z0-9_.$]+)\}.*/\1/p' | head -n 1
}

stage_smoke() {
  STAGE="smoke"; say "--- SMOKE ---"
  local act T0 ms i meds="" pid crash lc total prev ui
  need_adb
  act="$(adb -s "$SERIAL" shell cmd package resolve-activity --brief -c android.intent.category.LAUNCHER "$PKG" 2>/dev/null | tr -d '\r' | tail -n 1)"
  case "$act" in */*) ;; *) fail "không resolve được activity launcher của $PKG" ;; esac
  prev="$(fg_component)"
  case "$prev" in ""|"$PKG"/*) prev="com.termux/com.termux.app.TermuxActivity" ;; esac
  say "FOREGROUND_TRƯỚC=$prev"
  T0="$(adb -s "$SERIAL" shell "date '+%m-%d %H:%M:%S.000'" | tr -d '\r')"
  for i in $(seq 1 "$RUNS"); do
    adb -s "$SERIAL" shell am force-stop "$PKG" >/dev/null 2>&1
    sleep 1
    ms="$(adb -s "$SERIAL" shell am start -W -n "$act" 2>&1 | tr -d '\r' | awk '/TotalTime:/ {print $2}')"
    [ -n "$ms" ] || fail "không đo được TotalTime lần $i"
    say "RUN $i: TotalTime=${ms}ms"; meds="$meds$ms"$'\n'
    sleep 2
    if [ "$i" -eq "$RUNS" ]; then
      ui_check
    fi
    adb -s "$SERIAL" shell am start -n "$prev" --activity-reorder-to-front >/dev/null 2>&1
    sleep 1
  done
  COLD_MED="$(printf '%s' "$meds" | sort -n | awk '{a[NR]=$1} END{if(NR) print a[int((NR+1)/2)]}')"
  pid="$(adb -s "$SERIAL" shell pidof "$PKG" 2>/dev/null | tr -d '\r')"
  if [ -n "$pid" ]; then pass "tiến trình còn sống (pid $pid)"; else fail "$PKG không còn sống sau khi mở"; fi
  lc="$(adb -s "$SERIAL" shell "logcat -d -t '$T0'" 2>/dev/null | tr -d '\r')"
  total="$(printf '%s\n' "$lc" | grep -c . || true)"
  crash="$(printf '%s\n' "$lc" | grep -cE "FATAL EXCEPTION|ANR in $PKG|Process: $PKG" || true)"
  if [ "${total:-0}" -le 0 ]; then unk "cửa sổ logcat rỗng, chưa xác nhận được 'không crash'"
  elif [ "${crash:-0}" -eq 0 ]; then pass "logcat không có crash/ANR ($total dòng đã kiểm)"
  else fail "logcat có $crash dòng crash/ANR"; fi
  adb -s "$SERIAL" shell dumpsys meminfo "$PKG" 2>/dev/null | tr -d '\r' | grep -E 'TOTAL' | head -n 2
  if [ "$COLD_MED" -le "$COLD_MS_MAX" ]; then pass "khởi động nguội trung vị ${COLD_MED}ms (<= ${COLD_MS_MAX})"
  else warn "khởi động nguội trung vị ${COLD_MED}ms (> ${COLD_MS_MAX})"; fi
}

MODE="${1:-}"
case "$MODE" in check|test|debug|install|smoke|all) shift ;; *) usage; exit 2 ;; esac
while [ "$#" -gt 0 ]; do
  case "$1" in
    --project) [ "$#" -ge 2 ] || { usage; exit 2; }; PROJ="$(realpath -m "$2")"; shift 2 ;;
    --serial)  [ "$#" -ge 2 ] || { usage; exit 2; }; SERIAL="$2"; shift 2 ;;
    --apk)     [ "$#" -ge 2 ] || { usage; exit 2; }; APK="$(realpath -m "$2")"; shift 2 ;;
    --runs)    [ "$#" -ge 2 ] || { usage; exit 2; }; RUNS="$2"; shift 2 ;;
    --) shift; EXTRA=("$@"); break ;;
    *) usage; exit 2 ;;
  esac
done
case "$RUNS" in ''|*[!0-9]*) usage; exit 2 ;; esac
case "$PROJ" in /sdcard|/sdcard/*|/storage|/storage/*) say "FAIL | không build trong shared storage"; exit 1 ;; esac
mkdir -p "$TMB" || { say "FAIL | không tạo được $TMB"; exit 1; }
SES="$(mktemp -d "$TMB/build_$(date +%Y%m%d_%H%M%S)_XXXXXX")" || { say "FAIL | mktemp"; exit 1; }
chmod 700 "$SES"

main() {
  say "CC-BUILD mode=$MODE project=$PROJ session=$SES time=$(date '+%F %T %z')"
  case "$MODE" in test|debug|all) NEED_SKEL=1 ;; esac
  case "$MODE" in
    check)   stage_check ;;
    test)    stage_check; stage_test ;;
    debug)   stage_check; stage_debug ;;
    install) stage_install ;;
    smoke)   stage_smoke ;;
    all)     stage_check; stage_test; stage_debug; stage_install; stage_smoke ;;
  esac
  finish
}
main 2>&1 | tee "$SES/run.log"
