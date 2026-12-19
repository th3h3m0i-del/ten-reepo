#!/data/data/com.termux/files/usr/bin/bash
# cc-build.sh: build chuẩn cho ceiling-canvas. Trỏ vào ~/android-build, không sửa nó.
set -u
set -o pipefail

H="${HOME:-/data/data/com.termux/files/home}"
AB_HOME="${AB_HOME:-$H/android-build}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
PROJ="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"
PKG="dev.bosz.ceilingcanvas"
TMB="$H/None/tmp/ceiling-canvas"
AB_PIN_HEAD="15a8d7c"
AB_PIN_BUILD="1adfd94f9f6b0df4848b8287806ea696c711b2a299c79448630bf81b7f190f70"
AB_PIN_COMMON="d8090a2ca0656a92abd740cf036530f46d38ffd6889f89c25bcba535a9df62c6"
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
  --allow-drift     cho phép android-build lệch bản ghim (chỉ cảnh báo)
U
}
finish() {
  {
    echo "RESULT=$RESULT"; echo "STAGE=$STAGE"; echo "TIME=$(date '+%F %T %z')"
    echo "PROJECT=$PROJ"; echo "AB_HEAD=$ABH"; echo "APK=$APK"; echo "APK_SHA256=$APK_SHA"
    echo "RAW_BUILD_LOG_TEST=$RAW_BUILD_LOG_TEST"
    echo "RAW_BUILD_LOG_DEBUG=$RAW_BUILD_LOG_DEBUG"
    echo "TESTS_RUN=$TESTS_RUN"; echo "TESTS_FAILED=$TESTS_FAILED"; echo "TESTS_ERRORS=$TESTS_ERRORS"; echo "TESTS_SKIPPED=$TESTS_SKIPPED"; echo "TEST_REPORTS=$TEST_REPORTS"
    echo "COLD_START_MS_MEDIAN=$COLD_MED"; echo "UI_CHECK=${UI_DRIVER}:${UI_SRC}"; echo "SESSION_DIR=$SES"
  } > "$SES/summary.env"
  if [ "$RESULT" = "PASS" ] && [ -n "$APK" ]; then ln -sfn "$SES" "$TMB/last"; fi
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

stage_check() {
  STAGE="check"; say "--- CHECK ---"
  [ -x "$AB_HOME/bin/ab-build.sh" ] || fail "thiếu $AB_HOME/bin/ab-build.sh"
  local dirty bsha csha drift=0 mem disk code chk
  ABH="$(git --no-pager -C "$AB_HOME" rev-parse --short HEAD 2>/dev/null)"
  dirty="$(git --no-pager -C "$AB_HOME" status --porcelain 2>/dev/null | wc -l)"
  bsha="$(sha256sum "$AB_HOME/bin/ab-build.sh" | cut -d' ' -f1)"
  csha="$(sha256sum "$AB_HOME/lib/common.sh" | cut -d' ' -f1)"
  [ "$ABH" = "$AB_PIN_HEAD" ] || { say "DRIFT   | android-build HEAD=$ABH (ghim $AB_PIN_HEAD)"; drift=1; }
  [ "$dirty" -eq 0 ] || { say "DRIFT   | android-build có $dirty file bẩn"; drift=1; }
  [ "$bsha" = "$AB_PIN_BUILD" ] || { say "DRIFT   | SHA256 ab-build.sh lệch"; drift=1; }
  [ "$csha" = "$AB_PIN_COMMON" ] || { say "DRIFT   | SHA256 common.sh lệch"; drift=1; }
  if [ "$drift" -eq 1 ]; then
    if [ "$ALLOW_DRIFT" -eq 1 ]; then warn "android-build lệch ghim (--allow-drift)"; else fail "android-build lệch bản đã ghim"; fi
  else pass "android-build đúng ghim (HEAD $ABH, SHA256 khớp)"; fi

  chk="$("$AB_HOME/bin/ab-build.sh" --check 2>&1)"
  if grep -q '^AB_BUILD_CHECK=PASS' <<<"$chk"; then pass "ab-build.sh --check"; else fail "ab-build.sh --check không PASS"; fi

  mem="$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)"
  disk="$(df -Pk "$H" | awk 'NR==2 {print int($4/1048576)}')"
  if [ "$mem" -lt 2500 ]; then fail "RAM trống ${mem}MB (<2500)"
  elif [ "$mem" -lt 3500 ]; then warn "RAM trống ${mem}MB (<3500)"; else pass "RAM trống ${mem}MB"; fi
  if [ "$disk" -lt 5 ]; then fail "đĩa trống ${disk}GB (<5)"; else pass "đĩa trống ${disk}GB"; fi
  code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 8 https://dl.google.com/dl/android/maven2/androidx/core/core-ktx/maven-metadata.xml 2>/dev/null)"
  if [ "$code" = "200" ]; then pass "Google Maven truy cập được"; else warn "Google Maven HTTP=${code:-none} (build đầu cần mạng)"; fi

  local CAT="$PROJ/gradle/libs.versions.toml" GP="$PROJ/gradle.properties" k v got
  if [ ! -f "$PROJ/settings.gradle.kts" ] || [ ! -f "$CAT" ]; then
    if [ "$NEED_SKEL" -eq 1 ]; then fail "chưa có khung project ($PROJ)"; else unk "chưa có khung project, bỏ qua kiểm catalog"; fi
    return 0
  fi
  while read -r k v; do
    got="$(grep -E "^$k[[:space:]]*=" "$CAT" | head -n 1 | sed -E 's/^[^"]*"([^"]*)".*/\1/')"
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
  for k in 'org.gradle.parallel=false' 'org.gradle.caching=true' 'kotlin.incremental=true' 'android.useAndroidX=true'; do
    if grep -qxF "$k" "$GP" 2>/dev/null; then pass "gradle.properties: $k"; else fail "gradle.properties thiếu: $k"; fi
  done
  if grep -qE '^org\.gradle\.jvmargs=.*-Xmx3g' "$GP" 2>/dev/null; then pass "gradle.properties: -Xmx3g"; else fail "gradle.properties thiếu -Xmx3g"; fi
}



run_gradle_with_heartbeat() {
  local stage="$1"
  shift
  local interval="${CC_HEARTBEAT_SEC:-20}"
  local pid rc=0 started="$SECONDS" last=0 elapsed task=""
  local task_file="$SES/${stage}.task.current"
  local raw_file="$SES/${stage}.raw-path"
  local out_file="$SES/${stage}.ab-build.out"

  case "$interval" in
    ''|*[!0-9]*) fail "CC_HEARTBEAT_SEC phải là số nguyên dương" ;;
  esac
  [ "$interval" -gt 0 ] || fail "CC_HEARTBEAT_SEC phải lớn hơn 0"

  : > "$task_file"
  : > "$raw_file"
  : > "$out_file"
  say "GRADLE_START | stage=$stage heartbeat=${interval}s"

  (
    set -o pipefail
    "$@" 2>&1 | tee "$out_file" | while IFS= read -r line || [ -n "$line" ]; do
      case "$line" in
        "> Task "*)
          printf '%s\n' "$line" > "$task_file"
          ;;
        BUILD_LOG=*)
          printf '%s\n' "$line"
          printf '%s\n' "${line#BUILD_LOG=}" > "$raw_file"
          ;;
        GRADLE_*|ARTIFACT_VERIFY=*|APK=*|\
        *WARN*|*warning:*|*ERROR*|*error:*|*Exception*|\
        *FAIL*|*failed*|*BUILD\ SUCCESSFUL*|*BUILD\ FAILED*|\
        *No\ package\ ID*|*AAPT2*)
          printf '%s\n' "$line"
          ;;
      esac
    done
  ) &
  pid=$!

  while kill -0 "$pid" 2>/dev/null; do
    local state
    state="$(ps -o stat= -p "$pid" 2>/dev/null | tr -d '[:space:]' || true)"
    [[ "$state" == Z* ]] && break

    task="$(cat "$task_file" 2>/dev/null || true)"
    elapsed=$((SECONDS - started))
    if [ $((elapsed - last)) -ge "$interval" ]; then
      say "GRADLE_HEARTBEAT | stage=$stage elapsed=${elapsed}s task=${task:-starting}"
      last="$elapsed"
    fi
    sleep 2
  done

  wait "$pid" || rc=$?
  elapsed=$((SECONDS - started))
  say "GRADLE_EXIT | stage=$stage rc=$rc elapsed=${elapsed}s"
  return "$rc"
}


stage_test() {
  STAGE="test"
  say "--- TEST ---"
  local parser
  snapshot_src "$SES/src_before_t.txt"
  : > "$SES/.stamp_t"

  run_gradle_with_heartbeat test \
    "$AB_HOME/bin/ab-build.sh" --project "$PROJ" -- \
    testDebugUnitTest --no-daemon --console=plain "${EXTRA[@]}" ||
    fail "ab-build.sh test rc=$?"

  RAW_BUILD_LOG_TEST="$(cat "$SES/test.raw-path")"
  [ -n "$RAW_BUILD_LOG_TEST" ] && [ -f "$RAW_BUILD_LOG_TEST" ] ||
    fail "không xác định được raw Gradle log của test"

  grep -q '^GRADLE_BUILD=PASS' "$SES/test.ab-build.out" ||
    fail "ab-build output thiếu GRADLE_BUILD=PASS"

  snapshot_src "$SES/src_after_t.txt"
  diff -q "$SES/src_before_t.txt" "$SES/src_after_t.txt" >/dev/null ||
    fail "test làm đổi source"

  find "$PROJ" -path '*/build/test-results/*' -name '*.xml' \
    -newer "$SES/.stamp_t" -type f -print0 > "$SES/test-xml-files.list"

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

  [ "$TESTS_RUN" -gt 0 ] || { unk "không có test case mới"; return 0; }
  [ "$((TESTS_FAILED + TESTS_ERRORS))" -eq 0 ] ||
    fail "unit test có failures/errors: $TESTS_FAILED/$TESTS_ERRORS"

  pass "unit test: $TESTS_RUN chạy, 0 failures, 0 errors, skipped=$TESTS_SKIPPED"
}


stage_debug() {
  STAGE="debug"
  say "--- DEBUG ---"
  local rc=0 mine
  snapshot_src "$SES/src_before.txt"

  run_gradle_with_heartbeat debug \
    "$AB_HOME/bin/ab-build.sh" --project "$PROJ" --verify -- \
    :app:assembleDebug --no-daemon --console=plain "${EXTRA[@]}" || rc=$?

  [ "$rc" -eq 0 ] || fail "ab-build.sh debug rc=$rc"

  RAW_BUILD_LOG_DEBUG="$(cat "$SES/debug.raw-path")"
  [ -n "$RAW_BUILD_LOG_DEBUG" ] && [ -f "$RAW_BUILD_LOG_DEBUG" ] ||
    fail "không xác định được raw Gradle log của debug"

  grep -q '^GRADLE_BUILD=PASS' "$SES/debug.ab-build.out" ||
    fail "ab-build output thiếu GRADLE_BUILD=PASS"
  grep -q '^ARTIFACT_VERIFY=PASS' "$SES/debug.ab-build.out" ||
    fail "ab-build output thiếu ARTIFACT_VERIFY=PASS"

  APK="$(awk '/^APK=/{sub(/^APK=/,""); split($0,a,/[[:space:]]+/); print a[1]; exit}' "$SES/debug.ab-build.out")"
  [ -n "$APK" ] && [ -f "$APK" ] || fail "không tìm thấy APK sau build"

  APK_SHA="$(awk -F= '/^  SHA256=/{print $2; exit}' "$SES/debug.ab-build.out")"
  mine="$(sha256sum "$APK" | awk '{print $1}')"
  [ -n "$APK_SHA" ] && [ "$mine" = "$APK_SHA" ] ||
    fail "SHA256 APK không khớp giữa script và ab-build"

  grep -q "package: name='$PKG'" "$SES/debug.ab-build.out" ||
    fail "package không phải $PKG"
  grep -q "^  sdkVersion:'37'" "$SES/debug.ab-build.out" ||
    fail "sdkVersion không phải 37"
  grep -q "^  targetSdkVersion:'37'" "$SES/debug.ab-build.out" ||
    fail "targetSdkVersion không phải 37"

  if grep -m1 'native-code:' "$SES/debug.ab-build.out" | grep -qE "x86|armeabi"; then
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
  [ -n "$APK" ] || APK="$(grep -m1 '^APK=' "$TMB/last/summary.env" 2>/dev/null | cut -d= -f2-)"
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
    --allow-drift) ALLOW_DRIFT=1; shift ;;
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
