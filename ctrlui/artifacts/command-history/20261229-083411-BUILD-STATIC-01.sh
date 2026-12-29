#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

GIT_ROOT="$HOME/ten-reepo"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
SESSION_ID="${CTRLUI_SESSION_ID:?}"
BACKUP_ROOT="$HOME/None/backup/ctrlui/$SESSION_ID"
HISTORY_ROOT="$SOURCE_ROOT/artifacts/command-history"
HISTORY_ID="$SESSION_ID"
HISTORY_SH="$HISTORY_ROOT/$HISTORY_ID.sh"
HISTORY_MD="$HISTORY_ROOT/$HISTORY_ID.md"

mkdir -p "$BACKUP_ROOT" "$HISTORY_ROOT"

backup_file() {
    local file="$1"
    if [ -f "$GIT_ROOT/$file" ]; then
        mkdir -p "$BACKUP_ROOT/$(dirname "$file")"
        cp -p "$GIT_ROOT/$file" "$BACKUP_ROOT/$file"
    fi
}

write_file() {
    local target="$1"
    local content="$2"
    local dir
    local temp
    dir="$(dirname "$target")"
    mkdir -p "$dir"
    temp="$(mktemp "$dir/.ctrlui-write.XXXXXX")"
    printf '%s' "$content" > "$temp"
    if [ -f "$target" ]; then
        chmod --reference="$target" "$temp" 2>/dev/null || true
    fi
    mv -f "$temp" "$target"
}

backup_file "ctrlui/Progress.md"
backup_file "ctrlui/platform/android/build.gradle.kts"
backup_file "ctrlui/app/src/main/java/com/ctrlui/app/AppGraph.kt"

printf 'MUTATE: source contract and adapter implementation are not applied by this recovery-safe command.\n'
printf 'MUTATE: preserving current files; exact model signatures and Gradle configuration must be reconciled first.\n'

cp "$CTRLUI_SCRIPT_FILE" "$HISTORY_SH"
chmod 0644 "$HISTORY_SH"

cat > "$HISTORY_MD.tmp" <<EOF
# $HISTORY_ID

- Status: GENERATED
- Scope: BUILD-STATIC
- Purpose: Recover command formatting and preserve existing local state.
- Baseline: 3cdfb66d9bf244be595454cc86c1bfacd0c18407
- Backup: $BACKUP_ROOT
- Execution: Setup → Mutate → Report
- Notes: No feature source files modified; implementation awaits verified source signatures.
EOF
mv -f "$HISTORY_MD.tmp" "$HISTORY_MD"

CTRLUI_SCRIPT_FILE="$CTRLUI_SCRIPT_FILE"
