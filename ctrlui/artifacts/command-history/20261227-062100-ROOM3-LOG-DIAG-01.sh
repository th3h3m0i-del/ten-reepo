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

# ==================== Setup ====================
SESSION="20261227-062100-ROOM3-LOG-DIAG-01"
PREVIOUS="20261227-061707-ROOM3-COORD-01"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

TMP_ROOT="$HOME/None/tmp/ctrlui/20261227-105539-COMPAT-01"
TEMP_HOME="$TMP_ROOT/home"
LOG_DIR="$HOME/None/tmp/ctrlui/$PREVIOUS/logs"
GRADLE_LOG_ROOT="$TEMP_HOME/None/tmp/local-fm"

BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
OUT_DIR="$HOME/None/tmp/ctrlui/$SESSION"

for t in realpath git date mkdir chmod cp mv mktemp \
         python3 find sort cat sha256sum; do
  command -v "$t" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$t"
    exit 1
  }
done

[[ -f "$PROGRESS" && -f "$SOURCE_ROOT/Sổ neo đặc tả.md" ]]
[[ -d "$LOG_DIR" && -d "$TEMP_HOME" ]]
[[ ! -e "$HISTORY_DIR/$SESSION.md" ]]
[[ ! -e "$HISTORY_DIR/$SESSION.sh" ]]

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=213ed861fb13b97c1a00e827aed6ce8fb1bb6c89\n'
printf 'SETUP | GRADLE_STAGE_LOGS=%s\n' "$LOG_DIR"
printf 'SETUP | GRADLE_FULL_LOG_ROOT=%s\n' "$GRADLE_LOG_ROOT"

# ==================== Mutate ====================
mkdir -p "$BACKUP_DIR" "$OUT_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$OUT_DIR"

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

HISTORY_TMP="$HISTORY_DIR/.$SESSION.sh.tmp"
cp -p "${BASH_SOURCE[0]}" "$HISTORY_TMP"
chmod 700 "$HISTORY_TMP"
mv -f "$HISTORY_TMP" "$HISTORY_DIR/$SESSION.sh"

# Sửa lỗi literal \n trong đúng block Progress của phiên trước.
python3 - "$PROGRESS" "$SESSION" "$PREVIOUS" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
session, previous = sys.argv[2], sys.argv[3]
content = path.read_text(encoding="utf-8")

old_marker = f"## Room3 coordinate correction — {previous}"
start = content.find(old_marker)

if start < 0:
    raise SystemExit("PROGRESS_ABORT | previous session block not found")

next_heading = content.find("\n## ", start + len(old_marker))
if next_heading < 0:
    next_heading = len(content)

block = content[start:next_heading]
block = block.replace("\\n", "\n")
content = content[:start] + block + content[next_heading:]

marker = f"## Room3 log diagnosis — {session}"
if marker not in content:
    addition = (
        f"\n\n{marker}\n\n"
        f"- Continues: `{previous}`.\\n"
        "- Runtime: toolchain-check PASS; Debug, Release APK/AAB and explicit R8 FAIL (exit 1).\\n"
        "- Room3 artifact coordinates were corrected; build root cause remains UNKNOWN pending log inspection.\\n"
        "- No APK, AAB or mapping.txt was produced in the reported run.\\n"
        f"- Stage logs: `~/None/tmp/ctrlui/{previous}/logs/`.\\n"
        f"- Full Gradle logs: `~/None/tmp/ctrlui/20261227-105539-COMPAT-01/home/None/tmp/local-fm/`.\\n"
        f"- Command history: `ctrlui/artifacts/command-history/{session}.md` and `{session}.sh`.\\n"
        "- Product technical configuration remains Pending.\\n"
    )
    content = content.rstrip() + addition

fd, candidate = tempfile.mkstemp(prefix=".Progress.atomic.", dir=str(path.parent))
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

print("MUTATE | PROGRESS_LITERAL_NEWLINES_REPAIRED")
print(f"MUTATE | DIAGNOSIS_BLOCK={marker}")
PY

cat > "$HISTORY_DIR/$SESSION.md" <<EOF
# $SESSION

- Status: GENERATED
- Continues: $PREVIOUS
- Objective: Extract root-cause evidence from the three failed Gradle stages.
- Cloud baseline: th3h3m0i-del/ten-reepo main @ 213ed861fb13b97c1a00e827aed6ce8fb1bb6c89
- Approved scope: inspect existing logs; no build rerun and no temporary project source mutation.
- Stage logs: ~/None/tmp/ctrlui/$PREVIOUS/logs/
- Full Gradle logs: ~/None/tmp/ctrlui/20261227-105539-COMPAT-01/home/None/tmp/local-fm/
- Progress correction: repair literal newline escapes in previous session block.
- Backup: ~/None/backup/ctrlui/$SESSION/
- Exact executable: $SESSION.sh
- Runtime verdict: previous toolchain-check PASS; Debug, Release APK/AAB, explicit R8 FAIL.
- Root cause: UNKNOWN pending log extraction.
- Product technical configuration remains Pending.
- Cloud status: LOCAL ONLY — awaiting Bosz synchronization.
EOF

# ==================== Report ====================
printf '\nREPORT | STAGE_RESULTS:\n'
cat "$LOG_DIR/stage-results.txt"

printf '\nREPORT | LOG_EXTRACTION:\n'
python3 - "$LOG_DIR" "$GRADLE_LOG_ROOT" <<'PY'
from pathlib import Path
import re
import sys

roots = [Path(sys.argv[1]), Path(sys.argv[2])]
files = []

for root in roots:
    if root.exists():
        files.extend(p for p in root.rglob("*.log") if p.is_file())

files = sorted(set(files))
if not files:
    print("NO_LOG_FILES_FOUND")
    raise SystemExit(0)

pattern = re.compile(
    r"FAILURE:|What went wrong:|Caused by:|Exception|"
    r"Could not (?:find|resolve|GET|HEAD|create)|"
    r"No matching variant|Execution failed for task|"
    r"error:|AAPT2|CANNOT LINK EXECUTABLE|"
    r"undefined symbol|BUILD FAILED|FAILED",
    re.IGNORECASE
)

for path in files:
    try:
        lines = path.read_text(errors="replace").splitlines()
    except OSError as exc:
        print(f"\nLOG_READ_ERROR | {path} | {exc}")
        continue

    print(f"\n===== LOG: {path} =====")
    print(f"LINE_COUNT={len(lines)}")

    matches = [i for i, line in enumerate(lines) if pattern.search(line)]
    if not matches:
        print("NO_KNOWN_ERROR_SIGNATURE_MATCH")
    else:
        windows = []
        for index in matches:
            left, right = max(0, index - 3), min(len(lines), index + 5)
            if windows and left <= windows[-1][1]:
                windows[-1] = (windows[-1][0], max(windows[-1][1], right))
            else:
                windows.append((left, right))

        for left, right in windows[:24]:
            print(f"\n--- LINES {left + 1}-{right} ---")
            for i in range(left, right):
                print(f"{i + 1}: {lines[i]}")

    print("\n--- LAST 35 LINES ---")
    for i, line in enumerate(lines[-35:], start=max(1, len(lines) - 34)):
        print(f"{i}: {line}")

print(f"\nLOG_FILES_SCANNED={len(files)}")
PY

printf '\nREPORT | LOG_PATHS:\n'
find "$LOG_DIR" "$GRADLE_LOG_ROOT" -type f \
  \( -name '*.log' -o -name 'stage-results.txt' \) \
  -print 2>/dev/null | sort

printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh"

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | LOG_DIAGNOSIS=AWAITING_OUTPUT\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
