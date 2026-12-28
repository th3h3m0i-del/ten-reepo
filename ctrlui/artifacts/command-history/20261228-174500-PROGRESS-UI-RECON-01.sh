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
SESSION="20261228-174500-PROGRESS-UI-RECON-01"
CLOUD_BASELINE="bc49e042fc45df3f77be1b3eaeacec7340399823"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

for tool in realpath git date mkdir chmod cp mktemp mv sha256sum python3; do
    command -v "$tool" >/dev/null 2>&1 || exit 2
done

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
[[ "$LOCAL_HEAD" == "$CLOUD_BASELINE" ]] || {
    printf 'SETUP_FAIL | HEAD_MISMATCH | CLOUD=%s | LOCAL=%s\n' "$CLOUD_BASELINE" "$LOCAL_HEAD"
    exit 2
}

mkdir -p "$HISTORY_DIR" "$RUN_DIR"
chmod 700 "$RUN_DIR"

[[ ! -e "$HISTORY_MD" && ! -e "$HISTORY_SH" ]] || exit 2

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | PROGRESS=%s\n' "$PROGRESS"
printf 'SETUP | HISTORY_DIR=%s\n' "$HISTORY_DIR"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

python3 - "$PROGRESS" "$HISTORY_DIR" "$SESSION" "$CLOUD_BASELINE" <<'PY'
from pathlib import Path
import os
import sys
import tempfile
from datetime import datetime

progress = Path(sys.argv[1])
history_dir = Path(sys.argv[2])
session = sys.argv[3]
baseline = sys.argv[4]

content = progress.read_text(encoding="utf-8")

completed_anchor = "## Đã hoàn tất\n"
completed_insert = """## Đã hoàn tất

- UI compact + vertical scroll:
  - Build Source, Live Type Selection và Feature Placeholder hỗ trợ cuộn dọc.
  - Thu gọn khoảng cách hiển thị tại ba màn hình.
  - Reducer test: hủy Photo Picker khi đã có ảnh hợp lệ vẫn giữ nguyên lựa chọn trước đó.
  - Debug Build: PASS; APK signature và structure: VERIFIED.
  - Unit Test: PASS.
  - Runtime evidence: `ctrlui/artifacts/runtime-evidence/20261228-163200-UI-COMPACT-SCROLL-03/`.
  - Command history: `20261228-163200-UI-COMPACT-SCROLL-03`, `20261228-LOG-EVIDENCE-01`.

"""

if content.count(completed_anchor) != 1:
    raise RuntimeError("Progress completed section anchor mismatch")
content = content.replace(completed_anchor, completed_insert, 1)

doing_anchor = "## Đang làm\n"
doing_insert = """## Đang làm

- UI compact + vertical scroll: source và Debug Build/Unit Test đã PASS; chưa có runtime smoke test trực tiếp xác nhận thao tác cuộn trên thiết bị.
- Build Source: smoke test cơ bản đã PASS.
- Chưa kiểm thử đầy đủ hủy Photo Picker, ảnh không đọc được và chuyển qua lại giữa nguồn ảnh và Template.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa được tự suy diễn.
- Bước chuẩn bị hiện chỉ là UI/điều hướng; chưa có xử lý phân tích thực tế.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.

"""

if content.count(doing_anchor) != 1:
    raise RuntimeError("Progress doing section anchor mismatch")
content = content.replace(doing_anchor, doing_insert, 1)

next_start = "## Tiếp theo\n"
next_end = "\n## Hồ sơ liên quan"
if content.count(next_start) != 1 or content.count(next_end) != 1:
    raise RuntimeError("Progress next section anchor mismatch")

start = content.index(next_start)
end = content.index(next_end, start)

next_section = """## Tiếp theo

1. Smoke test thiết bị cho cuộn dọc tại Build Source, Live Type Selection và Feature Placeholder.
2. Kiểm thử Photo Picker: hủy chọn khi đã có ảnh hợp lệ và khi chưa có nguồn.
3. Kiểm thử ảnh không đọc được; xác nhận nguồn hợp lệ trước đó không bị mất.
4. Kiểm thử chuyển qua lại giữa nguồn ảnh và Template; xác nhận trạng thái lựa chọn.
5. Thiết kế canonical Template model, Repository và persistence trước khi nối Template Catalog.
6. Thiết kế hợp đồng chuẩn bị/phân tích, trạng thái đầu vào/đầu ra và ranh giới lỗi, loading, hủy, retry trước khi tích hợp Dump, Vision hoặc Hybrid.
7. Nghiệm thu Build theo đủ năm tiêu chí trong Sổ neo; chỉ PASS khi cả năm cùng đạt.
"""

content = content[:start] + next_section + content[end:]

history_line = "- UI compact + scroll reconciliation: " + session + "."
if history_line not in content:
    anchor = "- Phiên cập nhật hiện trạng và đối chiếu runtime: ghi trong command history tương ứng của session hiện tại."
    if content.count(anchor) != 1:
        raise RuntimeError("Progress history reference anchor mismatch")
    content = content.replace(anchor, history_line + "\n" + anchor, 1)

def atomic_write(path, data):
    fd, temp_name = tempfile.mkstemp(
        prefix="." + path.name + ".",
        suffix=".tmp",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(data)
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

atomic_write(progress, content)
print("MUTATE | PROGRESS_UPDATED=" + str(progress))
print("MUTATE | UI_BUILD_TEST_EVIDENCE_RECORDED=YES")
print("MUTATE | DEVICE_UI_SMOKE_RECORDED_AS_PENDING=YES")
PY

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — PROGRESS-UI-RECON\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf '%s\n' '- Objective: reconcile Progress with compact UI/scroll source and captured Debug Build/Unit Test evidence.'
    printf -- '- Cloud baseline: main@%s\n' "$CLOUD_BASELINE"
    printf '%s\n' '- Scope: update Progress.md and create this command-history pair; no application source changes; no Build/Test rerun.'
    printf '%s\n' '- Evidence: ctrlui/artifacts/runtime-evidence/20261228-163200-UI-COMPACT-SCROLL-03/'
    printf '%s\n' '- Previous records: 20261228-163200-UI-COMPACT-SCROLL-03; 20261228-LOG-EVIDENCE-01.'
    printf '%s\n' '- Backup: none; Progress is Git-tracked at the recorded baseline.'
    printf -- '- Temp: %s\n' "$RUN_DIR"
    printf '%s\n\n' '- Status: GENERATED'
    printf '%s\n\n' '## Exact command'
    printf '%s\n' '```bash'
    cat "$HISTORY_SH"
    printf '\n%s\n' '```'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

# ==================== REPORT ====================
printf '\nREPORT | SETUP=PASS\n'
printf 'REPORT | MUTATE=COMPLETED\n'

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

printf '\nREPORT | NEXT_ACTION=GIIT_PUSH\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
