# CtrlUi Command History — BUILD-SOURCE-DEVICE-SURVEY

- Session: 20261228-080350-BUILD-SOURCE-DEVICE-SURVEY-01
- Objective: clean Progress duplication and survey device-side APK smoke-test readiness.
- Cloud baseline: th3h3m0i-del/ten-reepo main@578d65acd65426e7ad5c08f5130cfe23ba660777
- Continues: 20261228-142200-BUILD-SOURCE-RECONCILE-01
- Scope: Progress.md and read-only local device survey; no Source business mutation.
- Backup: /data/data/com.termux/files/home/None/backup/ctrlui/20261228-080350-BUILD-SOURCE-DEVICE-SURVEY-01/Progress.md.before
- Temp/log: /data/data/com.termux/files/home/None/tmp/ctrlui/20261228-080350-BUILD-SOURCE-DEVICE-SURVEY-01
- Status: GENERATED

## Executable script — verbatim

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
SESSION="$(date -u +%Y%m%d-%H%M%S)-BUILD-SOURCE-DEVICE-SURVEY-01"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
PROGRESS="$SOURCE_ROOT/Progress.md"
APK="$SOURCE_ROOT/app/build/outputs/apk/debug/app-debug.apk"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"

for tool in realpath git sha256sum cp mv mkdir mktemp chmod python3 date stat; do
    command -v "$tool" >/dev/null
done

mkdir -p "$BACKUP_DIR" "$RUN_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$RUN_DIR"

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | BACKUP_DIR=%s\n' "$BACKUP_DIR"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

python3 - "$PROGRESS" "$SESSION" "$BACKUP_DIR" <<'PY'
from pathlib import Path
import os
import stat
import sys
import tempfile

path = Path(sys.argv[1])
session = sys.argv[2]
backup = sys.argv[3]

content = path.read_text(encoding="utf-8")

duplicate = (
    "1. Smoke test Photo Picker: chọn ảnh hợp lệ, hủy chọn, chọn ảnh không đọc được, chuyển qua lại giữa nguồn ảnh và mẫu.\n"
    "2. Smoke test Photo Picker: chọn ảnh hợp lệ, hủy chọn, chọn ảnh không đọc được, chuyển qua lại giữa nguồn ảnh và mẫu.\n"
)
single = (
    "1. Smoke test Photo Picker: chọn ảnh hợp lệ, hủy chọn, chọn ảnh không đọc được, chuyển qua lại giữa nguồn ảnh và mẫu.\n"
)
content = content.replace(duplicate, single)

stale = "- History status: GENERATED; chờ output thực thi của Bosz.\n"
content = content.replace(stale, "")

reference = (
    f"- Command history: `ctrlui/artifacts/command-history/{session}.md` "
    f"và `{session}.sh`.\n"
    f"- Backup Progress: `{backup}/Progress.md.before`.\n"
    f"- Build Source verification: Debug Build=PASS; Unit Test=PASS "
    f"(session 20261228-142200-BUILD-SOURCE-RECONCILE-01, Bosz runtime output).\n"
    f"- Device smoke: đang chờ khảo sát môi trường và kiểm thử thủ công.\n"
)

anchor = "## File và backup"
if reference not in content:
    content = content.replace(anchor, reference + "\n" + anchor)

mode = stat.S_IMODE(path.stat().st_mode)
fd, candidate = tempfile.mkstemp(
    prefix=f".{path.name}.{session}.",
    dir=str(path.parent)
)
try:
    with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
        stream.write(content)
    os.chmod(candidate, mode)
    os.replace(candidate, path)
except Exception:
    try:
        os.unlink(candidate)
    except FileNotFoundError:
        pass
    raise
PY

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — BUILD-SOURCE-DEVICE-SURVEY\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Objective: clean Progress duplication and survey device-side APK smoke-test readiness.\n'
    printf -- '- Cloud baseline: th3h3m0i-del/ten-reepo main@%s\n' "$LOCAL_HEAD"
    printf -- '- Continues: 20261228-142200-BUILD-SOURCE-RECONCILE-01\n'
    printf -- '- Scope: Progress.md and read-only local device survey; no Source business mutation.\n'
    printf -- '- Backup: %s/Progress.md.before\n' "$BACKUP_DIR"
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
    printf -- '- Status: GENERATED\n\n'
    printf '## Executable script — verbatim\n\n```bash\n'
    cat "$HISTORY_SH"
    printf '\n```\n'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

printf 'MUTATE | PROGRESS=%s\n' "$PROGRESS"
printf 'MUTATE | HISTORY_MD=%s\n' "$HISTORY_MD"
printf 'MUTATE | HISTORY_SH=%s\n' "$HISTORY_SH"

# Read-only device survey
SURVEY_LOG="$RUN_DIR/device-survey.log"
{
    printf '%s\n' '===== DEVICE ====='
    for key in ro.build.version.release ro.build.version.sdk ro.product.manufacturer ro.product.model; do
        if command -v getprop >/dev/null 2>&1; then
            printf '%s=%s\n' "$key" "$(getprop "$key" 2>/dev/null || true)"
        else
            printf '%s=UNAVAILABLE\n' "$key"
        fi
    done

    printf '\n%s\n' '===== AVAILABLE TOOLS ====='
    for tool in adb rish pm am monkey cmd; do
        if command -v "$tool" >/dev/null 2>&1; then
            printf '%s=%s\n' "$tool" "$(command -v "$tool")"
        else
            printf '%s=NOT_FOUND\n' "$tool"
        fi
    done

    printf '\n%s\n' '===== PACKAGE VISIBILITY ====='
    if command -v pm >/dev/null 2>&1; then
        pm path dev.bosz.ctrlui 2>&1 || true
    else
        printf '%s\n' 'PACKAGE_QUERY=UNAVAILABLE'
    fi

    printf '\n%s\n' '===== DEBUG APK ====='
    if [[ -f "$APK" ]]; then
        stat -c 'APK=%n | SIZE=%s | MODE=%a | MTIME=%y' "$APK"
        sha256sum "$APK"
    else
        printf 'APK_MISSING=%s\n' "$APK"
    fi

    printf '\n%s\n' '===== PACKAGE LAUNCHER METADATA ====='
    if command -v aapt >/dev/null 2>&1 && [[ -f "$APK" ]]; then
        aapt dump badging "$APK" 2>&1 | head -n 12 || true
    elif command -v aapt2 >/dev/null 2>&1 && [[ -f "$APK" ]]; then
        printf '%s\n' 'AAPT2_FOUND; launcher metadata not queried by this survey.'
    else
        printf '%s\n' 'AAPT_TOOL=NOT_FOUND'
    fi
} > "$SURVEY_LOG" 2>&1

printf '\n===== DEVICE SURVEY =====\n'
cat "$SURVEY_LOG"

# Finalize history based on successful completion of survey and Progress update
HISTORY_FINAL_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.final.XXXXXX")"
{
    cat "$HISTORY_MD"
    printf '\n## Runtime result\n\n'
    printf -- '- Progress cleanup: PASS.\n'
    printf -- '- Device survey: completed; see `%s`.\n' "$SURVEY_LOG"
    printf -- '- APK installation or launch: NOT ATTEMPTED.\n'
    printf -- '- Source business mutation: none.\n'
    printf -- '- Command execution status: PASS.\n'
} > "$HISTORY_FINAL_TMP"
chmod 600 "$HISTORY_FINAL_TMP"
mv -f "$HISTORY_FINAL_TMP" "$HISTORY_MD"

# ==================== REPORT ====================
printf '\n===== FILES AND HASHES =====\n'
printf 'PROGRESS=%s\n' "$PROGRESS"
printf 'BACKUP=%s/Progress.md.before\n' "$BACKUP_DIR"
printf 'HISTORY_MD=%s\n' "$HISTORY_MD"
printf 'HISTORY_SH=%s\n' "$HISTORY_SH"
printf 'SURVEY_LOG=%s\n' "$SURVEY_LOG"

sha256sum "$PROGRESS" "$BACKUP_DIR/Progress.md.before" "$HISTORY_MD" "$HISTORY_SH"

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s --untracked-files=all

printf '\n===== GIT DIFF STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | PROGRESS_CLEANUP=PASS\n'
printf 'REPORT | DEVICE_SURVEY=PASS\n'
printf 'REPORT | APK_INSTALL_OR_LAUNCH=NOT_ATTEMPTED\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true

```

## Runtime result

- Progress cleanup: PASS.
- Device survey: completed; see `/data/data/com.termux/files/home/None/tmp/ctrlui/20261228-080350-BUILD-SOURCE-DEVICE-SURVEY-01/device-survey.log`.
- APK installation or launch: NOT ATTEMPTED.
- Source business mutation: none.
- Command execution status: PASS.
