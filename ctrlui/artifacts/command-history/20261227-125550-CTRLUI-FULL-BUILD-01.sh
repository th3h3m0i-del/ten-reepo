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
SESSION="$(date -u +%Y%m%d-%H%M%S)-CTRLUI-FULL-BUILD-01"
TMP_DIR="$HOME/None/tmp/ctrlui/$SESSION"
COMMAND_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
RUN_LOG="$TMP_DIR/full-build.log"

mkdir -p "$TMP_DIR" "$HISTORY_DIR"
chmod 700 "$TMP_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | BUILD_SCRIPT=%s\n' "$BUILD_SCRIPT"
printf 'SETUP | CLOUD_BASELINE=f8550798e5164e0c3cd24c41f6bf22af0b8df8b5\n'

[[ -x "$BUILD_SCRIPT" ]]
[[ ! -e "$HISTORY_MD" && ! -e "$HISTORY_SH" ]]

# ==================== MUTATE ====================
cp -p "$COMMAND_SOURCE" "$TMP_DIR/$SESSION.sh.tmp"
chmod 700 "$TMP_DIR/$SESSION.sh.tmp"
mv "$TMP_DIR/$SESSION.sh.tmp" "$HISTORY_SH"

cat > "$TMP_DIR/$SESSION.md.tmp" <<EOF
# $SESSION

- Status: GENERATED — chờ kết quả runtime.
- Repository: th3h3m0i-del/ten-reepo.
- Branch: main.
- Cloud baseline: f8550798e5164e0c3cd24c41f6bf22af0b8df8b5.
- Objective: chạy toàn bộ build pipeline CtrlUi sau khi toolchain check PASS.
- Scope:
  - Chạy ctrlui-build.sh all --fresh.
  - Thứ tự: Debug → Unit Test → Release APK → Release AAB → Fresh R8.
  - Không cài APK, không cài công cụ, không sửa Source nghiệp vụ hoặc dependency.
- Files changed:
  - ctrlui/artifacts/command-history/$SESSION.md
  - ctrlui/artifacts/command-history/$SESSION.sh
- Build outputs/logs: app/build/ và $TMP_DIR.
- Backup: không cần — không ghi đè Source hiện hữu.
- Exact executable: ctrlui/artifacts/command-history/$SESSION.sh.
- Runtime status: GENERATED — chưa có output kiểm chứng.
EOF
mv "$TMP_DIR/$SESSION.md.tmp" "$HISTORY_MD"
printf 'MUTATE | HISTORY_PAIR_CREATED\n'

printf '\nEXECUTION | COMMAND=./ctrlui-build.sh all --fresh\n'
set +e
(
  cd "$SOURCE_ROOT"
  ./ctrlui-build.sh all --fresh
) 2>&1 | tee "$RUN_LOG"
BUILD_EXIT=${PIPESTATUS[0]}
set -e

printf 'EXECUTION | BUILD_EXIT=%s\n' "$BUILD_EXIT"

if [[ "$BUILD_EXIT" -eq 0 ]]; then
  FINAL_STATUS="PASS"
else
  FINAL_STATUS="FAIL"
fi

cat > "$TMP_DIR/$SESSION.md.final" <<EOF
# $SESSION

- Status: $FINAL_STATUS.
- Repository: th3h3m0i-del/ten-reepo.
- Branch: main.
- Cloud baseline: f8550798e5164e0c3cd24c41f6bf22af0b8df8b5.
- Objective: chạy toàn bộ build pipeline CtrlUi sau khi toolchain check PASS.
- Scope:
  - Chạy ctrlui-build.sh all --fresh.
  - Thứ tự: Debug → Unit Test → Release APK → Release AAB → Fresh R8.
  - Không cài APK, không cài công cụ, không sửa Source nghiệp vụ hoặc dependency.
- Files changed:
  - ctrlui/artifacts/command-history/$SESSION.md
  - ctrlui/artifacts/command-history/$SESSION.sh
- Build outputs/logs: app/build/ và $TMP_DIR.
- Backup: không cần — không ghi đè Source hiện hữu.
- Exact executable: ctrlui/artifacts/command-history/$SESSION.sh.
- Runtime status: $FINAL_STATUS — BUILD_EXIT=$BUILD_EXIT.
- Runtime log: $RUN_LOG.
EOF
mv "$TMP_DIR/$SESSION.md.final" "$HISTORY_MD"
printf 'MUTATE | HISTORY_STATUS_UPDATED=%s\n' "$FINAL_STATUS"

# ==================== REPORT ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | BUILD_EXIT=%s\n' "$BUILD_EXIT"
printf 'REPORT | RESULT=%s\n' "$FINAL_STATUS"
printf 'REPORT | BUILD_LOG=%s\n' "$RUN_LOG"

printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "ctrlui/artifacts/command-history/$SESSION.md" \
  "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | BACKUP:\n'
printf '%s\n' "NONE — không ghi đè Source hiện hữu"

printf '\nREPORT | SHA-256:\n'
sha256sum "$HISTORY_MD" "$HISTORY_SH" "$RUN_LOG"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE\n'
exit "$BUILD_EXIT"
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
