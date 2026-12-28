#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION="20261228-210900-PROGRESS-UI-PASS-01"
GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY="$SOURCE_ROOT/artifacts/command-history"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"
SELF="$(realpath "${BASH_SOURCE[0]}")"

command -v python3 >/dev/null
mkdir -p "$TMP_ROOT" "$HISTORY"

export SESSION GIT_ROOT SOURCE_ROOT PROGRESS HISTORY SELF

# ==================== MUTATE ====================
python3 <<'PY'
import os
import pathlib
import tempfile
import shutil

session = os.environ["SESSION"]
progress = pathlib.Path(os.environ["PROGRESS"])
history = pathlib.Path(os.environ["HISTORY"])
self_path = pathlib.Path(os.environ["SELF"])

content = progress.read_text(encoding="utf-8")

replacements = [
(
"""  - History: `20261228-163200-UI-COMPACT-SCROLL-03`, `20261228-LOG-EVIDENCE-01`.

## Đang làm""",
"""  - History: `20261228-163200-UI-COMPACT-SCROLL-03`, `20261228-LOG-EVIDENCE-01`.
- Home compact + Build Source thumbnail:
  - Home compact: giảm cuộn không cần thiết.
  - Build Source: thumbnail ảnh, bỏ chọn ảnh, giữ ảnh hợp lệ khi hủy Photo Picker và chọn/bỏ chọn Template.
  - Cả bốn bước kiểm tra UI được người dùng xác nhận đạt; UI smoke: PASS.

## Đang làm"""
),
(
"""- Home compact: thu gọn khoảng cách và thẻ chức năng để giảm cuộn không cần thiết.
- Build Source: hiển thị thumbnail ảnh đã chọn và thao tác bỏ chọn ngay dưới khu vực chọn ảnh.
- Sau khi source thay đổi: chạy Debug Build, Unit Test, cài và mở ứng dụng để kiểm tra runtime.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa được duyệt/triển khai.
- Bước chuẩn bị hiện chỉ là UI/điều hướng; chưa có xử lý phân tích thực tế.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.""",
"""- Runtime test Build Source:
  - Hủy Photo Picker khi chưa có nguồn và khi đã có ảnh hợp lệ.
  - Kiểm thử ảnh không đọc được; xác nhận nguồn hợp lệ trước đó không bị mất.
  - Kiểm thử chuyển đổi giữa nguồn ảnh và Template, xác nhận trạng thái lựa chọn.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa được duyệt/triển khai.
- Bước chuẩn bị hiện chỉ là UI/điều hướng; chưa có xử lý phân tích thực tế.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí."""
),
(
"""1. Kiểm tra trực quan Home compact và thumbnail Build Source; sau đó hoàn tất UI smoke test tại các màn hình liên quan.
2. Kiểm thử Photo Picker: hủy chọn khi đã có ảnh hợp lệ và khi chưa có nguồn.
3. Kiểm thử ảnh không đọc được; xác nhận nguồn hợp lệ trước đó không bị mất.
4. Kiểm thử chuyển qua lại giữa nguồn ảnh và Template; xác nhận trạng thái lựa chọn.
5. Thiết kế canonical Template model, Repository và persistence trước khi nối Template Catalog.
6. Thiết kế hợp đồng chuẩn bị/phân tích, trạng thái đầu vào/đầu ra và ranh giới lỗi, loading, hủy, retry trước khi tích hợp Dump, Vision hoặc Hybrid.
7. Nghiệm thu Build theo đủ năm tiêu chí trong Sổ neo; chỉ PASS khi cả năm cùng đạt.""",
"""1. Kiểm thử runtime Photo Picker: hủy chọn khi đã có ảnh hợp lệ và khi chưa có nguồn.
2. Kiểm thử ảnh không đọc được; xác nhận nguồn hợp lệ trước đó không bị mất.
3. Kiểm thử chuyển qua lại giữa nguồn ảnh và Template; xác nhận trạng thái lựa chọn.
4. Thiết kế canonical Template model, Repository và persistence trước khi nối Template Catalog.
5. Thiết kế hợp đồng chuẩn bị/phân tích, trạng thái đầu vào/đầu ra và ranh giới lỗi, loading, hủy, retry trước khi tích hợp Dump, Vision hoặc Hybrid.
6. Nghiệm thu Build theo đủ năm tiêu chí trong Sổ neo; chỉ PASS khi cả năm cùng đạt."""
)
]

for old, new in replacements:
    if content.count(old) != 1:
        raise SystemExit("Progress anchor mismatch; stopped without writing.")
    content = content.replace(old, new, 1)

def atomic_write(path, data):
    fd, temp_name = tempfile.mkstemp(prefix="." + path.name + ".", dir=str(path.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as stream:
            stream.write(data)
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(temp_name, path)
    except BaseException:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise

atomic_write(progress, content)

history_md = history / (session + ".md")
history_sh = history / (session + ".sh")
command_text = self_path.read_text(encoding="utf-8")

record = (
    "# " + session + "\n\n"
    "- Thời điểm: 2026-12-28 21:09 +07:00\n"
    "- Mục tiêu: Đồng bộ Progress sau khi người dùng xác nhận bốn bước UI smoke đạt.\n"
    "- Phạm vi: Chỉ cập nhật Progress và tạo hồ sơ lịch sử lệnh.\n"
    "- Cloud baseline: 0cc73303a1f1b2bae06e7b1144836d9a5900ecf7.\n"
    "- File chạm: ctrlui/Progress.md và hai file command-history.\n"
    "- Backup: Không tạo; Progress là file tracked.\n"
    "- Temp: ~/None/tmp/ctrlui/" + session + "/.\n"
    "- Trạng thái: GENERATED\n"
    "- Tiếp nối: Runtime test Photo Picker, ảnh không đọc được và chuyển đổi nguồn.\n\n"
    "## Nguyên văn khối lệnh\n\n"
    "```bash\n" + command_text.rstrip() + "\n```\n"
)

atomic_write(history_md, record)

fd, temp_name = tempfile.mkstemp(prefix="." + history_sh.name + ".", dir=str(history))
os.close(fd)
shutil.copyfile(self_path, temp_name)
os.replace(temp_name, history_sh)
history_sh.chmod(0o755)

print("MUTATE: Progress và command-history đã ghi.")
print("PROGRESS:", progress)
print("HISTORY_MD:", history_md)
print("HISTORY_SH:", history_sh)
PY

# ==================== REPORT ====================
printf '\n=== REPORT ===\n'
printf 'SESSION: %s\n' "$SESSION"
printf 'GIT_ROOT: %s\n' "$GIT_ROOT"
printf 'SOURCE_ROOT: %s\n' "$SOURCE_ROOT"

for FILE in \
  "$PROGRESS" \
  "$HISTORY/$SESSION.md" \
  "$HISTORY/$SESSION.sh"
do
  printf '\nFILE: %s\n' "$FILE"
  sha256sum "$FILE"
done

printf '\n=== GIT STATUS ===\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat
