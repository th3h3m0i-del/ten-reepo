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
SESSION="$(date -u +%Y%m%d-%H%M%S)-GITIGNORE-SRC-WHITELIST-02"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
TARGET="$SOURCE_ROOT/.gitignore"
SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"

for tool in realpath git sha256sum cp mv mkdir mktemp chmod; do
    command -v "$tool" >/dev/null
done

mkdir -p "$BACKUP_DIR" "$RUN_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$RUN_DIR"

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"

printf '%s\n' "SETUP | SESSION=$SESSION"
printf '%s\n' "SETUP | GIT_ROOT=$GIT_ROOT"
printf '%s\n' "SETUP | SOURCE_ROOT=$SOURCE_ROOT"
printf '%s\n' "SETUP | LOCAL_HEAD=$LOCAL_HEAD"

# ==================== MUTATE ====================
cp -p "$TARGET" "$BACKUP_DIR/.gitignore.before"

TMP_IGNORE="$(mktemp "$SOURCE_ROOT/.gitignore.$SESSION.XXXXXX")"

printf '%s\n' \
'# Gradle / Kotlin caches' \
'.gradle/' \
'.kotlin/' \
'' \
'# Build outputs' \
'**/build/' \
'!**/src/**/build/' \
'' \
'# Android Studio / IDE' \
'.idea/' \
'*.iml' \
'' \
'# Android / native build intermediates' \
'.cxx/' \
'.externalNativeBuild/' \
'captures/' \
'' \
'# Machine-local configuration' \
'local.properties' \
'' \
'# OS noise' \
'.DS_Store' \
'Thumbs.db' \
'' \
'# Crash dumps and local signing material' \
'*.hprof' \
'*.jks' \
'*.keystore' > "$TMP_IGNORE"

chmod 600 "$TMP_IGNORE"
mv -f "$TMP_IGNORE" "$TARGET"

TMP_HISTORY_SH="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "$SCRIPT_SOURCE" "$TMP_HISTORY_SH"
chmod 600 "$TMP_HISTORY_SH"
mv -f "$TMP_HISTORY_SH" "$HISTORY_SH"

TMP_HISTORY_MD="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"

printf '%s\n' \
"# CtrlUi Command History — GITIGNORE-SRC-WHITELIST" \
'' \
"- Session: $SESSION" \
"- Objective: whitelist Source trong src/**/build/ khỏi Git ignore." \
"- Cloud baseline: th3h3m0i-del/ten-reepo main@8af9ac067b381763381ad0bda3eaa4b5591e2da9" \
"- Local HEAD: $LOCAL_HEAD" \
"- Approved target: ctrlui/.gitignore" \
"- Backup: $BACKUP_DIR/.gitignore.before" \
"- Temp: $RUN_DIR" \
"- Status: GENERATED" \
'' \
'## Executable script' \
'' \
'Bản thực thi nguyên văn được lưu trong file .sh cùng session.' > "$TMP_HISTORY_MD"

chmod 600 "$TMP_HISTORY_MD"
mv -f "$TMP_HISTORY_MD" "$HISTORY_MD"

printf '%s\n' "MUTATE | TARGET=$TARGET"
printf '%s\n' "MUTATE | HISTORY_SH=$HISTORY_SH"
printf '%s\n' "MUTATE | HISTORY_MD=$HISTORY_MD"

# ==================== REPORT ====================
printf '\n%s\n' "===== IGNORE CHECK ====="

for relative in \
"app/src/main/java/dev/bosz/ctrlui/core/application/build/TemplateCatalog.kt" \
"app/src/main/java/dev/bosz/ctrlui/core/application/build/ImageInputValidator.kt" \
"app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceState.kt" \
"app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceSessionStore.kt" \
"app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt" \
"app/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt" \
"app/build/outputs/apk/debug/app-debug.apk"
do
    printf '\n%s\n' "PATH=$relative"
    git -C "$GIT_ROOT" check-ignore -v --no-index "ctrlui/$relative" || true
    git -C "$GIT_ROOT" status --short --ignored -- "ctrlui/$relative" || true
done

printf '\n%s\n' "===== BACKUP AND HASHES ====="
printf '%s\n' "BACKUP=$BACKUP_DIR/.gitignore.before"
sha256sum "$TARGET" "$BACKUP_DIR/.gitignore.before" "$HISTORY_SH" "$HISTORY_MD"

printf '\n%s\n' "===== GIT STATUS ====="
git -C "$GIT_ROOT" status -s --untracked-files=all

printf '\n%s\n' "===== GIT DIFF STAT ====="
git -C "$GIT_ROOT" diff HEAD --stat

printf '\n%s\n' "REPORT | SESSION=$SESSION"
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
