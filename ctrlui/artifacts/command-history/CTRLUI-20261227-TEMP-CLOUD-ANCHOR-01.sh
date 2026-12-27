#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

SESSION='CTRLUI-20261227-TEMP-CLOUD-ANCHOR-01'

# ==================== Setup ====================
for tool in realpath git python3 mkdir cp mv mktemp sha256sum date grep; do
  command -v "$tool" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$tool"
    exit 1
  }
done

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
ANCHOR="$SOURCE_ROOT/Sổ neo đặc tả.md"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"

[[ -f "$ANCHOR" && ! -L "$ANCHOR" ]]
[[ -f "$PROGRESS" && ! -L "$PROGRESS" ]]
[[ -f "$SOURCE_ROOT/build.sh" && ! -L "$SOURCE_ROOT/build.sh" ]]

git -C "$GIT_ROOT" rev-parse --show-toplevel >/dev/null

grep -Fq '### 8. Lịch sử khối lệnh CtrlUi — Cloud Artifacts (CTRL-11)' "$ANCHOR" || {
  printf 'SETUP | ANCHOR_NOT_CURRENT=1\n'
  exit 1
}

grep -Fq 'CTRL-11:' "$PROGRESS" || {
  printf 'SETUP | PROGRESS_ANCHOR_MISSING=1\n'
  exit 1
}

BASELINE="$(git -C "$GIT_ROOT" rev-parse HEAD)"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | ANCHOR=%s\n' "$ANCHOR"
printf 'SETUP | PROGRESS=%s\n' "$PROGRESS"
printf 'SETUP | HISTORY_DIR=%s\n' "$HISTORY_DIR"
printf 'SETUP | BASELINE=%s\n' "$BASELINE"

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

cp -p "$ANCHOR" "$BACKUP_DIR/Sổ neo đặc tả.md.before"
cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

python3 - "$ANCHOR" "$PROGRESS" "$BASELINE" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

anchor_path = Path(sys.argv[1])
progress_path = Path(sys.argv[2])
baseline = sys.argv[3]

def atomic_write(path: Path, content: str):
    fd, candidate = tempfile.mkstemp(
        prefix=f".{path.name}.atomic.",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as stream:
            stream.write(content)
        os.replace(candidate, path)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise

anchor = anchor_path.read_text(encoding="utf-8")
progress = progress_path.read_text(encoding="utf-8")

anchor_heading = "### 9. Quy tắc neo tạm trong thời gian Library hết quota"
if anchor_heading in anchor:
    raise SystemExit("MUTATE | TEMP_ANCHOR_RULE_ALREADY_EXISTS")

section = r"""
### 9. Quy tắc neo tạm trong thời gian Library hết quota

#### 9.1. Nguồn neo tạm thời

- Trong thời gian ChatGPT Library hết quota hoặc không thể truy cập, bản mới nhất của `ctrlui/Sổ neo đặc tả.md` đã được xác nhận trên GitHub `main` là nguồn neo đặc tả tạm thời.
- AI phải làm mới GitHub API, repository, branch/tree, `ctrlui/Progress.md`, Sổ neo và Artifacts trước mỗi công việc CtrlUi.
- Bản Sổ neo cũ trong Project Files không được dùng để phủ nhận hoặc ghi đè nội dung mới hơn đã xác nhận trên Cloud.
- Quy tắc này chỉ thay đổi nguồn neo tạm thời; không thay đổi quyền Cloud read-only. AI không được ghi, commit hoặc push GitHub.
- Mọi thay đổi được thực hiện tại Local bằng khối lệnh để Bosz chạy và tự đồng bộ.
- Lịch sử khối lệnh tiếp tục tuân thủ CTRL-11 tại mục 8; không lưu hoặc tra cứu lịch sử trong Library.

#### 9.2. Khôi phục và hợp nhất nguồn

- Khi Library hoạt động trở lại, phải đọc bản Cloud Sổ neo mới nhất cùng Bộ 3 File Kiến Thức trong Project Files.
- Hợp nhất các quyết định và quy tắc đã phát sinh trong thời gian tạm vào bộ file nguồn chính thức; không bỏ mất nội dung mới hoặc thay thế mù quáng bằng bản cũ.
- Sau hợp nhất, đọc lại toàn bộ các file nguồn liên quan, đối chiếu Cloud, kiểm tra các điểm trùng/mâu thuẫn và xác nhận lại `Progress.md`.
- Chỉ kết thúc trạng thái neo tạm sau khi việc hợp nhất và đối chiếu được xác nhận bằng nội dung file thực tế.
- `Progress.md` ghi trạng thái và bước tiếp theo; không sao chép toàn bộ nội dung Sổ neo hoặc lịch sử lệnh.

#### 9.3. Bất biến

- Cloud là nguồn đọc/đối chiếu; Local là nơi thực hiện thay đổi.
- Không tuyên bố Cloud đã cập nhật trước khi GitHub API đọc lại xác nhận.
- Không dùng Library làm nguồn fallback cho lịch sử CTRL-11.
- Không coi tài liệu cũ là bằng chứng cho trạng thái Cloud hiện hành.
"""

anchor = anchor.rstrip() + "\n\n" + section.strip() + "\n"
atomic_write(anchor_path, anchor)

progress_heading = "## Cập nhật phiên — Neo Cloud tạm thời và audit Local FM build"
if progress_heading in progress:
    raise SystemExit("MUTATE | PROGRESS_SESSION_ALREADY_EXISTS")

progress_section = f"""
{progress_heading}

- Session: `CTRLUI-20261227-TEMP-CLOUD-ANCHOR-01`.
- Cloud baseline tại thời điểm khảo sát: `{baseline}` trên `main`.
- Neo tạm: dùng bản mới nhất của `ctrlui/Sổ neo đặc tả.md` trên Cloud trong thời gian Library hết quota; Project File cũ không được ghi đè nội dung Cloud mới hơn.
- Khi Library hồi phục: hợp nhất Sổ neo Cloud với Bộ 3 File Kiến Thức trong Project Files, đọc lại file nguồn và xác nhận lại tiến độ.
- Quyền Cloud: AI chỉ đọc/GraphQL; Bosz chạy lệnh Local và tự đồng bộ.
- Lịch sử lệnh: tiếp tục dùng `ctrlui/artifacts/command-history/`, không dùng Library.

### Audit script Local FM

- Source được khảo sát: `ctrlui/build.sh` — Local FM Standalone Build Orchestrator.
- Đã đọc source 369 dòng; đây là static source audit, không phải bằng chứng runtime build.
- Logic có thể kế thừa: debug/release/bundle/all, `--check`, `--install`, resolve SDK/JDK/Gradle/Build Tools, kiểm tra một số ELF ARM64, AAPT2 Maven override, Gradle log/heartbeat, APK/AAB hậu kiểm, SHA-256 và ADB smoke test.
- AAPT2 override sử dụng `android.aapt2FromMavenOverride` trỏ tới AAPT2 trong Android SDK Build Tools.
- Script hiện tại không chứa `patchelf`, ELF interpreter/RPATH patch, `LD_PRELOAD` cleanup hoặc AAPT2 overdrive; không được suy diễn những cơ chế này từ source.
- Script không xác nhận `minifyEnabled`, không kiểm tra task `minifyReleaseWithR8`, không kiểm tra `mapping.txt`; vì vậy chưa đủ căn cứ ghi nhận R8 PASS.
- `all` hiện chạy Release APK và Release AAB; Debug là mode riêng, không phải chuỗi Debug → Release → R8 trong một lần chạy.
- Project source/config Local FM đi kèm chưa có trên Cloud để đối chiếu cấu hình Release và bằng chứng R8.
- Không sửa `ctrlui/build.sh` trong phiên này.

### Trạng thái kỹ thuật hiện hành

- Kiến trúc logic Stable Core – Replaceable Providers/Adapters – Independent Orchestration: Approved.
- Compatibility project AGP 9.6: dependency resolution, Room3 KSP và Debug Kotlin/Compose compile đã đạt theo output phiên trước.
- AAPT2 resource tasks vẫn bị chặn bởi lỗi loader/preload (`__errno` và các symbol glibc/Bionic liên quan); chưa được coi là build PASS.
- Local FM build script cung cấp hướng tham khảo AAPT2 Maven override, nhưng chưa chứng minh cơ chế ELF patch/overdrive hoặc R8.
- Cấu hình kỹ thuật CtrlUi: Pending; chưa được duyệt.
- UI/UX, scaffold, source code và Gradle config CtrlUi: Blocked cho đến khi cấu hình kỹ thuật được duyệt.

### Bước tiếp theo

1. Đối chiếu Local FM project/config thực tế và xác định chính xác cách R8 được bật, chạy và hậu kiểm.
2. Khảo sát AAPT2 SDK binary, ELF interpreter, dependency và môi trường preload để xử lý lỗi loader hiện tại.
3. Chỉ sau khi có output build thực tế mới cập nhật trạng thái PASS/FAIL cho từng nhánh.
4. Hoàn thiện đề xuất cấu hình kỹ thuật để Bosz duyệt; chưa tạo scaffold CtrlUi.
"""

progress = progress.rstrip() + "\n\n" + progress_section.strip() + "\n"
atomic_write(progress_path, progress)
PY

HISTORY_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.atomic.XXXXXX")"
cp -p "$0" "$HISTORY_TMP"
chmod 755 "$HISTORY_TMP"
mv -f "$HISTORY_TMP" "$HISTORY_DIR/$SESSION.sh"

META_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.atomic.XXXXXX")"
cat > "$META_TMP" <<EOF
# $SESSION

- Status: GENERATED
- Objective: Thiết lập quy tắc neo Cloud tạm thời trong thời gian Library hết quota; cập nhật Progress và ghi nhận audit Local FM build script.
- Cloud repository: th3h3m0i-del/ten-reepo
- Branch: main
- Local baseline: $BASELINE
- Scope: cập nhật Sổ neo, Progress và tạo command-history artifacts.
- Source audited: ctrlui/build.sh
- R8 finding: source chưa có bằng chứng xác nhận R8 PASS.
- AAPT2 finding: có Maven override; không có ELF patch/overdrive trong script này.
- Exact executable: $SESSION.sh
- Backup: $BACKUP_DIR/
- Cloud status: LOCAL ONLY — chờ Bosz đồng bộ.
- Runtime status: GENERATED — chờ output thực thi.
EOF
mv -f "$META_TMP" "$HISTORY_DIR/$SESSION.md"

# ==================== Report ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | touched files:\n'
printf '%s\n' \
  "$ANCHOR" \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh"

printf '\nREPORT | backup:\n'
ls -l "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$ANCHOR" \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat
