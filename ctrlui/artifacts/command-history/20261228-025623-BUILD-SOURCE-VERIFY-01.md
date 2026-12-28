# CtrlUi Command History — BUILD-SOURCE-VERIFY

- Objective: truy dấu Git ignore và chạy Unit Test cho Build Source.
- Source mutation: không sửa Source nghiệp vụ.
- Build: `ctrlui-build.sh test` — chỉ chạy `:app:testDebugUnitTest`.
- Backup: không cần; không ghi đè Source.
- Status ban đầu: GENERATED.

## Nguyên văn khối lệnh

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
SESSION="$(date -u +%Y%m%d-%H%M%S)-BUILD-SOURCE-VERIFY-01"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
SCRIPT_SOURCE="${BASH_SOURCE[0]:-$0}"

for tool in realpath git bash sha256sum cp mv mkdir tee; do
    command -v "$tool" >/dev/null
done

for path in "$GIT_ROOT" "$SOURCE_ROOT" "$HISTORY_DIR"; do
    [[ ! -L "$path" ]] || {
        printf 'SETUP_FAIL | SYMLINK=%s\n' "$path"
        exit 1
    }
done

for path in "$HOME/None" "$HOME/None/tmp" "$HOME/None/tmp/ctrlui"; do
    [[ ! -L "$path" ]] || {
        printf 'SETUP_FAIL | SYMLINK=%s\n' "$path"
        exit 1
    }
done

mkdir -p "$RUN_DIR"
chmod 700 "$RUN_DIR"

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
LOG="$RUN_DIR/unit-test.log"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "$SCRIPT_SOURCE" "$HISTORY_TMP"
chmod 600 "$HISTORY_TMP"
mv -f "$HISTORY_TMP" "$HISTORY_SH"

{
cat <<'HIST'
# CtrlUi Command History — BUILD-SOURCE-VERIFY

- Objective: truy dấu Git ignore và chạy Unit Test cho Build Source.
- Source mutation: không sửa Source nghiệp vụ.
- Build: `ctrlui-build.sh test` — chỉ chạy `:app:testDebugUnitTest`.
- Backup: không cần; không ghi đè Source.
- Status ban đầu: GENERATED.

## Nguyên văn khối lệnh

```bash
HIST
cat "$SCRIPT_SOURCE"
printf '\n```\n'
} > "$HISTORY_MD"
chmod 600 "$HISTORY_MD"

printf 'MUTATE | HISTORY_SCRIPT=%s\n' "$HISTORY_SH"
printf 'MUTATE | HISTORY_RECORD=%s\n' "$HISTORY_MD"

printf '\n===== LOCAL FILE PRESENCE =====\n'
FILES=(
"app/src/main/java/dev/bosz/ctrlui/core/application/build/TemplateCatalog.kt"
"app/src/main/java/dev/bosz/ctrlui/core/application/build/ImageInputValidator.kt"
"app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceState.kt"
"app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceSessionStore.kt"
"app/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
"app/src/test/java/dev/bosz/ctrlui/features/build/BuildSourceReducerTest.kt"
)

for relative in "${FILES[@]}"; do
    absolute="$SOURCE_ROOT/$relative"
    if [[ -f "$absolute" ]]; then
        printf 'FILE_EXISTS | %s | ' "$relative"
        sha256sum "$absolute"
    else
        printf 'FILE_MISSING | %s\n' "$relative"
    fi

    printf 'CHECK_IGNORE | %s\n' "$relative"
    (
        cd "$GIT_ROOT"
        git check-ignore -v --no-index -- "ctrlui/$relative" || true
    )

    printf 'GIT_PATH_STATUS | %s\n' "$relative"
    git -C "$GIT_ROOT" status \
        --short --untracked-files=all --ignored -- "ctrlui/$relative" || true
done

printf '\n===== BUILD SOURCE UNIT TEST =====\n'
set +e
bash "$SOURCE_ROOT/ctrlui-build.sh" test 2>&1 | tee "$LOG"
TEST_RC=${PIPESTATUS[0]}
set -e

if [[ "$TEST_RC" -eq 0 ]]; then
    TEST_STATUS="PASS"
else
    TEST_STATUS="FAIL"
fi

{
    printf '\n## Runtime result\n\n'
    printf -- '- Session: `%s`\n' "$SESSION"
    printf -- '- Unit test: `%s` (exit=%s)\n' "$TEST_STATUS" "$TEST_RC"
    printf -- '- Log: `%s`\n' "$LOG"
    printf -- '- Local HEAD: `%s`\n' "$LOCAL_HEAD"
} >> "$HISTORY_MD"

# ==================== REPORT ====================
printf '\n===== REPORT =====\n'
printf 'REPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | UNIT_TEST=%s\n' "$TEST_STATUS"
printf 'REPORT | UNIT_TEST_EXIT=%s\n' "$TEST_RC"
printf 'REPORT | LOG=%s\n' "$LOG"

printf '\n===== HISTORY HASHES =====\n'
sha256sum "$HISTORY_SH" "$HISTORY_MD"

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s --untracked-files=all

printf '\n===== GIT DIFF STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\n===== IGNORED PATH SUMMARY =====\n'
git -C "$GIT_ROOT" status --short --ignored -- \
    ctrlui/app/src/main/java/dev/bosz/ctrlui/core \
    ctrlui/app/src/main/java/dev/bosz/ctrlui/features \
    ctrlui/app/src/test/java/dev/bosz/ctrlui/features || true

printf '\nREPORT | TEST_STATUS=%s\n' "$TEST_STATUS"
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true

```

## Runtime result

- Session: `20261228-025623-BUILD-SOURCE-VERIFY-01`
- Unit test: `PASS` (exit=0)
- Log: `/data/data/com.termux/files/home/None/tmp/ctrlui/20261228-025623-BUILD-SOURCE-VERIFY-01/unit-test.log`
- Local HEAD: `3d8be1492e320e20684f853d16f6ad358b730657`
