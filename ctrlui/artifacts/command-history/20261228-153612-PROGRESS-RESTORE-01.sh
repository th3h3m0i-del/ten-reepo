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
SESSION="$(date +%Y%m%d-%H%M%S)-PROGRESS-RESTORE-01"
CLOUD_BASELINE="a526189940685a1c20fd7adb409d7f277e230562"
RESTORE_COMMIT="8614c40eef56b89cd1e4301604be3c18946847f1"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"
LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"

for tool in realpath git date mkdir chmod mktemp mv cp sha256sum python3; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf 'SETUP_FAIL | MISSING_TOOL=%s\n' "$tool"
        exit 2
    }
done

mkdir -p "$BACKUP_DIR" "$RUN_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$RUN_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | RESTORE_COMMIT=%s\n' "$RESTORE_COMMIT"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | BACKUP_DIR=%s\n' "$BACKUP_DIR"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_DIR/$SESSION.sh"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — PROGRESS RESTORE\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf -- '- Objective: restore clean Progress from verified parent Git commit.\n'
    printf -- '- Cloud baseline: th3h3m0i-del/ten-reepo main@%s\n' "$CLOUD_BASELINE"
    printf -- '- Restore source: parent commit %s\n' "$RESTORE_COMMIT"
    printf -- '- Local HEAD before execution: %s\n' "$LOCAL_HEAD"
    printf -- '- Continues: 20261228-153153-BUILD-SOURCE-SMOKE-RECONCILE-01\n'
    printf -- '- Scope: ctrlui/Progress.md and paired command-history files only.\n'
    printf -- '- Cause: previous command used malformed Base64 payload; confirmed by cloud commit diff.\n'
    printf -- '- Restore method: git show from parent commit, UTF-8 bytes preserved; atomic rename.\n'
    printf -- '- Backup: %s/Progress.md.before\n' "$BACKUP_DIR"
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
    printf -- '- Status: GENERATED\n\n'
    printf '## Preservation\n\n'
    printf '%s\n' '- Existing Progress is backed up and not deleted.'
    printf '%s\n' '- Existing command-history records remain immutable.'
    printf '%s\n' '- No application source or build configuration is changed.'
    printf '%s\n' '- This .sh stores the exact command executed.'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_DIR/$SESSION.md"

PROGRESS_TMP="$(mktemp "$SOURCE_ROOT/.Progress.md.$SESSION.XXXXXX")"
git -C "$GIT_ROOT" show "$RESTORE_COMMIT:ctrlui/Progress.md" > "$PROGRESS_TMP"
chmod 600 "$PROGRESS_TMP"
mv -f "$PROGRESS_TMP" "$PROGRESS"

printf 'MUTATE | RESTORED_FROM=%s:ctrlui/Progress.md\n' "$RESTORE_COMMIT"
printf 'MUTATE | PROGRESS=%s\n' "$PROGRESS"
printf 'MUTATE | HISTORY_MD=%s\n' "$HISTORY_DIR/$SESSION.md"
printf 'MUTATE | HISTORY_SH=%s\n' "$HISTORY_DIR/$SESSION.sh"

# ==================== REPORT ====================
printf '\n===== BACKUP AND HASHES =====\n'
printf 'BACKUP=%s\n' "$BACKUP_DIR/Progress.md.before"
sha256sum "$PROGRESS" "$BACKUP_DIR/Progress.md.before" \
    "$HISTORY_DIR/$SESSION.md" "$HISTORY_DIR/$SESSION.sh"

printf '\n===== RESTORED PROGRESS PREVIEW =====\n'
sed -n '1,100p' "$PROGRESS"

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s --untracked-files=all

printf '\n===== GIT DIFF STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | PROGRESS=RESTORED_FROM_PARENT\n'
printf 'REPORT | HISTORY=CREATED_LOCAL\n'
printf 'REPORT | CLOUD_SYNC=NOT_PERFORMED\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
