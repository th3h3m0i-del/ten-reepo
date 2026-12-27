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

# ==================== SETUP ====================
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
TMP_DIR="$HOME/None/tmp/ctrlui/TOOLCHAIN-CHECK"
SESSION="$(date -u +%Y%m%d-%H%M%S)-CTRLUI-TOOLCHAIN-CHECK-01"
COMMAND_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

mkdir -p "$TMP_DIR" "$HISTORY_DIR"
chmod 700 "$TMP_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | BUILD_SCRIPT=%s\n' "$BUILD_SCRIPT"
printf 'SETUP | CLOUD_BASELINE=103d7d123d028a06242d84e7cc181b599d338ee1\n'

[[ -x "$BUILD_SCRIPT" ]]
[[ ! -e "$HISTORY_MD" && ! -e "$HISTORY_SH" ]]

# ==================== MUTATE ====================
cp -p "$COMMAND_SOURCE" "$TMP_DIR/$SESSION.sh.tmp"
chmod 700 "$TMP_DIR/$SESSION.sh.tmp"
mv "$TMP_DIR/$SESSION.sh.tmp" "$HISTORY_SH"

cat > "$TMP_DIR/$SESSION.md.tmp" <<EOF
# $SESSION

- Status: GENERATED — chờ kiểm tra runtime.
- Repository: th3h3m0i-del/ten-reepo.
- Branch: main.
- Cloud baseline: 103d7d123d028a06242d84e7cc181b599d338ee1.
- Objective: kiểm tra toolchain CtrlUi sau khi chuẩn hóa môi trường gọi SDK native.
- Scope:
  - Chạy duy nhất ctrlui-build.sh --check.
  - Không build, không chạy Unit Test, không cài APK.
  - Không sửa Source nghiệp vụ, dependency hoặc cấu hình.
- Files changed:
  - ctrlui/artifacts/command-history/$SESSION.md
  - ctrlui/artifacts/command-history/$SESSION.sh
- Backup: không cần — không ghi đè file hiện hữu.
- Exact executable: ctrlui/artifacts/command-history/$SESSION.sh.
- Runtime status: GENERATED — chưa có output kiểm chứng.
EOF

mv "$TMP_DIR/$SESSION.md.tmp" "$HISTORY_MD"
printf 'MUTATE | HISTORY_PAIR_CREATED\n'

# ==================== REPORT ====================
printf '\nEXECUTION | COMMAND=./ctrlui-build.sh --check\n'
if (
  cd "$SOURCE_ROOT"
  ./ctrlui-build.sh --check
); then
  CHECK_EXIT=0
else
  CHECK_EXIT=$?
fi
printf 'EXECUTION | CHECK_EXIT=%s\n' "$CHECK_EXIT"

printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "ctrlui/artifacts/command-history/$SESSION.md" \
  "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | BACKUP:\n'
printf '%s\n' "NONE — không ghi đè file hiện hữu"

printf '\nREPORT | SHA-256:\n'
sha256sum "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | TOOLCHAIN_CHECK_EXIT=%s\n' "$CHECK_EXIT"
if [[ "$CHECK_EXIT" -eq 0 ]]; then
  printf 'REPORT | RESULT=CHECK_PASS\n'
else
  printf 'REPORT | RESULT=CHECK_FAIL\n'
fi
printf 'REPORT | SESSION_COMPLETE\n'

exit "$CHECK_EXIT"
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
