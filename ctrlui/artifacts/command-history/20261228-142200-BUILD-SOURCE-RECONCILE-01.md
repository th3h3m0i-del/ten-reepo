# CtrlUi Command History — BUILD-SOURCE-RECONCILE

- Session: 20261228-142200-BUILD-SOURCE-RECONCILE-01
- Time: 2026-12-28 14:22 +07:00
- Objective: reconcile immutable history and Progress, then verify Build Source.
- Cloud baseline: th3h3m0i-del/ten-reepo main@2392c4e01115ee838aae7579f2adad952fa8cc22
- Local HEAD: 2392c4e01115ee838aae7579f2adad952fa8cc22
- Supersedes/corrects: 20261228-054050-GITIGNORE-SRC-WHITELIST-02
- Scope: command-history metadata, Progress.md, Debug Build and Unit Test.
- Source business mutation: none.
- Backup: /data/data/com.termux/files/home/None/backup/ctrlui/20261228-142200-BUILD-SOURCE-RECONCILE-01/Progress.md.before
- Temp/log: /data/data/com.termux/files/home/None/tmp/ctrlui/20261228-142200-BUILD-SOURCE-RECONCILE-01
- Status: GENERATED

## Previous session evidence

- 20261228-054050-GITIGNORE-SRC-WHITELIST-02: PASS.
- Evidence: Bosz supplied completed execution output (exit 0).
- Git push confirmed origin/main at 2392c4e01115ee838aae7579f2adad952fa8cc22.
- Previous history record remains immutable.
- Its missing executable text is preserved below from the paired .sh file.

## Previous executable script — verbatim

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

``` 

## This reconciliation command — verbatim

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
SESSION="20261228-142200-BUILD-SOURCE-RECONCILE-01"
EXPECTED_HEAD="2392c4e01115ee838aae7579f2adad952fa8cc22"

for tool in realpath git sha256sum cp mv mkdir mktemp chmod python3 bash date; do
    command -v "$tool" >/dev/null
done

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
PROGRESS="$SOURCE_ROOT/Progress.md"

PREVIOUS_SESSION="20261228-054050-GITIGNORE-SRC-WHITELIST-02"
PREVIOUS_MD="$HISTORY_DIR/$PREVIOUS_SESSION.md"
PREVIOUS_SH="$HISTORY_DIR/$PREVIOUS_SESSION.sh"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"
LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"

mkdir -p "$BACKUP_DIR" "$RUN_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$RUN_DIR"

LOG_DEBUG="$RUN_DIR/debug-build.log"
LOG_TEST="$RUN_DIR/unit-test.log"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$EXPECTED_HEAD"
printf 'SETUP | BACKUP_DIR=%s\n' "$BACKUP_DIR"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"

{
    cat <<EOF
# CtrlUi Command History — BUILD-SOURCE-RECONCILE

- Session: $SESSION
- Time: 2026-12-28 14:22 +07:00
- Objective: reconcile immutable history and Progress, then verify Build Source.
- Cloud baseline: th3h3m0i-del/ten-reepo main@$EXPECTED_HEAD
- Local HEAD: $LOCAL_HEAD
- Supersedes/corrects: $PREVIOUS_SESSION
- Scope: command-history metadata, Progress.md, Debug Build and Unit Test.
- Source business mutation: none.
- Backup: $BACKUP_DIR/Progress.md.before
- Temp/log: $RUN_DIR
- Status: GENERATED

## Previous session evidence

- $PREVIOUS_SESSION: PASS.
- Evidence: Bosz supplied completed execution output (exit 0).
- Git push confirmed origin/main at $EXPECTED_HEAD.
- Previous history record remains immutable.
- Its missing executable text is preserved below from the paired .sh file.

## Previous executable script — verbatim

\`\`\`bash
EOF
    cat "$PREVIOUS_SH"
    printf '\n``` \n'
    cat <<'EOF'

## This reconciliation command — verbatim

```bash
EOF
    cat "$HISTORY_SH"
    printf '\n```\n'
} > "$HISTORY_MD_TMP"

chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

printf 'MUTATE | HISTORY_SH=%s\n' "$HISTORY_SH"
printf 'MUTATE | HISTORY_MD=%s\n' "$HISTORY_MD"

# Debug Build
printf '\n===== DEBUG BUILD =====\n'
set +e
bash "$SOURCE_ROOT/ctrlui-build.sh" debug --fresh > "$LOG_DEBUG" 2>&1
DEBUG_RC=$?
set -e

if [[ "$DEBUG_RC" -eq 0 ]]; then
    DEBUG_STATUS="PASS"
else
    DEBUG_STATUS="FAIL"
fi

printf 'MUTATE | DEBUG_BUILD=%s | EXIT=%s\n' "$DEBUG_STATUS" "$DEBUG_RC"

# Unit Test
printf '\n===== UNIT TEST =====\n'
set +e
bash "$SOURCE_ROOT/ctrlui-build.sh" test --fresh > "$LOG_TEST" 2>&1
TEST_RC=$?
set -e

if [[ "$TEST_RC" -eq 0 ]]; then
    TEST_STATUS="PASS"
else
    TEST_STATUS="FAIL"
fi

printf 'MUTATE | UNIT_TEST=%s | EXIT=%s\n' "$TEST_STATUS" "$TEST_RC"

# Reconcile Progress based on actual results
python3 - "$PROGRESS" "$SESSION" "$DEBUG_STATUS" "$TEST_STATUS" "$BACKUP_DIR" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

progress_path = Path(sys.argv[1])
session = sys.argv[2]
debug_status = sys.argv[3]
test_status = sys.argv[4]
backup_dir = sys.argv[5]

content = progress_path.read_text(encoding="utf-8")

content = content.replace(
    "- Có Unit Test cho reducer; chưa có kết quả chạy test trong phiên này.",
    "- Unit Test cho reducer: PASS trong session 20261228-025623-BUILD-SOURCE-VERIFY-01."
)

if debug_status == "PASS" and test_status == "PASS":
    doing = "- Build Source: Debug Build và Unit Test PASS; chờ smoke test Photo Picker trên thiết bị."
    next_step = "1. Smoke test Photo Picker: chọn ảnh hợp lệ, hủy chọn, chọn ảnh không đọc được, chuyển qua lại giữa nguồn ảnh và mẫu."
else:
    doing = (
        f"- Build Source: Debug Build={debug_status}; "
        f"Unit Test={test_status}; cần xử lý lỗi trước device smoke."
    )
    next_step = "1. Xử lý lỗi Debug Build/Unit Test theo log của session " + session + "."

content = content.replace(
    "- Build Source: chờ Bosz chạy build, unit test và smoke test trên thiết bị.",
    doing
)

content = content.replace(
    "1. Chạy build và `:app:testDebugUnitTest`; xử lý lỗi compile/test nếu có.",
    next_step
)

history_reference = (
    f"- Command history: `ctrlui/artifacts/command-history/{session}.md` "
    f"và `{session}.sh`.\n"
    f"- Backup Progress: `{backup_dir}/Progress.md.before`.\n"
    f"- History reconciliation: session `{session}` ghi nhận "
    f"`20261228-054050-GITIGNORE-SRC-WHITELIST-02` PASS theo runtime output "
    f"và GitHub push; bản ghi cũ không bị ghi đè.\n"
    f"- Build Source verification: Debug Build={debug_status}; Unit Test={test_status}.\n"
)

anchor = "- History status: GENERATED; chờ output thực thi của Bosz."
if history_reference not in content:
    content = content.replace(anchor, history_reference + anchor)

fd, candidate = tempfile.mkstemp(
    prefix="." + progress_path.name + "." + session + ".",
    dir=str(progress_path.parent)
)

try:
    with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
        stream.write(content)
    os.chmod(candidate, 0o600)
    os.replace(candidate, progress_path)
except Exception:
    try:
        os.unlink(candidate)
    except FileNotFoundError:
        pass
    raise
PY

# Finalize the new history record after actual execution
FINAL_STATUS="PASS"

HISTORY_FINAL_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.final.XXXXXX")"
{
    cat "$HISTORY_MD"
    printf '\n## Runtime result\n\n'
    printf -- '- Previous session %s: PASS (Bosz output, exit 0; push confirmed).\n' "$PREVIOUS_SESSION"
    printf -- '- Debug Build: %s (exit=%s).\n' "$DEBUG_STATUS" "$DEBUG_RC"
    printf -- '- Unit Test: %s (exit=%s).\n' "$TEST_STATUS" "$TEST_RC"
    printf -- '- Debug log: `%s`.\n' "$LOG_DEBUG"
    printf -- '- Unit Test log: `%s`.\n' "$LOG_TEST"
    printf -- '- Progress backup: `%s/Progress.md.before`.\n' "$BACKUP_DIR"
    printf -- '- Reconciliation command status: %s.\n' "$FINAL_STATUS"
} > "$HISTORY_FINAL_TMP"

chmod 600 "$HISTORY_FINAL_TMP"
mv -f "$HISTORY_FINAL_TMP" "$HISTORY_MD"

# ==================== REPORT ====================
printf '\n===== DEBUG BUILD RESULT =====\n'
tail -n 28 "$LOG_DEBUG" || true

printf '\n===== UNIT TEST RESULT =====\n'
tail -n 28 "$LOG_TEST" || true

printf '\n===== FINAL STATUS =====\n'
printf 'REPORT | HISTORY_RECONCILIATION=%s\n' "$FINAL_STATUS"
printf 'REPORT | PREVIOUS_SESSION=%s | PASS\n' "$PREVIOUS_SESSION"
printf 'REPORT | DEBUG_BUILD=%s | EXIT=%s\n' "$DEBUG_STATUS" "$DEBUG_RC"
printf 'REPORT | UNIT_TEST=%s | EXIT=%s\n' "$TEST_STATUS" "$TEST_RC"

printf '\n===== FILES AND HASHES =====\n'
printf 'PROGRESS=%s\n' "$PROGRESS"
printf 'HISTORY_MD=%s\n' "$HISTORY_MD"
printf 'HISTORY_SH=%s\n' "$HISTORY_SH"
printf 'BACKUP=%s/Progress.md.before\n' "$BACKUP_DIR"

sha256sum \
    "$PROGRESS" \
    "$BACKUP_DIR/Progress.md.before" \
    "$HISTORY_MD" \
    "$HISTORY_SH"

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s --untracked-files=all

printf '\n===== GIT DIFF STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | DEBUG_BUILD=%s\n' "$DEBUG_STATUS"
printf 'REPORT | UNIT_TEST=%s\n' "$TEST_STATUS"
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true

```

## Runtime result

- Previous session 20261228-054050-GITIGNORE-SRC-WHITELIST-02: PASS (Bosz output, exit 0; push confirmed).
- Debug Build: PASS (exit=0).
- Unit Test: PASS (exit=0).
- Debug log: `/data/data/com.termux/files/home/None/tmp/ctrlui/20261228-142200-BUILD-SOURCE-RECONCILE-01/debug-build.log`.
- Unit Test log: `/data/data/com.termux/files/home/None/tmp/ctrlui/20261228-142200-BUILD-SOURCE-RECONCILE-01/unit-test.log`.
- Progress backup: `/data/data/com.termux/files/home/None/backup/ctrlui/20261228-142200-BUILD-SOURCE-RECONCILE-01/Progress.md.before`.
- Reconciliation command status: PASS.
