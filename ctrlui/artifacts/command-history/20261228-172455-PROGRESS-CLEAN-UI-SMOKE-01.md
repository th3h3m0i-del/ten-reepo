# CtrlUi Command History — PROGRESS-CLEAN-UI-SMOKE

- Session: 20261228-172455-PROGRESS-CLEAN-UI-SMOKE-01
- Time: 2026-12-28 17:24:55 +0700
- Objective: clean duplicate Progress state and begin device UI smoke test.
- Cloud baseline: th3h3m0i-del/ten-reepo main@d52f29e1848622691425f23800054df8adf2d696
- Continues: 20261228-174500-PROGRESS-UI-RECON-01.
- Scope: rewrite Progress status sections; create command history; Debug Build; install -r; launch MainActivity; capture logcat.
- Approval: user approved cleaning and continuing project progress; prior install/launch scope preserved.
- Data policy: no uninstall, no clear-data, no Android Settings changes.
- Backup: none; Progress is Git-tracked and baseline worktree is clean.
- Temp/log: /data/data/com.termux/files/home/None/tmp/ctrlui/20261228-172455-PROGRESS-CLEAN-UI-SMOKE-01
- Status: GENERATED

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
SESSION="$(date +%Y%m%d-%H%M%S)-PROGRESS-CLEAN-UI-SMOKE-01"
CLOUD_BASELINE="d52f29e1848622691425f23800054df8adf2d696"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"

for tool in realpath git date mkdir chmod cp mktemp mv sha256sum python3 adb; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf 'SETUP_FAIL | MISSING_TOOL=%s\n' "$tool"
        exit 2
    }
done

[[ -f "$BUILD_SCRIPT" && -f "$PROGRESS" ]] || {
    printf 'SETUP_FAIL | REQUIRED_FILE_MISSING\n'
    exit 2
}

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
[[ "$LOCAL_HEAD" == "$CLOUD_BASELINE" ]] || {
    printf 'SETUP_FAIL | HEAD_MISMATCH | EXPECTED=%s | ACTUAL=%s\n' \
        "$CLOUD_BASELINE" "$LOCAL_HEAD"
    exit 2
}

[[ -z "$(git -C "$GIT_ROOT" status --porcelain)" ]] || {
    printf 'SETUP_FAIL | WORKTREE_NOT_CLEAN\n'
    git -C "$GIT_ROOT" status -s
    exit 2
}

mkdir -p "$HISTORY_DIR" "$RUN_DIR"
chmod 700 "$RUN_DIR"

[[ ! -e "$HISTORY_MD" && ! -e "$HISTORY_SH" ]] || {
    printf 'SETUP_FAIL | HISTORY_COLLISION\n'
    exit 2
}

DEVICE_LOG="$RUN_DIR/adb-devices.log"
BUILD_LOG="$RUN_DIR/build-debug.log"
INSTALL_LOG="$RUN_DIR/install-launch.log"
LOGCAT_LOG="$RUN_DIR/logcat.log"

adb devices -l > "$DEVICE_LOG" 2>&1
DEVICE_COUNT="$(adb devices | awk 'NR>1 && $2=="device" {n++} END {print n+0}')"

[[ "$DEVICE_COUNT" -eq 1 ]] || {
    printf 'SETUP_FAIL | EXPECTED_ONE_DEVICE | FOUND=%s\n' "$DEVICE_COUNT"
    cat "$DEVICE_LOG"
    exit 2
}

DEVICE_SERIAL="$(adb devices | awk 'NR>1 && $2=="device" {print $1; exit}')"
PACKAGE="dev.bosz.ctrlui"
COMPONENT="dev.bosz.ctrlui/.app.MainActivity"
APK="$SOURCE_ROOT/app/build/outputs/apk/debug/app-debug.apk"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | DEVICE=%s\n' "$DEVICE_SERIAL"
printf 'SETUP | BUILD_SCRIPT=%s\n' "$BUILD_SCRIPT"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — PROGRESS-CLEAN-UI-SMOKE\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf '%s\n' '- Objective: clean duplicate Progress state and begin device UI smoke test.'
    printf -- '- Cloud baseline: th3h3m0i-del/ten-reepo main@%s\n' "$CLOUD_BASELINE"
    printf '%s\n' '- Continues: 20261228-174500-PROGRESS-UI-RECON-01.'
    printf '%s\n' '- Scope: rewrite Progress status sections; create command history; Debug Build; install -r; launch MainActivity; capture logcat.'
    printf '%s\n' '- Approval: user approved cleaning and continuing project progress; prior install/launch scope preserved.'
    printf '%s\n' '- Data policy: no uninstall, no clear-data, no Android Settings changes.'
    printf '%s\n' '- Backup: none; Progress is Git-tracked and baseline worktree is clean.'
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
    printf '%s\n\n' '- Status: GENERATED'
    printf '%s\n\n' '## Exact command'
    printf '%s\n' '```bash'
    cat "$HISTORY_SH"
    printf '\n%s\n' '```'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

python3 - "$PROGRESS" "$SESSION" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
session = sys.argv[2]
content = path.read_text(encoding="utf-8")

def replace_section(document, heading, next_heading, replacement):
    if document.count(heading) != 1 or document.count(next_heading) != 1:
        raise RuntimeError("Section anchor mismatch: " + heading)
    start = document.index(heading)
    end = document.index(next_heading, start)
    if end <= start:
        raise RuntimeError("Section order mismatch: " + heading)
    return document[:start] + replacement.rstrip() + "\n\n" + document[end:]

content = replace_section(
    content,
    "## Đã hoàn tất\n",
    "## Đang làm\n",
    """## Đã hoàn tất

- Duyệt kiến trúc logic, cây trách nhiệm vật lý và build baseline.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Build baseline: Debug, Unit Test, Release APK, Release AAB và Fresh R8 đã PASS theo hồ sơ trước.
- Build Source:
  - UI State, Event và reducer độc lập để kiểm thử.
  - Android Photo Picker được cô lập trong Platform adapter.
  - Image validator kiểm tra MIME và khả năng mở/đọc nội dung.
  - Template Catalog contract; mặc định NotConfigured.
  - Session state chỉ giữ trong bộ nhớ process.
  - Continue mở bước chuẩn bị, chưa gọi provider phân tích.
  - Debug Build, Unit Test, cài APK, mở MainActivity và smoke test chọn ảnh → chuẩn bị → quay lại: PASS theo runtime evidence.
- UI compact + vertical scroll:
  - Build Source, Live Type Selection và Feature Placeholder có verticalScroll.
  - Thu gọn khoảng cách hiển thị tại ba màn hình.
  - Reducer test xác nhận hủy Photo Picker không làm mất ảnh hợp lệ trước đó.
  - Debug Build, APK signature/structure và Unit Test: PASS.
  - Runtime evidence: `ctrlui/artifacts/runtime-evidence/20261228-163200-UI-COMPACT-SCROLL-03/`.
  - History: `20261228-163200-UI-COMPACT-SCROLL-03`, `20261228-LOG-EVIDENCE-01`.
"""
)

content = replace_section(
    content,
    "## Đang làm\n",
    "## Tiếp theo\n",
    """## Đang làm

- UI compact + vertical scroll: source và Build/Test đã PASS; đang thực hiện smoke test trực tiếp trên thiết bị.
- Build Source: cần kiểm thử đầy đủ hủy Photo Picker, ảnh không đọc được và chuyển qua lại giữa nguồn ảnh và Template.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa được duyệt/triển khai.
- Bước chuẩn bị hiện chỉ là UI/điều hướng; chưa có xử lý phân tích thực tế.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.
"""
)

content = replace_section(
    content,
    "## Tiếp theo\n",
    "## Hồ sơ liên quan\n",
    """## Tiếp theo

1. Hoàn tất UI smoke test trên thiết bị: kiểm tra hiển thị, điều hướng và thao tác cuộn tại Build Source, Live Type Selection, Feature Placeholder.
2. Kiểm thử Photo Picker: hủy chọn khi đã có ảnh hợp lệ và khi chưa có nguồn.
3. Kiểm thử ảnh không đọc được; xác nhận nguồn hợp lệ trước đó không bị mất.
4. Kiểm thử chuyển qua lại giữa nguồn ảnh và Template; xác nhận trạng thái lựa chọn.
5. Thiết kế canonical Template model, Repository và persistence trước khi nối Template Catalog.
6. Thiết kế hợp đồng chuẩn bị/phân tích, trạng thái đầu vào/đầu ra và ranh giới lỗi, loading, hủy, retry trước khi tích hợp Dump, Vision hoặc Hybrid.
7. Nghiệm thu Build theo đủ năm tiêu chí trong Sổ neo; chỉ PASS khi cả năm cùng đạt.
"""
)

content = content.replace(
    "- UI compact + scroll reconciliation: 20261228-174500-PROGRESS-UI-RECON-01.\n",
    ""
)
content = content.replace(
    "- Phiên cập nhật hiện trạng và đối chiếu runtime: ghi trong command history tương ứng của session hiện tại.\n",
    ""
)
content = content.replace(
    "- Backup Progress trước cập nhật: ghi trong history của session hiện tại.\n",
    ""
)

history_anchor = "## Hồ sơ liên quan\n"
if content.count(history_anchor) != 1:
    raise RuntimeError("Related history anchor mismatch")

history_refs = (
    f"- Progress reconciliation trước: `20261228-174500-PROGRESS-UI-RECON-01`.\n"
    f"- Progress cleanup + UI smoke: `{session}`.\n"
)
content = content.replace(history_anchor, history_anchor + "\n" + history_refs, 1)

file_anchor = "## File và backup\n"
if content.count(file_anchor) != 1:
    raise RuntimeError("File section anchor mismatch")

backup_note = (
    "- Backup: không tạo; Progress được Git bảo toàn tại baseline "
    "`d52f29e` trước cập nhật.\n"
)
content = content.replace(file_anchor, file_anchor + "\n" + backup_note, 1)

fd, temp_name = tempfile.mkstemp(
    prefix=".Progress.md.",
    suffix=".tmp",
    dir=str(path.parent)
)
try:
    with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
        stream.write(content)
        stream.flush()
        os.fsync(stream.fileno())
    os.chmod(temp_name, path.stat().st_mode & 0o777)
    os.replace(temp_name, path)
except Exception:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("MUTATE | PROGRESS_CLEANED=YES")
print("MUTATE | DUPLICATE_STATUS_REMOVED=YES")
print("MUTATE | HISTORY_REFERENCES_UPDATED=YES")
PY

BUILD_STATUS="NOT_RUN"
INSTALL_STATUS="NOT_ATTEMPTED"
LAUNCH_STATUS="NOT_ATTEMPTED"

set +e
bash "$BUILD_SCRIPT" debug > "$BUILD_LOG" 2>&1
BUILD_RC=$?
set -e

if [[ "$BUILD_RC" -eq 0 && -s "$APK" ]]; then
    BUILD_STATUS="PASS"

    set +e
    adb -s "$DEVICE_SERIAL" install -r "$APK" > "$INSTALL_LOG" 2>&1
    INSTALL_RC=$?
    set -e

    if [[ "$INSTALL_RC" -eq 0 ]]; then
        INSTALL_STATUS="PASS"

        set +e
        adb -s "$DEVICE_SERIAL" shell am start -W -n "$COMPONENT" >> "$INSTALL_LOG" 2>&1
        LAUNCH_RC=$?
        set -e

        if [[ "$LAUNCH_RC" -eq 0 ]]; then
            LAUNCH_STATUS="PASS"
            adb -s "$DEVICE_SERIAL" shell pidof "$PACKAGE" >> "$INSTALL_LOG" 2>&1 || true
            adb -s "$DEVICE_SERIAL" logcat -d -t 1500 > "$LOGCAT_LOG" 2>&1 || true
        else
            LAUNCH_STATUS="FAIL"
        fi
    else
        INSTALL_STATUS="FAIL"
    fi
else
    BUILD_STATUS="FAIL"
fi

# ==================== REPORT ====================
printf '\nREPORT | SETUP=PASS\n'
printf 'REPORT | PROGRESS_CLEAN=PASS\n'
printf 'REPORT | BUILD=%s | EXIT=%s\n' "$BUILD_STATUS" "${BUILD_RC:-NA}"
printf 'REPORT | INSTALL=%s\n' "$INSTALL_STATUS"
printf 'REPORT | LAUNCH=%s\n' "$LAUNCH_STATUS"
printf 'REPORT | UI_MANUAL_SMOKE=PENDING\n'

printf '\nREPORT | BUILD_LOG_TAIL\n'
tail -n 35 "$BUILD_LOG" 2>/dev/null || true

printf '\nREPORT | INSTALL_LAUNCH_LOG\n'
cat "$INSTALL_LOG" 2>/dev/null || true

printf '\nREPORT | DEVICE_LOGCAT_MATCHES\n'
grep -E "$PACKAGE|AndroidRuntime|FATAL EXCEPTION|Fatal signal|am_crash" "$LOGCAT_LOG" 2>/dev/null | tail -n 70 || true

printf '\nREPORT | TOUCHED_FILES\n'
printf '%s\n' \
    "ctrlui/Progress.md" \
    "ctrlui/artifacts/command-history/$SESSION.md" \
    "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | BACKUP=NONE_GIT_TRACKED_BASELINE\n'

printf '\nREPORT | HASHES\n'
sha256sum "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | DIFF_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | RUN_DIR=%s\n' "$RUN_DIR"

if [[ "$BUILD_STATUS" != "PASS" || "$INSTALL_STATUS" != "PASS" || "$LAUNCH_STATUS" != "PASS" ]]; then
    exit 1
fi

printf '\nREPORT | RESULT=BUILD_INSTALL_LAUNCH_PASS\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true

```
