#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

SESSION="20261227-GITIGNORE-01"
GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
BACKUP_ROOT="$HOME/None/backup/ctrlui/$SESSION"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"
HISTORY_ROOT="$SOURCE_ROOT/artifacts/command-history"
HISTORY_MD="$HISTORY_ROOT/$SESSION.md"
HISTORY_SH="$HISTORY_ROOT/$SESSION.sh"
TARGET="$SOURCE_ROOT/.gitignore"
STAGE="$SOURCE_ROOT/.gitignore.tmp.$SESSION"

mkdir -p "$BACKUP_ROOT" "$TMP_ROOT" "$HISTORY_ROOT"

if [[ -e "$HISTORY_MD" || -e "$HISTORY_SH" ]]; then
  printf 'STOP | HISTORY_ALREADY_EXISTS\n'
  exit 20
fi

if [[ -e "$TARGET" ]]; then
  cp -p "$TARGET" "$BACKUP_ROOT/.gitignore.before"
  printf 'BACKUP | EXISTING_GITIGNORE_SAVED\n'
else
  printf 'BACKUP | NO_PREVIOUS_GITIGNORE\n'
fi

cat > "$STAGE" <<'GITIGNORE_CONTENT'
# Gradle / Kotlin caches
.gradle/
.kotlin/

# Build outputs
**/build/

# Android Studio / IDE
.idea/
*.iml

# Android / native build intermediates
.cxx/
.externalNativeBuild/
captures/

# Machine-local configuration
local.properties

# OS noise
.DS_Store
Thumbs.db

# Crash dumps and local signing material
*.hprof
*.jks
*.keystore
GITIGNORE_CONTENT

mv -f "$STAGE" "$TARGET"
printf 'MUTATE | GITIGNORE_WRITTEN_ATOMICALLY\n'
