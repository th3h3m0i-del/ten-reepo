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
SESSION="20261227-CTRLUI-SDK-ENV-FIX-01"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
TMP_DIR="$HOME/None/tmp/ctrlui/$SESSION"
COMMAND_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

mkdir -p "$BACKUP_DIR" "$TMP_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$TMP_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | CLOUD_BASELINE=6b4cc55db6a35eee4bfb8caca4ffdb9205f20f7e\n'

[[ -f "$BUILD_SCRIPT" ]]
[[ ! -e "$HISTORY_MD" && ! -e "$HISTORY_SH" ]]

# ==================== MUTATE ====================
cp -p "$BUILD_SCRIPT" "$BACKUP_DIR/ctrlui-build.sh.before"

cp -p "$COMMAND_SOURCE" "$TMP_DIR/$SESSION.sh.tmp"
chmod 700 "$TMP_DIR/$SESSION.sh.tmp"
mv "$TMP_DIR/$SESSION.sh.tmp" "$HISTORY_SH"

python3 - "$BUILD_SCRIPT" "$HISTORY_MD" "$SESSION" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

script = Path(sys.argv[1])
history = Path(sys.argv[2])
session = sys.argv[3]

source = script.read_text(encoding="utf-8")

replacements = [
    (
        'if ! "$ZIPALIGN_BIN" -c -v 4 "$apk"',
        'if ! env -u LD_PRELOAD -u LD_AUDIT "$ZIPALIGN_BIN" -c -v 4 "$apk"'
    ),
    (
        'if "$APKSIGNER_BIN" verify --verbose --print-certs "$apk"',
        'if env -u LD_PRELOAD -u LD_AUDIT "$APKSIGNER_BIN" verify --verbose --print-certs "$apk"'
    ),
    (
        '"$AAPT2_BIN" dump badging "$apk"',
        'env -u LD_PRELOAD -u LD_AUDIT "$AAPT2_BIN" dump badging "$apk"'
    ),
    (
        '"$AAPT2_BIN" dump permissions "$apk"',
        'env -u LD_PRELOAD -u LD_AUDIT "$AAPT2_BIN" dump permissions "$apk"'
    ),
    (
        'if jarsigner -verify -verbose -certs "$aab"',
        'if env -u LD_PRELOAD -u LD_AUDIT jarsigner -verify -verbose -certs "$aab"'
    ),
]

for old, new in replacements:
    count = source.count(old)
    if count != 1:
        raise SystemExit(
            f"PATCH_STOP: expected exactly one occurrence, found {count}: {old}"
        )
    source = source.replace(old, new, 1)

fd, candidate = tempfile.mkstemp(
    prefix=".ctrlui-build.sh.atomic.",
    dir=str(script.parent)
)
try:
    with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
        stream.write(source)
    os.chmod(candidate, script.stat().st_mode)
    os.replace(candidate, script)
except Exception:
    try:
        os.unlink(candidate)
    except FileNotFoundError:
        pass
    raise

history.write_text(
    f"""# {session}

- Status: GENERATED — chờ kiểm tra runtime.
- Repository: th3h3m0i-del/ten-reepo.
- Branch: main.
- Cloud baseline: 6b4cc55db6a35eee4bfb8caca4ffdb9205f20f7e.
- Objective: sửa môi trường gọi công cụ native trong hậu kiểm CtrlUi Build.
- Scope:
  - Bỏ LD_PRELOAD và LD_AUDIT khi gọi ZIPALIGN, APKSigner, AAPT2 và jarsigner.
  - Không đổi dependency, version, Gradle config hoặc nghiệp vụ.
  - Không chạy build, không cài APK.
- Files changed:
  - ctrlui/ctrlui-build.sh.
- Backup:
  - ~/None/backup/ctrlui/{session}/ctrlui-build.sh.before.
- Exact executable:
  - ctrlui/artifacts/command-history/{session}.sh.
- Runtime status: GENERATED — chưa có output kiểm chứng.
""",
    encoding="utf-8"
)

print("MUTATE | SDK_NATIVE_ENV_SANITIZED")
print("MUTATE | HISTORY_CREATED")
PY

# ==================== REPORT ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "ctrlui/ctrlui-build.sh" \
  "ctrlui/artifacts/command-history/$SESSION.md" \
  "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum "$BUILD_SCRIPT" "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=GENERATED_AWAITING_RUNTIME_OUTPUT\n'

# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
