#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== Setup ====================
SESSION='CTRLUI-20261227-CTRL11-CLOUD-HISTORY-01'
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"

for tool in realpath git python3 mkdir mktemp cp mv cat sha256sum; do
  command -v "$tool" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$tool"
    exit 1
  }
done

[[ -d "$SOURCE_ROOT" && ! -L "$SOURCE_ROOT" ]]
[[ -f "$PROGRESS" && ! -L "$PROGRESS" ]]
git -C "$GIT_ROOT" rev-parse --show-toplevel >/dev/null

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | PROGRESS=%s\n' "$PROGRESS"
printf 'SETUP | HISTORY_DIR=%s\n' "$HISTORY_DIR"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$(git -C "$GIT_ROOT" rev-parse HEAD)"

# ==================== Mutate ====================
for path in \
  "$HOME/None/backup" \
  "$HOME/None/backup/ctrlui" \
  "$BACKUP_DIR" \
  "$HOME/None/tmp/ctrlui" \
  "$TMP_ROOT" \
  "$SOURCE_ROOT/artifacts" \
  "$HISTORY_DIR"; do
  [[ ! -L "$path" ]] || {
    printf 'MUTATE | REFUSE_SYMLINK=%s\n' "$path"
    exit 1
  }
  mkdir -p "$path"
done

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

# Preserve the exact executable script as a history artifact.
cp -p "$0" "$HISTORY_DIR/$SESSION.sh"

# Create the history index only when absent.
if [[ ! -e "$HISTORY_DIR/README.md" ]]; then
  README_TMP="$(mktemp "$HISTORY_DIR/.README.atomic.XXXXXX")"
  cat > "$README_TMP" <<'README'
# CtrlUi — Command History

Nguồn lịch sử chính thức: thư mục này trong repository CtrlUi.

## Quy tắc
- Mỗi khối lệnh có một mã phiên riêng.
- File `.md` lưu metadata, baseline cloud, phạm vi, trạng thái và liên kết.
- File `.sh` lưu nguyên văn script thực thi.
- Không ghi đè hoặc xóa bản ghi cũ; bản sửa tạo mã phiên mới.
- Trạng thái chỉ chuyển PASS/FAIL khi có output thực tế.
- Progress.md chỉ lưu trạng thái và tham chiếu, không chứa toàn bộ lịch sử.
- GitHub cloud được xác nhận sau khi Bosz đồng bộ và API đọc lại thấy file.
- Không dùng ChatGPT Library để lưu hoặc tra cứu lịch sử CtrlUi.
README
  mv -f "$README_TMP" "$HISTORY_DIR/README.md"
fi

HISTORY_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.atomic.XXXXXX")"
cat > "$HISTORY_TMP" <<EOF
# $SESSION

- Status: GENERATED
- Objective: Khởi tạo Command History tại artifacts/command-history.
- Cloud repository: th3h3m0i-del/ten-reepo
- Branch: $(git -C "$GIT_ROOT" branch --show-current)
- Baseline commit: $(git -C "$GIT_ROOT" rev-parse HEAD)
- Scope: tạo README, lưu script bootstrap, cập nhật tham chiếu CTRL-11 trong Progress.
- Exact executable: \`$SESSION.sh\`
- Backup: \`$BACKUP_DIR/Progress.md.before\`
- Cloud status: LOCAL ONLY — chờ Bosz đồng bộ.
- Runtime status: GENERATED — chờ output thực thi.
EOF
mv -f "$HISTORY_TMP" "$HISTORY_DIR/$SESSION.md"

# Update only the CTRL-11 reference in Progress.md, using atomic replacement.
python3 - "$PROGRESS" <<'PY'
from pathlib import Path
import os
import tempfile
import sys

path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
lines = text.splitlines()
replacement = (
    "- CTRL-11: lưu từng khối lệnh riêng tại "
    "`ctrlui/artifacts/command-history/`; GitHub cloud là nơi tra cứu chuẩn. "
    "Không dùng Library."
)

found = False
updated = []
for line in lines:
    if line.startswith("- CTRL-11:"):
        if not found:
            updated.append(replacement)
            found = True
        else:
            updated.append(line)
    else:
        updated.append(line)

if not found:
    updated.extend(["", replacement])

content = "\n".join(updated).rstrip() + "\n"
fd, candidate = tempfile.mkstemp(
    prefix=".Progress.md.atomic.",
    dir=str(path.parent)
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(content)
    os.replace(candidate, path)
except Exception:
    try:
        os.unlink(candidate)
    except FileNotFoundError:
        pass
    raise
PY

# ==================== Report ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | history files:\n'
find "$HISTORY_DIR" -maxdepth 1 -type f -print | sort
printf '\nREPORT | touched files:\n'
printf '%s\n' \
  "$PROGRESS" \
  "$HISTORY_DIR/README.md" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh"
printf '\nREPORT | backup:\n'
ls -l "$BACKUP_DIR"
printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh"
printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat
