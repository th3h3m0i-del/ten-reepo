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
SESSION="20261229-073200-BUILD-ROADMAP-01"
CLOUD_BASELINE="07e59c646e71261ff7a903f0306d7c94ae254ab8"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"

for tool in realpath git date mkdir cp mktemp mv sha256sum python3; do
    command -v "$tool" >/dev/null 2>&1 || exit 2
done

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
mkdir -p "$HISTORY_DIR" "$RUN_DIR"
chmod 700 "$RUN_DIR"

BACKUP_STATUS="NONE"
if [[ -n "$(git -C "$GIT_ROOT" status --porcelain -- ctrlui/Progress.md)" ]]; then
    mkdir -p "$BACKUP_DIR"
    chmod 700 "$BACKUP_DIR"
    cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"
    BACKUP_STATUS="$BACKUP_DIR/Progress.md.before"
fi

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"
printf 'SETUP | BACKUP=%s\n' "$BACKUP_STATUS"

# ==================== MUTATE ====================
python3 - "$PROGRESS" "$SESSION" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
session = sys.argv[2]
content = path.read_text(encoding="utf-8")

completed_marker = "## Đang làm\n"
next_marker = "## Hồ sơ liên quan\n"

if completed_marker not in content or next_marker not in content:
    raise RuntimeError("Progress section anchors not found")

if content.count(completed_marker) != 1 or content.count(next_marker) != 1:
    raise RuntimeError("Progress section anchors are ambiguous")

before, remainder = content.split(completed_marker, 1)
_, after = remainder.split(next_marker, 1)

boundary_record = """- Core Boundary Refactor:
  - Chuẩn hóa dependency direction giữa Model, Contracts và Application.
  - Template Repository contract thuộc Core Contracts; Application điều phối qua Use Case và TemplateSummary DTO.
  - Android image preview thuộc Platform adapter; App giữ vai trò Composition Root.
  - Regression Build, Unit Test và Compile: PASS theo runtime evidence `20261229T001941Z-15099/build-unit-test.log`.
  - Chưa triển khai `:data:local`."""

if "## Core Boundary Refactor — completed" not in before:
    before = before.rstrip() + "\n\n## Core Boundary Refactor — completed\n\n" + boundary_record + "\n\n"

active = """- Hoàn thiện Feature Build end-to-end theo Sổ neo đặc tả.
  - Ưu tiên Build ảnh tĩnh trước, sau đó Build Live.
  - Không chuyển sang `:data:local`, Flow, Template hoặc Simulator khi Build chưa hoàn tất.
  - Build phải tạo canonical Screen/Node Model thực tế; không dùng mock data hoặc placeholder để giả lập kết quả.
  - Build ảnh tĩnh:
    - Chọn và kiểm tra ảnh đầu vào.
    - Phân tích Vision thực tế.
    - Workspace hiển thị ảnh, Node và Bounds.
    - Chọn, thêm, sửa, xóa Node.
    - Chỉnh sửa thuộc tính, Bounds và dữ liệu liên quan.
    - Tạo Screen Model, Node Model, Provenance và JSON.
  - Build Live:
    - Chọn ứng dụng đích và tích hợp quyền/năng lực Android cần thiết.
    - Dump Tree, Vision và Hybrid theo đúng đặc tả.
    - Overlay, bong bóng điều khiển và chỉnh sửa Node realtime.
    - Build Live không sử dụng START/END của Flow Live.
  - Hoàn thiện kiểm tra dữ liệu đầu ra: Bounds, hệ tọa độ, provenance, confidence, JSON, PNG Full/Crop và Metadata theo phạm vi Build.
  - UI phải tuân thủ Cosmic Black, tiếng Việt, điều hướng và phục hồi trạng thái.
  - Chưa tuyên bố nghiệm thu khi thiếu một trong năm tiêu chí: thông minh, chính xác, mượt, nhanh, chất lượng.
- `:data:local` chưa triển khai:
  - Chỉ bắt đầu sau khi Build tạo được dữ liệu Screen/Node thực tế và cấu trúc đầu ra đã ổn định.
  - Lưu Template bền vững là phạm vi của tầng Data sau đó.
"""

next_steps = """1. Khảo sát và thiết kế đầy đủ các page/subpage của Build ảnh tĩnh dựa trên source và Sổ neo.
2. Triển khai Build ảnh tĩnh: Vision, Workspace, Node Editor và dữ liệu Screen/Node thực tế.
3. Kiểm thử Build ảnh tĩnh trên thiết bị, sửa lỗi theo runtime evidence.
4. Khảo sát và thiết kế Build Live: target app, Dump Tree, Vision/Hybrid, Overlay và điều khiển.
5. Triển khai, kiểm thử Build Live và hoàn thiện đầu ra JSON/PNG/Metadata.
6. Chỉ nghiệm thu Build khi đủ năm tiêu chí tại Sổ neo.
7. Sau Build mới thiết kế `:data:local`, rồi tiếp tục Flow, Template và Simulator.
"""

related = f"""- Build roadmap update: `{session}` (Progress-only; chưa triển khai Feature Source).
"""

content = (
    before.rstrip()
    + "\n\n"
    + "## Đang làm\n\n"
    + active
    + "\n## Tiếp theo\n\n"
    + next_steps
    + "\n## Hồ sơ liên quan\n\n"
    + related
    + "\n"
    + after.lstrip("\n")
)

fd, tmp = tempfile.mkstemp(
    prefix=f".{path.name}.",
    suffix=".tmp",
    dir=str(path.parent)
)

try:
    with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
        stream.write(content)
        stream.flush()
        os.fsync(stream.fileno())

    os.chmod(tmp, path.stat().st_mode & 0o777)
    os.replace(tmp, path)
except Exception:
    try:
        os.unlink(tmp)
    except FileNotFoundError:
        pass
    raise

print("MUTATE | CORE_BOUNDARY_STATUS=COMPLETED")
print("MUTATE | BUILD_ROADMAP=UPDATED")
print("MUTATE | DATA_LOCAL=DEFERRED")
PY

HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"

HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp "${BASH_SOURCE[0]}" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — BUILD-ROADMAP-01\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf -- '- Cloud baseline: %s\n' "$CLOUD_BASELINE"
    printf -- '- Local HEAD at setup: %s\n' "$LOCAL_HEAD"
    printf '%s\n' '- Objective: prioritize completion of all Build pages/subpages before Data, Flow, Template and Simulator.'
    printf '%s\n' '- Approved scope: Progress.md and paired CTRL-11 command-history artifacts only.'
    printf '%s\n' '- Source mutation: none.'
    printf -- '- Backup: %s\n' "$BACKUP_STATUS"
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
    printf '%s\n' '- Status: GENERATED'
    printf '\n%s\n' '## Exact command'
    printf '%s\n' '```bash'
    cat "$HISTORY_SH"
    printf '\n%s\n' '```'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

# ==================== REPORT ====================
printf '\nREPORT | SETUP=PASS\n'
printf 'REPORT | MUTATE=COMPLETED\n'
printf 'REPORT | PROGRESS=%s\n' "$PROGRESS"
printf 'REPORT | BACKUP=%s\n' "$BACKUP_STATUS"

printf '\nREPORT | HISTORY_FILES\n'
printf '%s\n' \
    "ctrlui/artifacts/command-history/$SESSION.sh" \
    "ctrlui/artifacts/command-history/$SESSION.md"

printf '\nREPORT | HASHES\n'
sha256sum "$PROGRESS" "$HISTORY_SH" "$HISTORY_MD"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | DIFF_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | NEXT=SEND_OUTPUT_FOR_REVIEW\n'
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"
