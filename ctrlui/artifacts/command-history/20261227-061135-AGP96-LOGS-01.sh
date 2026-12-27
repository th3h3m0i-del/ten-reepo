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

# ==================== Setup ====================
SESSION="$(date -u +%Y%m%d-%H%M%S)-AGP96-LOGS-01"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY="$SOURCE_ROOT/artifacts/command-history"
RUN_ROOT="$HOME/None/tmp/ctrlui/20261227-053545-AGP96-RC01-01"
LOG_DIR="$RUN_ROOT/logs"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"

for t in bash realpath git date mkdir chmod cp mv python3 sha256sum; do
  command -v "$t" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$t"
    exit 1
  }
done

[[ -d "$SOURCE_ROOT" && ! -L "$SOURCE_ROOT" ]]
[[ -f "$PROGRESS" && ! -L "$PROGRESS" ]]
[[ -d "$HISTORY" && ! -L "$HISTORY" ]]
[[ -d "$LOG_DIR" && ! -L "$LOG_DIR" ]]

for f in debug-build release-apk-aab explicit-r8; do
  [[ -f "$LOG_DIR/$f.log" ]] || {
    printf 'SETUP | MISSING_LOG=%s\n' "$LOG_DIR/$f.log"
    exit 1
  }
done

[[ ! -e "$HISTORY/$SESSION.md" ]]
[[ ! -e "$HISTORY/$SESSION.sh" ]]

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=a315f5bc0ed30127d5e40ddaac4e3004a321acad\n'
printf 'SETUP | LOG_DIR=%s\n' "$LOG_DIR"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"

# ==================== Mutate ====================
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"
cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

SCRIPT_PATH="$(realpath -e "${BASH_SOURCE[0]:-$0}")"
cp -p "$SCRIPT_PATH" "$HISTORY/.$SESSION.sh.stage"
chmod 700 "$HISTORY/.$SESSION.sh.stage"
mv -f "$HISTORY/.$SESSION.sh.stage" "$HISTORY/$SESSION.sh"

python3 - "$PROGRESS" "$SESSION" "$HISTORY/$SESSION.md" "$LOG_DIR" <<'PY'
from pathlib import Path
import os, stat, sys, tempfile

progress = Path(sys.argv[1])
session, history_ref, log_dir = sys.argv[2:]
text = progress.read_text(encoding="utf-8")
marker = f"## AGP 9.6.0-rc01 log diagnosis — {session}"

addition = (
    f"\n\n{marker}\n\n"
    "- Continues: `20261227-053545-AGP96-RC01-01`.\n"
    "- Runtime evidence: toolchain-check PASS; Debug, Release APK/AAB and explicit R8 exit 1.\n"
    "- APK/AAB and R8 mapping were not created in the reported run.\n"
    "- Root cause remains UNKNOWN pending inspection of the three Gradle logs.\n"
    f"- Log directory: `{log_dir}/`.\n"
    f"- Command history: `{history_ref}` and `{history_ref[:-3]}.sh`.\n"
    "- Product technical configuration remains Pending; no product source/config mutation.\n"
)

if marker not in text:
    fd, candidate = tempfile.mkstemp(prefix=".Progress.atomic.", dir=str(progress.parent))
    try:
        os.fchmod(fd, stat.S_IMODE(progress.stat().st_mode))
        with os.fdopen(fd, "w", encoding="utf-8") as out:
            out.write(text.rstrip() + addition)
            out.flush()
            os.fsync(out.fileno())
        os.replace(candidate, progress)
    except Exception:
        try: os.unlink(candidate)
        except FileNotFoundError: pass
        raise

print("MUTATE | PROGRESS_UPDATED")
PY

python3 - "$HISTORY/.$SESSION.md.stage" "$SESSION" "$LOG_DIR" <<'PY'
from pathlib import Path
import os, sys, tempfile

path = Path(sys.argv[1])
session, log_dir = sys.argv[2:]
content = f"""# {session}

- Status: GENERATED
- Continues: 20261227-053545-AGP96-RC01-01
- Cloud baseline: th3h3m0i-del/ten-reepo main @ a315f5bc0ed30127d5e40ddaac4e3004a321acad
- Objective: Extract current Gradle failure evidence without rerunning builds.
- Scope: Read-only inspection of existing compatibility-test logs.
- Logs: {log_dir}/debug-build.log, release-apk-aab.log, explicit-r8.log.
- Runtime evidence already received: toolchain-check=0; debug-build=1; release-apk-aab=1; explicit-r8=1.
- APK/AAB and mapping.txt were not created.
- Root cause: UNKNOWN until log contents are inspected.
- No product source/config mutation; no dependency installation; no ELF/preload mutation.
- Exact executable: {session}.sh
"""
fd, candidate = tempfile.mkstemp(prefix=".history.", dir=str(path.parent))
with os.fdopen(fd, "w", encoding="utf-8") as out:
    out.write(content)
    out.flush()
    os.fsync(out.fileno())
os.replace(candidate, path)
PY

mv -f "$HISTORY/.$SESSION.md.stage" "$HISTORY/$SESSION.md"

# ==================== Report ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"

python3 - "$LOG_DIR" <<'PY'
from pathlib import Path
import re, sys

root = Path(sys.argv[1])
names = ["debug-build", "release-apk-aab", "explicit-r8"]
pattern = re.compile(
    r"FAILURE:|What went wrong|Exception|error:|Could not|Unable to|"
    r"failed|not found|cannot|unsupported|requires|Caused by:|"
    r"BUILD FAILED|> Task .* FAILED|AAPT2|R8|Kotlin|KSP",
    re.I
)

for name in names:
    path = root / f"{name}.log"
    lines = path.read_text(errors="replace").splitlines()
    print(f"\n===== {name} | {len(lines)} lines | {path.stat().st_size} bytes =====")

    hits = [i for i, line in enumerate(lines) if pattern.search(line)]
    selected = set()
    for i in hits[:24]:
        selected.update(range(max(0, i-2), min(len(lines), i+5)))

    if selected:
        print("--- ERROR MATCHES + CONTEXT ---")
        for i in sorted(selected):
            print(f"{i+1}: {lines[i]}")
    else:
        print("NO_MATCHING_ERROR_SIGNATURE")

    print("--- LAST 70 LINES ---")
    start = max(0, len(lines)-70)
    for i in range(start, len(lines)):
        print(f"{i+1}: {lines[i]}")
PY

printf '\nREPORT | BACKUP\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | HISTORY\n'
ls -lh "$HISTORY/$SESSION.md" "$HISTORY/$SESSION.sh"

printf '\nREPORT | SHA-256\n'
sha256sum "$PROGRESS" "$HISTORY/$SESSION.md" "$HISTORY/$SESSION.sh"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | LOG_EXTRACTION_COMPLETE\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
