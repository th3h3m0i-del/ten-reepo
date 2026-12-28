#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

SESSION="20261228-RULES-RUNTIME-EVIDENCE-03"
EXPECTED_BASELINE="dc62c9dea3de9309a1f908c1eec216484904e063"
GIT_ROOT="$HOME/ten-reepo"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
BACKUP_ROOT="$HOME/None/backup/ctrlui/$SESSION"
SELF="$HOME/None/tmp/ctrlui/$SESSION/run.sh"

PROGRESS="$SOURCE_ROOT/Progress.md"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
ARCHITECTURE="$SOURCE_ROOT/architecture/Architecture.md"

OLD_EVIDENCE="$SOURCE_ROOT/artifacts/runtime-evidence/20261228-163200-UI-COMPACT-SCROLL-03"
TEST_EVIDENCE="$SOURCE_ROOT/artifacts/test-evidence/20261228-163200-UI-COMPACT-SCROLL-03"
RUNTIME_EVIDENCE="$SOURCE_ROOT/artifacts/runtime-evidence"

HISTORY="$SOURCE_ROOT/artifacts/command-history/$SESSION"
HISTORY_MD="$HISTORY.md"
HISTORY_SH="$HISTORY.sh"

# ==================== SETUP ====================
for tool in realpath git python3 sha256sum mkdir cp mv rm find sort; do
  command -v "$tool" >/dev/null 2>&1 || {
    printf 'SETUP=FAIL missing-tool=%s\n' "$tool"
    exit 1
  }
done

GIT_ROOT="$(realpath -e "$GIT_ROOT")"
SOURCE_ROOT="$(realpath -e "$SOURCE_ROOT")"

[[ "$(git -C "$GIT_ROOT" rev-parse --show-toplevel)" == "$GIT_ROOT" ]] || {
  echo "SETUP=FAIL git-root-mismatch"
  exit 1
}
[[ "$(git -C "$GIT_ROOT" branch --show-current)" == "main" ]] || {
  echo "SETUP=FAIL branch-mismatch"
  exit 1
}

BASELINE="$(git -C "$GIT_ROOT" rev-parse HEAD)"
[[ "$BASELINE" == "$EXPECTED_BASELINE" ]] || {
  printf 'SETUP=STOP baseline-mismatch expected=%s actual=%s\n' \
    "$EXPECTED_BASELINE" "$BASELINE"
  exit 1
}

for file in "$PROGRESS" "$BUILD_SCRIPT" "$ARCHITECTURE"; do
  [[ -f "$file" ]] || {
    printf 'SETUP=STOP required-file-missing path=%s\n' "$file"
    exit 1
  }
done

[[ -d "$OLD_EVIDENCE" ]] || {
  printf 'SETUP=STOP old-evidence-directory-missing path=%s\n' "$OLD_EVIDENCE"
  exit 1
}

mkdir -p "$BACKUP_ROOT"

printf 'STATION_SETUP=PASS\n'
printf 'SESSION=%s\n' "$SESSION"
printf 'BASELINE=%s\n' "$BASELINE"
printf 'BRANCH=main\n'
printf 'GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SOURCE_ROOT=%s\n' "$SOURCE_ROOT"

# Backup only touched files that Git does not currently preserve cleanly.
TOUCHED=(
  "ctrlui/Progress.md"
  "ctrlui/ctrlui-build.sh"
  "ctrlui/architecture/Architecture.md"
  "ctrlui/artifacts/runtime-evidence/20261228-163200-UI-COMPACT-SCROLL-03/unit-test.log"
  "ctrlui/artifacts/runtime-evidence/20261228-163200-UI-COMPACT-SCROLL-03/manifest.txt"
  "ctrlui/artifacts/runtime-evidence/20261228-163200-UI-COMPACT-SCROLL-03/build-debug.log"
  "ctrlui/artifacts/test-evidence/20261228-163200-UI-COMPACT-SCROLL-03/unit-test.log"
  "ctrlui/artifacts/test-evidence/20261228-163200-UI-COMPACT-SCROLL-03/manifest.txt"
)

BACKUP_COUNT=0
for rel in "${TOUCHED[@]}"; do
  path="$GIT_ROOT/$rel"
  [[ -f "$path" ]] || continue

  status="$(git -C "$GIT_ROOT" status --porcelain -- "$rel")"
  if [[ -n "$status" ]]; then
    dest="$BACKUP_ROOT/$rel"
    mkdir -p "$(dirname "$dest")"
    cp -p -- "$path" "$dest"
    BACKUP_COUNT=$((BACKUP_COUNT + 1))
  fi
done
printf 'BACKUP_COUNT=%s\n' "$BACKUP_COUNT"

# Preflight evidence moves. Both copies at once would be ambiguous.
for name in unit-test.log manifest.txt; do
  src="$OLD_EVIDENCE/$name"
  dst="$TEST_EVIDENCE/$name"
  if [[ -f "$src" && -e "$dst" ]]; then
    printf 'MUTATE=STOP evidence-destination-conflict file=%s\n' "$name"
    exit 1
  fi
done

# ==================== MUTATE ====================
python3 - "$PROGRESS" "$BUILD_SCRIPT" <<'PY'
import os
import sys
import tempfile
from pathlib import Path

progress_path = Path(sys.argv[1])
build_path = Path(sys.argv[2])

progress = progress_path.read_text(encoding="utf-8")
build = build_path.read_text(encoding="utf-8")

# Prepare Progress entirely in memory before writing either file.
progress = progress.replace(
    "Hoàn tất khảo sát source Cloud và đối chiếu Architecture.md với Sổ neo đặc tả.",
    "Hoàn tất khảo sát source Cloud và đối chiếu quyết định đã duyệt với Sổ neo đặc tả."
)
progress = progress.replace("Architecture.md", "Sổ neo đặc tả")

rules = """## Quy tắc hồ sơ và runtime evidence

- Sổ neo đặc tả trong Project Files là tài liệu bất biến; không sao chép hoặc chỉnh sửa trong Source.
- `Progress.md` là sổ duy nhất lưu quyết định đã duyệt, trạng thái và kế hoạch hiện hành.
- `artifacts/runtime-evidence/` chỉ chứa log đầu ra của các Gradle Build stage.
- `artifacts/test-evidence/` chứa hồ sơ kiểm thử không phải Gradle Build log, gồm Unit Test log và manifest.
- `ctrlui-build.sh` phải lưu log từng Gradle stage vào `artifacts/runtime-evidence/<session>/build-<stage>.log`, kể cả khi stage thất bại.
- Khi Build thất bại, chẩn đoán dựa trên Source Cloud và Gradle Build logs đã đồng bộ; không sinh lệnh khảo sát Local.

"""

if "## Quy tắc hồ sơ và runtime evidence" in progress:
    start = progress.index("## Quy tắc hồ sơ và runtime evidence")
    next_heading = progress.find("\n## ", start + 4)
    if next_heading < 0:
        raise SystemExit("Progress rules block has no following heading")
    progress = progress[:start] + rules.rstrip() + "\n\n" + progress[next_heading + 1:]
else:
    anchor = "## Đã hoàn tất"
    if anchor not in progress:
        raise SystemExit("Progress insertion anchor missing")
    progress = progress.replace(anchor, rules + anchor, 1)

if "Architecture.md" in progress:
    raise SystemExit("Progress still contains Architecture.md reference")

# Patch Build script by line structure, not escaped multi-line text matching.
lines = build.splitlines(keepends=True)

if "EVIDENCE_ROOT=" not in build:
    result_index = next(
        (i for i, line in enumerate(lines) if line.startswith("RESULTS=")),
        None
    )
    if result_index is None:
        raise SystemExit("Build script RESULTS assignment missing")
    lines[result_index + 1:result_index + 1] = [
        'EVIDENCE_ROOT="$SOURCE_ROOT/artifacts/runtime-evidence"\n',
        'EVIDENCE_DIR="$EVIDENCE_ROOT/$SESSION"\n',
    ]

build = "".join(lines)
lines = build.splitlines(keepends=True)

# Create evidence directory only for an actual build, after --check exits.
if 'mkdir -p "$EVIDENCE_DIR"' not in build:
    result_init = next(
        (i for i, line in enumerate(lines) if line.strip() == ': > "$RESULTS"'),
        None
    )
    if result_init is None:
        raise SystemExit("Build results initialization anchor missing")
    lines[result_init + 1:result_init + 1] = [
        'mkdir -p "$EVIDENCE_DIR"\n',
    ]

build = "".join(lines)
lines = build.splitlines(keepends=True)

# Find run_gradle_stage, then locate its rc capture and set -e lines.
function_start = next(
    (i for i, line in enumerate(lines) if line.startswith("run_gradle_stage()")),
    None
)
if function_start is None:
    raise SystemExit("run_gradle_stage function missing")

function_end = next(
    (i for i in range(function_start + 1, len(lines))
     if lines[i].startswith("verify_apk()")),
    None
)
if function_end is None:
    raise SystemExit("run_gradle_stage end boundary missing")

function_lines = lines[function_start:function_end]
rc_index = next(
    (i for i, line in enumerate(function_lines) if line.strip() == "rc=$?"),
    None
)
if rc_index is None:
    raise SystemExit("Gradle stage rc capture missing")

archive_marker = 'mv -f -- "$evidence_tmp" "$EVIDENCE_DIR/build-$label.log"'
if archive_marker not in "".join(function_lines):
    set_e_index = next(
        (i for i in range(rc_index + 1, len(function_lines))
         if function_lines[i].strip() == "set -e"),
        None
    )
    if set_e_index is None:
        raise SystemExit("Gradle stage set -e anchor missing")

    archive_lines = [
        '\n',
        '  # Archive the Gradle-only stage log, including failed stages.\n',
        '  evidence_tmp="$EVIDENCE_DIR/.build-$label.log.tmp.$$"\n',
        '  cp -- "$log" "$evidence_tmp"\n',
        '  mv -f -- "$evidence_tmp" "$EVIDENCE_DIR/build-$label.log"\n',
    ]
    function_lines[set_e_index + 1:set_e_index + 1] = archive_lines
    lines[function_start:function_end] = function_lines

build = "".join(lines)
lines = build.splitlines(keepends=True)

# Add evidence location and contents to the existing report.
if 'printf \'RUNTIME_EVIDENCE_DIR=%s\\n\' "$EVIDENCE_DIR"' not in build:
    run_dir_index = next(
        (i for i, line in enumerate(lines) if 'printf \'RUN_DIR=%s\\n\'' in line),
        None
    )
    if run_dir_index is None:
        raise SystemExit("Build report RUN_DIR anchor missing")
    lines[run_dir_index + 1:run_dir_index + 1] = [
        'printf \'RUNTIME_EVIDENCE_DIR=%s\\n\' "$EVIDENCE_DIR"\n',
    ]

build = "".join(lines)
lines = build.splitlines(keepends=True)

if 'find "$EVIDENCE_DIR" -maxdepth 1 -type f -name \'build-*.log\'' not in build:
    log_anchor = next(
        (i for i, line in enumerate(lines) if line.strip() == 'printf \'\\nLOG_FILES:\\n\''),
        None
    )
    if log_anchor is None:
        raise SystemExit("Build report LOG_FILES anchor missing")
    # Insert the evidence listing immediately before the general LOG_FILES section.
    lines[log_anchor:log_anchor] = [
        "printf '\\nRUNTIME_EVIDENCE_LOGS:\\n'\n",
        'find "$EVIDENCE_DIR" -maxdepth 1 -type f -name \'build-*.log\' -print | sort\n',
    ]

build = "".join(lines)

if "EVIDENCE_ROOT=" not in build or 'build-$label.log' not in build:
    raise SystemExit("Build evidence patch incomplete")

def atomic_write(path: Path, content: str):
    path.parent.mkdir(parents=True, exist_ok=True)
    mode = path.stat().st_mode & 0o777
    fd, temp_name = tempfile.mkstemp(prefix="." + path.name + ".", dir=path.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as handle:
            handle.write(content)
            handle.flush()
            os.fsync(handle.fileno())
        os.chmod(temp_name, mode)
        os.replace(temp_name, path)
    except BaseException:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise

# Both outputs were fully prepared and checked before either atomic replacement.
atomic_write(progress_path, progress)
atomic_write(build_path, build)
print("PATCH_PROGRESS=PASS")
print("PATCH_BUILD_SCRIPT=PASS")
PY

mkdir -p "$TEST_EVIDENCE"

for name in unit-test.log manifest.txt; do
  src="$OLD_EVIDENCE/$name"
  dst="$TEST_EVIDENCE/$name"
  if [[ -f "$src" ]]; then
    mv -- "$src" "$dst"
    printf 'MOVE_TEST_EVIDENCE=PASS file=%s\n' "$name"
  elif [[ -f "$dst" ]]; then
    printf 'MOVE_TEST_EVIDENCE=ALREADY_PRESENT file=%s\n' "$name"
  else
    printf 'MOVE_TEST_EVIDENCE=ABSENT file=%s\n' "$name"
  fi
done

[[ -f "$OLD_EVIDENCE/build-debug.log" ]] || {
  echo "MUTATE=STOP build-debug.log unexpectedly missing"
  exit 1
}

rm -- "$ARCHITECTURE"
rmdir "$(dirname "$ARCHITECTURE")" 2>/dev/null || true
printf 'REMOVE_ARCHITECTURE=PASS\n'

mkdir -p "$(dirname "$HISTORY_MD")"
cat > "$HISTORY_MD.tmp" <<EOF
# $SESSION

- Mục tiêu: Chuẩn hóa sổ tiến độ và phân loại runtime/test evidence.
- Sửa: Progress.md, ctrlui-build.sh.
- Evidence: Gradle stage logs được lưu theo build-<stage>.log.
- Di chuyển: unit-test.log và manifest.txt sang test-evidence.
- Xóa: architecture/Architecture.md theo quyết định hợp nhất hồ sơ.
- Không chạy Gradle trong lệnh này.
- Không sửa Sổ neo đặc tả hoặc bộ kiến thức Termux trong Project Files.
EOF
mv -f -- "$HISTORY_MD.tmp" "$HISTORY_MD"

cp -- "$SELF" "$HISTORY_SH.tmp"
chmod 644 "$HISTORY_SH.tmp"
mv -f -- "$HISTORY_SH.tmp" "$HISTORY_SH"

printf 'COMMAND_HISTORY=PASS\n'

# ==================== REPORT ====================
echo
echo "========== CTRLUI RULES / EVIDENCE REPORT =========="
printf 'SESSION=%s\n' "$SESSION"
printf 'BASELINE=%s\n' "$BASELINE"
printf 'SOURCE_ROOT=%s\n' "$SOURCE_ROOT"

echo
echo "TOUCHED_FILES:"
git -C "$GIT_ROOT" status -s -- \
  ctrlui/Progress.md \
  ctrlui/ctrlui-build.sh \
  ctrlui/architecture/Architecture.md \
  ctrlui/artifacts/runtime-evidence \
  ctrlui/artifacts/test-evidence \
  "ctrlui/artifacts/command-history/$SESSION.md" \
  "ctrlui/artifacts/command-history/$SESSION.sh"

echo
echo "RUNTIME_EVIDENCE:"
find "$RUNTIME_EVIDENCE" -type f -print | sort

echo
echo "TEST_EVIDENCE:"
find "$TEST_EVIDENCE" -maxdepth 1 -type f -print | sort

echo
echo "HASHES:"
sha256sum "$PROGRESS" "$BUILD_SCRIPT" "$HISTORY_MD" "$HISTORY_SH"

echo
echo "BACKUPS:"
if [[ -d "$BACKUP_ROOT" ]]; then
  find "$BACKUP_ROOT" -type f -print | sort
else
  echo "(none)"
fi

echo
echo "GIT_STATUS:"
git -C "$GIT_ROOT" status -s

echo
echo "GIT_DIFF_STAT:"
git -C "$GIT_ROOT" diff HEAD --stat

echo
echo "STATION_MUTATE=PASS"
echo "STATION_REPORT=PASS"
