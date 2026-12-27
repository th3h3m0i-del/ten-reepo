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
SESSION="20261227-141500-ARCH-TREE-01"
CLOUD_BASELINE="1197289b1b317d5e9fda283f504769b897a3a4ba"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"

PROGRESS="$SOURCE_ROOT/Progress.md"
ANCHOR="$SOURCE_ROOT/Sổ neo đặc tả.md"
ARCH_DIR="$SOURCE_ROOT/architecture"
ARCH_FILE="$ARCH_DIR/Architecture.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
TMP_DIR="$HOME/None/tmp/ctrlui/$SESSION"
LOG_DIR="$TMP_DIR/logs"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

SCRIPT_FILE="$(realpath -e "${BASH_SOURCE[0]}")"

for t in realpath git mkdir cp chmod mv sha256sum python3; do
  command -v "$t" >/dev/null 2>&1
done

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"

# ==================== MUTATE ====================
mkdir -p "$BACKUP_DIR" "$TMP_DIR" "$LOG_DIR" \
  "$ARCH_DIR" "$HISTORY_DIR"

chmod 700 "$BACKUP_DIR" "$TMP_DIR" "$LOG_DIR"

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"
cp -p "$ANCHOR" "$BACKUP_DIR/So-neo-dac-ta.md.before"

cp -p "$SCRIPT_FILE" "$TMP_DIR/$SESSION.sh.tmp"
chmod 700 "$TMP_DIR/$SESSION.sh.tmp"
mv "$TMP_DIR/$SESSION.sh.tmp" "$HISTORY_SH"
chmod 700 "$HISTORY_SH"

python3 - \
  "$PROGRESS" \
  "$ANCHOR" \
  "$ARCH_FILE" \
  "$HISTORY_MD" \
  "$HISTORY_SH" \
  "$SESSION" \
  "$CLOUD_BASELINE" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

(
    progress_arg,
    anchor_arg,
    architecture_arg,
    history_md_arg,
    history_sh_arg,
    session,
    cloud_baseline,
) = sys.argv[1:]

progress_path = Path(progress_arg)
anchor_path = Path(anchor_arg)
architecture_path = Path(architecture_arg)
history_md_path = Path(history_md_arg)
history_sh_path = Path(history_sh_arg)

def atomic_write(path: Path, content: str):
    path.parent.mkdir(parents=True, exist_ok=True)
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

architecture = r"""# CtrlUi — Physical Architecture

- Decision: APPROVED
- Approval date: 2026-12-27
- Architecture: Stable Core – Replaceable Providers/Adapters – Independent Orchestration
- Scope: local-first, offline, Android native.
- This document records the approved directory/responsibility tree.
- Directory groups are not automatically one-to-one with Gradle modules.
  The exact Gradle module graph is a separate design decision.

## 1. Approved directory tree

```text
ctrlui/
├── app/
│   └── src/main/
│       ├── kotlin/.../app/
│       │   ├── CtrlUiApp.kt
│       │   ├── AppGraph.kt
│       │   ├── navigation/
│       │   └── lifecycle/
│       └── AndroidManifest.xml
│
├── core/
│   ├── common/
│   ├── model/
│   ├── domain/
│   ├── contracts/
│   └── application/
│
├── orchestration/
│   └── src/main/kotlin/.../
│       ├── registry/
│       ├── capability/
│       ├── resolver/
│       ├── planner/
│       └── fallback/
│
├── data/
│   └── local/
│       └── src/main/kotlin/.../
│           ├── database/
│           ├── dao/
│           ├── entity/
│           ├── mapper/
│           ├── repository/
│           ├── datastore/
│           ├── migration/
│           └── backup/
│
├── providers/
│   ├── analysis/
│   │   ├── dump/
│   │   ├── vision/
│   │   └── hybrid/
│   ├── execution/
│   │   ├── accessibility/
│   │   ├── adb/
│   │   └── shizuku/
│   └── storage/
│       └── local/
│
├── platform/
│   ├── android/
│   ├── accessibility/
│   ├── overlay/
│   ├── media-projection/
│   ├── permission/
│   └── termux/
│
├── features/
│   ├── build/
│   ├── flow/
│   ├── template/
│   ├── simulator/
│   └── live/
│
├── designsystem/
│   ├── theme/
│   ├── components/
│   └── icons/
│
├── testing/
│   ├── fixtures/
│   ├── test-data/
│   └── contract-tests/
│
├── build-logic/
├── gradle/
├── build.gradle.kts
├── settings.gradle.kts
└── gradle.properties
```

## 2. Approved technical baseline

The following versions are the compatibility-tested baseline.
Do not silently replace them with newer or stable alternatives.

| Component | Selected version |
|---|---|
| Android Gradle Plugin | 9.6.0-rc01 |
| Gradle | 9.9.4 |
| Kotlin | 2.5.0 — AGP built-in Kotlin |
| JDK | 21 |
| Java/Kotlin bytecode | 17 |
| KSP | 2.3.16 |
| Compose BOM | 2026.12.00 |
| Room3 | 3.0.3 |
| compileSdk | 37 |
| compileSdkMinor | 1 |
| minSdk | 26 |
| targetSdk | 37 |
| Build Tools | 37.0.0 |

Compatibility evidence:
- Isolated Debug build succeeded.
- Isolated Release APK and AAB builds succeeded.
- Fresh explicit R8 task succeeded.
- Room3/KSP dependencies were part of the tested project.
- The targeted ACCESS_NETWORK_STATE permission was absent after removing unused WorkManager.
- The permission check was targeted, not a complete permission inventory.
- No on-device runtime smoke test has been recorded.

This baseline is approved for architecture and subsequent implementation planning.
It is not a claim that every application feature has already passed runtime testing.

## 3. Dependency rules

1. Core owns canonical models, business rules, use cases, capability contracts,
   provider contracts and normalized error contracts.
2. Core must not depend on Android SDK, Termux, ADB, Accessibility,
   concrete providers or networking.
3. Features invoke application/use-case contracts, not concrete providers.
4. Providers implement Core contracts and remain replaceable.
5. Orchestration owns provider registration, capability resolution,
   planning and explicit fallback policy.
6. Data owns persistence, repository implementations, migration,
   import/export and recovery.
7. Platform isolates Android-specific APIs and permissions.
8. App is the composition root that assembles approved implementations.
9. Simulator must remain offline and must not invoke device execution adapters.
10. Provider code must not override business rules or report false success.

## 4. Data invariants

Canonical models to design before implementation:
- Screen
- Node
- Flow
- Transition
- Action
- Template
- Simulation Result

Node must preserve bounds, properties, provenance and confidence where available.
Dump and Vision observations of the same component must merge into one canonical
Node while retaining source provenance. Different components must not be merged
merely because they are nearby or visually similar.

Flow Previous edits an existing screen and must not create a duplicate screen
or transition. Re-analysis preserves earlier history and does not create a new
Flow screen by itself.

Schema must be versioned. Storage/provider replacement must not silently corrupt
persisted data.

## 5. Local-first and security boundaries

- No Remote Engine, Cloud, Sync or Networking dependency in this phase.
- Termux is optional; Core and the application must not require it.
- WorkManager is excluded by default because the compatibility test found
  no source API usage and it introduced an unnecessary permission.
- No broad Android permissions by default.
- Accessibility, Overlay, MediaProjection, ADB and Shizuku are enabled only
  for explicitly designed features and their required permissions.
- No arbitrary downloaded plugin code or dynamic code execution.

## 6. Next architecture decisions

Before creating the source scaffold:
1. Define the exact Gradle module graph and allowed dependency edges.
2. Define package naming and public/internal API boundaries.
3. Define canonical data models and stable identifiers.
4. Define provider contracts, lifecycle, cancellation and error taxonomy.
5. Define orchestration and capability-resolution state transitions.
6. Define Room3 schema, repository boundaries and migration strategy.
7. Define test layers and provider contract/regression requirements.

Only after these decisions are documented should the physical source scaffold
and Gradle configuration be created.
"""

anchor_section = f"""

## Kiến trúc vật lý đã duyệt — {session}

- Bosz đã duyệt cây thư mục/trách nhiệm vật lý tại `ctrlui/architecture/Architecture.md`.
- Kiến trúc tổng thể: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Cây thư mục không đồng nghĩa mỗi thư mục là một Gradle module.
- Cấu hình compatibility được chọn làm baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0 built-in, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, compileSdk 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Không tự thay AGP RC bằng stable hoặc thay version đã thử nghiệm nếu chưa có quyết định mới.
- Compatibility build đã PASS trên project tách biệt; chưa có on-device smoke test và chưa có full permission inventory.
- WorkManager không thuộc dependency mặc định; chỉ bổ sung nếu có yêu cầu nghiệp vụ nền bền vững được xác định.
- Online/Cloud/Sync/Networking vẫn ngoài phạm vi.
- Chưa tạo source scaffold hoặc Gradle configuration.
- Bước tiếp theo: thiết kế Gradle module graph, package/API boundaries, canonical models, provider contracts, orchestration lifecycle, persistence/migration và test architecture.
- Session: `{session}`.
"""

progress_section = f"""

## Quyết định kiến trúc vật lý — {session}

- Trạng thái: APPROVED — cây thư mục và trách nhiệm.
- Architecture document: `ctrlui/architecture/Architecture.md`.
- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Compatibility baseline đã chọn theo kết quả thử nghiệm: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0 built-in, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Giới hạn bằng chứng: isolated build PASS; chưa có on-device smoke test; permission audit chưa phải inventory toàn bộ.
- Không tạo source scaffold hoặc Gradle configuration trong phiên này.
- Không sửa `ctrlui/build.sh`.
- Tiếp theo: thiết kế dependency graph Gradle, package/API boundaries, canonical models, provider contracts, orchestration lifecycle, persistence/migration và test architecture.
- History: `ctrlui/artifacts/command-history/{session}.md` và `{session}.sh`.
- Backup: `~/None/backup/ctrlui/{session}/`.
"""

architecture_text = architecture.replace("{session}", session)
anchor_text = anchor_path.read_text(encoding="utf-8")
progress_text = progress_path.read_text(encoding="utf-8")

atomic_write(architecture_path, architecture_text)
atomic_write(anchor_path, anchor_text.rstrip() + "\n" + anchor_section)
atomic_write(progress_path, progress_text.rstrip() + "\n" + progress_section)

script_text = history_sh_path.read_text(encoding="utf-8")
history_content = f"""# {session}

- Status: GENERATED; awaiting Bosz runtime output review.
- Cloud baseline: th3h3m0i-del/ten-reepo / main / {cloud_baseline}.
- Scope: record approved physical architecture and tested compatibility baseline.
- Touched: `ctrlui/architecture/Architecture.md`, `ctrlui/Sổ neo đặc tả.md`, `ctrlui/Progress.md`.
- Backup: `~/None/backup/ctrlui/{session}/`.
- Temporary files/logs: `~/None/tmp/ctrlui/{session}/`.
- Existing Local FM build script is not modified.
- No application source scaffold or Gradle configuration is created.
- This record is local until Bosz synchronizes it to GitHub.
- Exact executable follows.

## Exact executable

```bash
{script_text.rstrip()}
```
"""
atomic_write(history_md_path, history_content)

print("MUTATE | ARCHITECTURE_DOCUMENT_CREATED")
print("MUTATE | SPECIFICATION_ANCHOR_UPDATED")
print("MUTATE | PROGRESS_UPDATED")
print("MUTATE | HISTORY_MD_CREATED")
print("MUTATE | HISTORY_SH_CREATED")
PY

# ==================== REPORT ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"

printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "$ARCH_FILE" \
  "$ANCHOR" \
  "$PROGRESS" \
  "$HISTORY_MD" \
  "$HISTORY_SH"

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$ARCH_FILE" \
  "$ANCHOR" \
  "$PROGRESS" \
  "$HISTORY_MD" \
  "$HISTORY_SH"

printf '\nREPORT | LOCAL_HEAD:\n'
git -C "$GIT_ROOT" rev-parse HEAD

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=LOCAL_ONLY_AWAITING_SYNC\n'

# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
