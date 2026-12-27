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
SESSION='20261227-UNIT-TEST-LOG-INSPECT-01'
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
TMP_ROOT="$HOME/None/tmp/ctrlui/20261227-PROGRESS-HISTORY-REPAIR-01"
TEST_LOG="$TMP_ROOT/unit-test.log"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
BASELINE="$(git -C "$GIT_ROOT" rev-parse HEAD)"
BRANCH="$(git -C "$GIT_ROOT" branch --show-current)"

for tool in realpath git cp mkdir chmod cat sed grep tail wc sha256sum; do
  command -v "$tool" >/dev/null 2>&1
done

[[ -f "$TEST_LOG" ]]
[[ "$BRANCH" == main ]]
[[ ! -e "$HISTORY_SH" && ! -e "$HISTORY_MD" ]]

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | BASELINE=%s\n' "$BASELINE"
printf 'SETUP | LOG=%s\n' "$TEST_LOG"

# ==================== MUTATE ====================
mkdir -p "$HISTORY_DIR"
cp -p "$0" "$HISTORY_SH"
chmod 755 "$HISTORY_SH"

cat > "$HISTORY_MD" <<EOF
# $SESSION

- Status: GENERATED — chờ đối chiếu output.
- Continues: 20261227-PROGRESS-HISTORY-REPAIR-01.
- Repository: th3h3m0i-del/ten-reepo.
- Branch: $BRANCH.
- Cloud baseline: $BASELINE.
- Objective: đọc log của :app:testDebugUnitTest để xác định nguyên nhân EXIT=1.
- Scope: chỉ đọc log; không sửa Source, Progress hoặc Anchor.
- Runtime log: $TEST_LOG.
- Script: file .sh đi kèm lưu nguyên văn script thực thi.
EOF

printf 'MUTATE | HISTORY_PAIR_CREATED\n'

# ==================== REPORT ====================
printf '\nREPORT | LOG_SIZE\n'
wc -lc "$TEST_LOG"

printf '\nREPORT | ERROR_MATCHES\n'
grep -niE '(^e:| error |failed|failure|exception|cause:|what went wrong|could not|couldn.t|unresolved reference|compilation error)' "$TEST_LOG" || true

printf '\nREPORT | LOG_HEAD\n'
sed -n '1,220p' "$TEST_LOG"

printf '\nREPORT | LOG_TAIL\n'
tail -n 140 "$TEST_LOG"

printf '\nREPORT | HISTORY\n'
ls -l "$HISTORY_MD" "$HISTORY_SH"
sha256sum "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | GIT_DIFF_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
