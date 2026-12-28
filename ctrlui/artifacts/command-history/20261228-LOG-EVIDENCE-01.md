# CtrlUi Command History — LOG-EVIDENCE

- Session: 20261228-LOG-EVIDENCE-01
- Time: 2026-12-28 17:15:00 +0700
- Objective: copy existing Debug Build and Unit Test logs into Git-tracked runtime evidence.
- Cloud baseline: main@9692f2587778741b1c0881bd15f8a2f52e44b5c4
- Source session: 20261228-163200-UI-COMPACT-SCROLL-03
- Scope: copy existing logs; create SHA-256 manifest; no source/build/test changes.
- Backup: none; source logs are preserved.
- Evidence: /data/data/com.termux/files/home/ten-reepo/ctrlui/artifacts/runtime-evidence/20261228-163200-UI-COMPACT-SCROLL-03
- Status: EVIDENCE_CAPTURED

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
SESSION="20261228-LOG-EVIDENCE-01"
SOURCE_SESSION="20261228-163200-UI-COMPACT-SCROLL-03"
CLOUD_BASELINE="9692f2587778741b1c0881bd15f8a2f52e44b5c4"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
RUN_DIR="$(realpath -e "$HOME/None/tmp/ctrlui/$SOURCE_SESSION")"

HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
EVIDENCE_DIR="$SOURCE_ROOT/artifacts/runtime-evidence/$SOURCE_SESSION"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
TEMP_DIR="$HOME/None/tmp/ctrlui/$SESSION"

BUILD_LOG="$(realpath -e "$RUN_DIR/build-debug.log")"
TEST_LOG="$(realpath -e "$RUN_DIR/unit-test.log")"

SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"

for tool in realpath git date mkdir chmod cp mktemp mv sha256sum python3; do
    command -v "$tool" >/dev/null 2>&1 || exit 2
done

mkdir -p "$HISTORY_DIR" "$EVIDENCE_DIR" "$BACKUP_DIR" "$TEMP_DIR"
chmod 700 "$BACKUP_DIR" "$TEMP_DIR"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
MANIFEST="$EVIDENCE_DIR/manifest.txt"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | SOURCE_LOG_DIR=%s\n' "$RUN_DIR"
printf 'SETUP | EVIDENCE_DIR=%s\n' "$EVIDENCE_DIR"
printf 'SETUP | BUILD_LOG=%s\n' "$BUILD_LOG"
printf 'SETUP | TEST_LOG=%s\n' "$TEST_LOG"
printf 'SETUP | BACKUP_DIR=%s\n' "$BACKUP_DIR"
printf 'SETUP | TEMP_DIR=%s\n' "$TEMP_DIR"

# ==================== MUTATE ====================
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

python3 - "$BUILD_LOG" "$TEST_LOG" "$EVIDENCE_DIR" "$MANIFEST" <<'PY'
from pathlib import Path
import hashlib
import os
import shutil
import sys
import tempfile
from datetime import datetime, timezone

build_log, test_log, evidence_dir, manifest = map(Path, sys.argv[1:])
evidence_dir.mkdir(parents=True, exist_ok=True)

sources = [
    (build_log, evidence_dir / "build-debug.log"),
    (test_log, evidence_dir / "unit-test.log"),
]

def atomic_copy(source, destination):
    fd, temp_name = tempfile.mkstemp(
        prefix="." + destination.name + ".",
        suffix=".tmp",
        dir=str(destination.parent)
    )
    try:
        with os.fdopen(fd, "wb") as out, source.open("rb") as inp:
            shutil.copyfileobj(inp, out)
            out.flush()
            os.fsync(out.fileno())
        os.chmod(temp_name, 0o600)
        os.replace(temp_name, destination)
    except Exception:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise

def digest(path):
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()

records = []
for source, destination in sources:
    atomic_copy(source, destination)
    records.append({
        "name": destination.name,
        "source": str(source),
        "destination": str(destination),
        "bytes": destination.stat().st_size,
        "sha256": digest(destination),
    })
    print("MUTATE | COPIED=" + destination.name)

lines = [
    "CtrlUi Runtime Evidence",
    "Source session: 20261228-163200-UI-COMPACT-SCROLL-03",
    "Evidence captured: " + datetime.now().astimezone().isoformat(),
    "Build/Test were not rerun by this evidence-copy command.",
    "Results must be determined by reading the captured log contents.",
    "",
]
for item in records:
    lines.extend([
        "[" + item["name"] + "]",
        "Source: " + item["source"],
        "Cloud path: " + item["destination"],
        "Bytes: " + str(item["bytes"]),
        "SHA-256: " + item["sha256"],
        "",
    ])

content = "\n".join(lines) + "\n"
fd, temp_name = tempfile.mkstemp(
    prefix=".manifest.",
    suffix=".tmp",
    dir=str(manifest.parent)
)
try:
    with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
        stream.write(content)
        stream.flush()
        os.fsync(stream.fileno())
    os.chmod(temp_name, 0o600)
    os.replace(temp_name, manifest)
except Exception:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("MUTATE | MANIFEST=" + str(manifest))
PY

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — LOG-EVIDENCE\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf '%s\n' '- Objective: copy existing Debug Build and Unit Test logs into Git-tracked runtime evidence.'
    printf -- '- Cloud baseline: main@%s\n' "$CLOUD_BASELINE"
    printf -- '- Source session: %s\n' "$SOURCE_SESSION"
    printf '%s\n' '- Scope: copy existing logs; create SHA-256 manifest; no source/build/test changes.'
    printf '%s\n' '- Backup: none; source logs are preserved.'
    printf -- '- Evidence: %s\n' "$EVIDENCE_DIR"
    printf '%s\n\n' '- Status: EVIDENCE_CAPTURED'
    printf '%s\n\n' '## Exact command'
    printf '%s\n' '```bash'
    cat "$HISTORY_SH"
    printf '\n%s\n' '```'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

printf 'MUTATE | HISTORY_MD=%s\n' "$HISTORY_MD"
printf 'MUTATE | HISTORY_SH=%s\n' "$HISTORY_SH"
printf 'MUTATE | EVIDENCE_CAPTURE=COMPLETED\n'

# ==================== REPORT ====================
printf '\nREPORT | EVIDENCE_FILES\n'
printf '%s\n' \
    "ctrlui/artifacts/runtime-evidence/$SOURCE_SESSION/build-debug.log" \
    "ctrlui/artifacts/runtime-evidence/$SOURCE_SESSION/unit-test.log" \
    "ctrlui/artifacts/runtime-evidence/$SOURCE_SESSION/manifest.txt"

printf '\nREPORT | HISTORY_FILES\n'
printf '%s\n' \
    "ctrlui/artifacts/command-history/$SESSION.md" \
    "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | BACKUP=NONE_SOURCE_LOGS_PRESERVED\n'

printf '\nREPORT | HASHES\n'
sha256sum \
    "$EVIDENCE_DIR/build-debug.log" \
    "$EVIDENCE_DIR/unit-test.log" \
    "$MANIFEST" \
    "$HISTORY_MD" \
    "$HISTORY_SH"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | DIFF_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | NEXT_ACTION=GIIT_PUSH\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true

```
