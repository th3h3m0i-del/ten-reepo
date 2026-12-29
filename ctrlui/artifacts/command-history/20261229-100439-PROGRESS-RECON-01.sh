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
SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"
GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

STAMP="$(date -u +%Y%m%d-%H%M%S)"
SESSION=""
for NN in $(seq -w 1 99); do
    CANDIDATE="${STAMP}-PROGRESS-RECON-${NN}"
    if [[ ! -e "$HISTORY_DIR/$CANDIDATE.sh" && ! -e "$HISTORY_DIR/$CANDIDATE.md" ]]; then
        SESSION="$CANDIDATE"
        break
    fi
done
[[ -n "$SESSION" ]] || { echo "SETUP_FAIL=NO_UNIQUE_SESSION"; exit 20; }

BACKUP_ROOT="$HOME/None/backup/ctrlui/$SESSION"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"

for tool in bash realpath python git cp mkdir sha256sum date seq; do
    command -v "$tool" >/dev/null
done

mkdir -p "$BACKUP_ROOT" "$TMP_ROOT" "$HISTORY_DIR"

printf '%s\n' \
    "STATION=SETUP" \
    "SESSION=$SESSION" \
    "GIT_ROOT=$GIT_ROOT" \
    "SOURCE_ROOT=$SOURCE_ROOT" \
    "BACKUP_ROOT=$BACKUP_ROOT" \
    "TMP_ROOT=$TMP_ROOT"

# ==================== MUTATE ====================
cp -p "$PROGRESS" "$BACKUP_ROOT/Progress.md"

python - "$PROGRESS" "$SESSION" "$SCRIPT_PATH" "$HISTORY_MD" "$STAMP" <<'PY'
from pathlib import Path
import os
import stat
import sys

progress_path = Path(sys.argv[1])
session = sys.argv[2]
script_path = Path(sys.argv[3])
history_md_path = Path(sys.argv[4])
stamp = sys.argv[5]

progress = progress_path.read_text()
script_text = script_path.read_text()

start = progress.index("## Tiếp theo\n")
end = progress.index("## Hồ sơ liên quan\n", start)

next_section = """## Tiếp theo

- Workspace Editor Scaffold:
  - Source đã có bố cục Image Preview, Node Workspace, vùng Node Editor đọc dữ liệu và vùng Output.
  - Command history `20261229-WORKSPACE-EDITOR-SCAFFOLD-01` xác nhận phạm vi Source đã triển khai.
  - Build/device visual acceptance chưa có bằng chứng đủ để đánh dấu PASS trong Progress hiện hành.
  - Không lặp lại UX-03; kiểm tra riêng Scaffold theo ảnh nguồn, BBox, hit-test, zoom/pan và bố cục trên thiết bị.
- Tiếp theo:
  1. Build và kiểm tra trực quan Workspace Editor Scaffold trên thiết bị; ghi nhận runtime evidence.
  2. Thiết kế Node Editor theo Sổ neo: thêm/sửa/xóa Node; chỉnh thuộc tính và Bounds theo pixel nguồn; xác định rõ thao tác xác nhận/hủy và đồng bộ lựa chọn.
  3. Trình thiết kế Node Editor cho Bosz duyệt trước khi triển khai.
  4. Sau khi duyệt, triển khai Node CRUD và chỉnh sửa thuộc tính/Bounds; giữ nguyên canonical model, provenance và hệ tọa độ nguồn.
  5. Hoàn thiện dữ liệu đầu ra Screen/Node, provenance, confidence, JSON, PNG Full/Crop và Metadata.
  6. Kiểm thử Build ảnh tĩnh trên thiết bị, sửa lỗi theo runtime evidence.
  7. Khảo sát và thiết kế Build Live: target app, Dump Tree, Vision/Hybrid, Overlay và điều khiển.
  8. Triển khai, kiểm thử Build Live và hoàn thiện đầu ra JSON/PNG/Metadata.
  9. Chỉ nghiệm thu Build khi đủ năm tiêu chí tại Sổ neo.
  10. Sau Build mới thiết kế `:data:local`, rồi tiếp tục Flow, Template và Simulator.

"""

progress = progress[:start] + next_section + progress[end:]

start = progress.index("## Hồ sơ liên quan\n")
end = progress.index("## File và backup\n", start)

history_section = """## Hồ sơ liên quan

- Build static Workspace implementation: `20261229-091500-BUILD-STATIC-03`.
- Node Workspace selection/collapse and viewer-info refinement: `20261229-NODE-WORKSPACE-UX-02`.
- Node Workspace collapsed-current-node and synchronized list scrolling: `20261229-120000-NODE-WORKSPACE-UX-03`.
- Node Workspace UX-03 repair: `20261229-NODE-WORKSPACE-UX-03-FIX-01`.
- Node Workspace UX-03 device smoke: `20261229-NODE-WORKSPACE-UX-03-DEVICE-01`.
- Workspace Editor Scaffold: `20261229-WORKSPACE-EDITOR-SCAFFOLD-01`.
- Progress/history reconciliation: `""" + session + """`.

- Vision foundation implementation: `20261229-085636-BUILD-STATIC-02`.
- Build roadmap update: `20261229-073200-BUILD-ROADMAP-01`.
- Core Boundary Refactor repair: `20261229-020000-CORE-BOUNDARY-REPAIR-01`.
- Core Foundation tranche 2 và boundary review: `20261229-005000-CORE-BOUNDARY-01`.
- Build Source implementation: `20261228-025323-BUILD-SOURCE-IMPL-02`.
- Build Source verification: `20261228-142200-BUILD-SOURCE-RECONCILE-01`.
- Device smoke: `20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03`.
- UI compact + scroll: `20261228-163200-UI-COMPACT-SCROLL-03`.
- Async image race: `20261228-ASYNC-IMAGE-RACE-02`.
- Build log archive: `20261228T162124Z-9344`.
- Features Build ignore correction and Cloud sync: `20261229-FEATURES-BUILD-GITIGNORE-FIX-01`.

"""

progress = progress[:start] + history_section + progress[end:]

old_note = "- File sửa trong phiên CLOSE-02: `Progress.md`; tạo mới command-history `.sh` và `.md`. Source không bị sửa."
new_note = (
    "- CLOSE-02/CLOSE-03: Cloud main hiện không có hồ sơ `.sh`/`.md` tương ứng; "
    "không xem các tham chiếu cũ là đã đồng bộ. Hồ sơ đối soát hiện tại: "
    f"`{session}`; trạng thái ban đầu GENERATED, chờ Bosz đồng bộ."
)
if old_note in progress:
    progress = progress.replace(old_note, new_note, 1)
else:
    marker = "## File và backup\n"
    pos = progress.index(marker) + len(marker)
    progress = progress[:pos] + new_note + "\n\n" + progress[pos:]

def atomic_write(path, content):
    temp = path.with_name(path.name + ".tmp." + str(os.getpid()))
    temp.write_text(content)
    if path.exists():
        os.chmod(temp, stat.S_IMODE(path.stat().st_mode))
    os.replace(temp, path)

atomic_write(progress_path, progress)

history_md = (
    "# Command History — " + session + "\n\n"
    "- Session: `" + session + "`\n"
    "- Time: `" + stamp + " UTC`\n"
    "- Scope: Progress reconciliation only.\n"
    "- Cloud baseline: `th3h3m0i-del/ten-reepo`, branch `main`, commit `b661c9584689e484ae9af2e5f38b4113c83a9185`.\n"
    "- Approved scope: update `ctrlui/Progress.md`; create this `.md` and matching `.sh` history record.\n"
    "- Files touched: `ctrlui/Progress.md`, `ctrlui/artifacts/command-history/" + session + ".md`, `ctrlui/artifacts/command-history/" + session + ".sh`.\n"
    "- Backup: `~/None/backup/ctrlui/" + session + "/Progress.md`.\n"
    "- Temp/log: `~/None/tmp/ctrlui/" + session + "/`.\n"
    "- Status: `GENERATED`.\n"
    "- Continues: Workspace Editor Scaffold verification, then Node Editor design.\n"
    "- Supersedes: no prior history record; reconciles missing/stale Progress references.\n\n"
    "## Original executable command\n\n"
    "```bash\n" + script_text.rstrip() + "\n```\n"
)
temp = history_md_path.with_name(history_md_path.name + ".tmp." + str(os.getpid()))
temp.write_text(history_md)
os.replace(temp, history_md_path)
PY

HISTORY_TMP="$TMP_ROOT/$SESSION.sh"
cp -p "$SCRIPT_PATH" "$HISTORY_TMP"
cp "$HISTORY_TMP" "$HISTORY_SH"

printf '%s\n' \
    "STATION=MUTATE" \
    "MUTATE=PASS" \
    "PROGRESS_UPDATED=$PROGRESS" \
    "HISTORY_CREATED=$HISTORY_MD,$HISTORY_SH" \
    "SOURCE_MODIFIED=NO"

# ==================== REPORT ====================
printf '%s\n' "STATION=REPORT"

echo "FILES_TOUCHED:"
printf '%s\n' "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH"

echo "BACKUP:"
find "$BACKUP_ROOT" -maxdepth 1 -type f -print

echo "SHA256:"
sha256sum "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH" "$BACKUP_ROOT/Progress.md"

echo "GIT_STATUS:"
git -C "$GIT_ROOT" status -s

echo "GIT_DIFF_HEAD_STAT:"
git -C "$GIT_ROOT" diff HEAD --stat

echo "SESSION=$SESSION"
echo "HISTORY_STATUS=GENERATED"
echo "CLOUD_SYNC=NOT_CONFIRMED"
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"
