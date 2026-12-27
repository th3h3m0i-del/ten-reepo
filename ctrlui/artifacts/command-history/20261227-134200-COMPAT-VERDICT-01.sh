#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION="20261227-134200-COMPAT-VERDICT-01"
GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
TMP_DIR="$HOME/None/tmp/ctrlui/$SESSION"
LOG_DIR="$TMP_DIR/logs"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | SESSION=%s\n' "$SESSION"

# ==================== MUTATE ====================
cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

# Lưu chính xác script thực thi thành artifact .sh mới.
cp -p "${BASH_SOURCE[0]}" "$TMP_DIR/$SESSION.history.tmp"
chmod 700 "$TMP_DIR/$SESSION.history.tmp"
mv "$TMP_DIR/$SESSION.history.tmp" "$HISTORY_SH"

python3 - "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH" "$SESSION" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

progress_path = Path(sys.argv[1])
history_md = Path(sys.argv[2])
history_sh = Path(sys.argv[3])
session = sys.argv[4]

section = f"""
## Compatibility build verdict — {session}

- Continues: `20261227-123000-COMPAT-FIX-01`.
- Runtime verdict: PASS — isolated compatibility build pipeline.
- Six stages exit 0: manifest-dependency-diagnosis, manifest-after-decision, toolchain-check, debug-build, release-apk-aab, explicit-r8.
- Outputs: Debug APK 14 MB; Release APK 833 KB; Release AAB 1.8 MB; R8 mapping.txt 15 MB.
- R8: fresh `:app:minifyReleaseWithR8` execution; `BUILD SUCCESSFUL`, 27 actionable tasks executed.
- Manifest: targeted `ACCESS_NETWORK_STATE` permission absent after WorkManager removal; this is not a full permission inventory.
- WorkManager: no source API usage found; removed only from isolated compatibility project after dependency/manifest diagnosis.
- Signing: existing PKCS12 keystore unchanged; SHA-256 `823aeee6f131838196a2fb40f5e0ed9e4717b00e76d3413309fd06491322eabb`.
- Caveat: manifest provenance lines were not emitted in the final report; diagnosis output recorded `WORK_MANAGER_MANIFEST_ORIGIN=True`.
- Scope limitation: no on-device runtime smoke test; this PASS does not approve the product technical configuration.
- Previous history remains unchanged: `ctrlui/artifacts/command-history/20261227-123000-COMPAT-FIX-01.md`.
- Follow-up history: `ctrlui/artifacts/command-history/{session}.md` and `{session}.sh`.
- Backup: `~/None/backup/ctrlui/{session}/`.
- Logs from tested build: `~/None/tmp/ctrlui/20261227-123000-COMPAT-FIX-01/logs/`.
- Product technical configuration: Pending; UI/UX and scaffold remain blocked.
- Next: prepare technical configuration proposal, including RC stability assessment and outstanding device smoke test.
""".replace("{session}", session)

current = progress_path.read_text(encoding="utf-8")
updated = current.rstrip() + "\n\n" + section.lstrip()

def atomic_write(path: Path, content: str):
    fd, candidate = tempfile.mkstemp(
        prefix=f".{path.name}.atomic.",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(content)
        os.replace(candidate, path)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise

atomic_write(progress_path, updated)

script_text = history_sh.read_text(encoding="utf-8")
history_content = f"""# {session}

- Status: PASS — isolated compatibility build pipeline.
- Continues: `20261227-123000-COMPAT-FIX-01`.
- Cloud baseline before this record: `th3h3m0i-del/ten-reepo` / `main` / `7dad62246dc20c4e977d5c1085028ca77fdf0ca4`.
- Scope: update Progress and create a new CTRL-11 follow-up record only.
- Runtime evidence: six build/diagnostic stages exit 0; Debug APK, Release APK/AAB and fresh R8 execution succeeded.
- Output sizes: Debug APK 14 MB; Release APK 833 KB; Release AAB 1.8 MB; mapping.txt 15 MB.
- Permission scope: targeted ACCESS_NETWORK_STATE absent; not a full permission inventory.
- Signing: existing PKCS12 keystore unchanged.
- Limitation: no device runtime smoke test; product technical configuration remains Pending.
- Previous history was not overwritten.
- Backup: `~/None/backup/ctrlui/{session}/`.
- This record stores the exact executable script below.

## Exact executable

```bash
{script_text.rstrip()}
```
"""
atomic_write(history_md, history_content)
print("MUTATE | PROGRESS_UPDATED")
print("MUTATE | HISTORY_MD_CREATED")
print("MUTATE | HISTORY_SH_CREATED")
PY

# ==================== REPORT ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "$PROGRESS" \
  "$HISTORY_MD" \
  "$HISTORY_SH"

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | LOCAL_HEAD:\n'
git -C "$GIT_ROOT" rev-parse HEAD

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=LOCAL_ONLY_AWAITING_SYNC\n'
