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
SESSION="20261227-120000-COMPAT-POSTDIAG-01"
COMPAT_SESSION="20261227-105539-COMPAT-01"
BUILD_SESSION="20261227-113000-COMPILESDKMINOR-01"
CLOUD_BASELINE="dd5cfe4e9e96cbf61e7be4e7bcba1c0d27f720fb"

for t in realpath git date mkdir chmod cp mv mktemp find grep sed tail head \
         sha256sum python3 keytool; do
  command -v "$t" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$t"
    exit 1
  }
done

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

COMPAT_ROOT="$HOME/None/tmp/ctrlui/$COMPAT_SESSION"
TEMP_HOME="$COMPAT_ROOT/home"
BUILD_LOG_DIR="$HOME/None/tmp/ctrlui/$BUILD_SESSION/logs"
KEYSTORE="$COMPAT_ROOT/compat-test.keystore"
KEYSTORE_LOG="$HOME/None/tmp/ctrlui/$COMPAT_SESSION/logs/keystore.log"

LOG_DIR="$HOME/None/tmp/ctrlui/$SESSION/logs"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"

DEBUG_LOG="$BUILD_LOG_DIR/debug-build.log"
RELEASE_LOG="$BUILD_LOG_DIR/release-apk-aab.log"

mkdir -p "$LOG_DIR" "$BACKUP_DIR" "$HISTORY_DIR"
chmod 700 "$LOG_DIR" "$BACKUP_DIR"

[[ -f "$PROGRESS" ]]
[[ -d "$COMPAT_ROOT" ]]
[[ -d "$TEMP_HOME" ]]

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | COMPAT_ROOT=%s\n' "$COMPAT_ROOT"
printf 'SETUP | KEYSTORE=%s\n' "$KEYSTORE"
printf 'SETUP | DEBUG_LOG=%s\n' "$DEBUG_LOG"
printf 'SETUP | RELEASE_LOG=%s\n' "$RELEASE_LOG"

# ==================== Mutate ====================
cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

# Lưu đúng executable vào CTRL-11.
cp -p "${BASH_SOURCE[0]}" "$HISTORY_DIR/$SESSION.sh"
chmod 700 "$HISTORY_DIR/$SESSION.sh"

python3 - "$PROGRESS" "$SESSION" "$COMPAT_SESSION" "$BUILD_SESSION" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
session, compat, build = sys.argv[2:]
text = path.read_text(encoding="utf-8")
marker = f"## Compatibility post-build diagnosis — {session}"

if marker not in text:
    text = text.rstrip() + (
        f"\n\n{marker}\n\n"
        f"- Continues: `{build}`; AAR metadata issue cleared by `compileSdkMinor = 1`.\n"
        f"- Diagnostic scope: Debug post-build exit 2 and Release signing failure.\n"
        f"- Compatibility project: `~/None/tmp/ctrlui/{compat}/src/`.\n"
        f"- Logs: `~/None/tmp/ctrlui/{build}/logs/` and Gradle full logs under compatibility TEMP_HOME.\n"
        f"- Keystore: inspect-only; no recreation, overwrite or deletion.\n"
        f"- Command history: `ctrlui/artifacts/command-history/{session}.md` and `{session}.sh`.\n"
        "- Runtime verdict: diagnostic pending; R8 UP-TO-DATE is not a fresh execution proof.\n"
        "- Product technical configuration remains Pending.\n"
    )

fd, candidate = tempfile.mkstemp(prefix=".Progress.atomic.", dir=str(path.parent))
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(text)
    os.chmod(candidate, path.stat().st_mode)
    os.replace(candidate, path)
except Exception:
    try:
        os.unlink(candidate)
    except FileNotFoundError:
        pass
    raise
print("MUTATE | PROGRESS_UPDATED")
PY

{
  printf '# %s\n\n' "$SESSION"
  printf '%s\n' \
    "- Status: GENERATED" \
    "- Continues: $BUILD_SESSION" \
    "- Cloud baseline: th3h3m0i-del/ten-reepo main @ $CLOUD_BASELINE" \
    "- Objective: Diagnose Debug post-build exit 2 and Release keystore access." \
    "- Scope: read logs; inspect keystore without modifying it; create CSR only under session log directory." \
    "- No product source, dependency, build configuration or keystore mutation." \
    "- Backup: ~/None/backup/ctrlui/$SESSION/" \
    "- Logs: ~/None/tmp/ctrlui/$SESSION/logs/" \
    "- Runtime verdict: awaiting output." \
    ""
  printf '## Exact executable\n\n```bash\n'
  cat "$HISTORY_DIR/$SESSION.sh"
  printf '\n```\n'
} > "$LOG_DIR/history.md.tmp"
mv -f "$LOG_DIR/history.md.tmp" "$HISTORY_DIR/$SESSION.md"

# ==================== Report ====================
printf '\nREPORT | KEYSTORE_FILE:\n'
ls -l "$KEYSTORE" 2>&1 || true
sha256sum "$KEYSTORE" 2>&1 || true

printf '\nREPORT | ORIGINAL_KEYTOOL_LOG:\n'
if [[ -f "$KEYSTORE_LOG" ]]; then
  cat "$KEYSTORE_LOG"
else
  printf 'NOT_FOUND=%s\n' "$KEYSTORE_LOG"
fi

printf '\nREPORT | DEBUG_BUILD_LOG_TAIL:\n'
if [[ -f "$DEBUG_LOG" ]]; then
  tail -n 160 "$DEBUG_LOG"
else
  printf 'NOT_FOUND=%s\n' "$DEBUG_LOG"
fi

printf '\nREPORT | DEBUG_FAILURE_MATCHES:\n'
if [[ -f "$DEBUG_LOG" ]]; then
  grep -n -E -i -A5 -B5 \
    'FAIL|ERROR|Exception|What went wrong|BUILD FAILED|zipalign|apksigner|permission|die|GRADLE_FULL_LOG' \
    "$DEBUG_LOG" || true
fi

printf '\nREPORT | GRADLE_FULL_LOGS:\n'
find "$TEMP_HOME/None/tmp/local-fm" -type f \
  \( -name 'gradle-full.log' -o -name 'gradle-version.log' \) \
  -print 2>/dev/null | sort || true

printf '\nREPORT | RELEASE_SIGNING_CONTEXT:\n'
if [[ -f "$RELEASE_LOG" ]]; then
  grep -n -E -A8 -B8 \
    'KeytoolException|Get Key failed|Failed to read key|BUILD FAILED|What went wrong' \
    "$RELEASE_LOG" || true
fi

printf '\nREPORT | KEYSTORE_STORE_READ:\n'
set +e
keytool -list -keystore "$KEYSTORE" \
  -storepass 'CtrlUiCompatStore2026' \
  -alias 'ctrlui-compat' \
  > "$LOG_DIR/keystore-store-check.log" 2>&1
STORE_RC=$?
set -e
printf 'STORE_CHECK_EXIT=%s\n' "$STORE_RC"
cat "$LOG_DIR/keystore-store-check.log"

printf '\nREPORT | PRIVATE_KEY_ACCESS_CHECK:\n'
set +e
keytool -certreq -noprompt \
  -keystore "$KEYSTORE" \
  -storepass 'CtrlUiCompatStore2026' \
  -keypass 'CtrlUiCompatKey2026' \
  -alias 'ctrlui-compat' \
  -file "$LOG_DIR/compat-key-check.csr" \
  > "$LOG_DIR/keystore-private-key-check.log" 2>&1
KEY_RC=$?
set -e
printf 'PRIVATE_KEY_CHECK_EXIT=%s\n' "$KEY_RC"
cat "$LOG_DIR/keystore-private-key-check.log"
[[ ! -f "$LOG_DIR/compat-key-check.csr" ]] || \
  ls -lh "$LOG_DIR/compat-key-check.csr"

printf '\nREPORT | STAGE_RESULTS:\n'
cat "$BUILD_LOG_DIR/stage-results.txt" 2>/dev/null || true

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

printf '\nREPORT | SESSION_COMPLETE=AWAITING_OUTPUT_REVIEW\n'

# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
