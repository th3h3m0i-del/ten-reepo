#!/data/data/com.termux/files/usr/bin/bash
set -u
set -o pipefail
GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
TARGET="$SOURCE_ROOT/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
PROGRESS="$SOURCE_ROOT/Progress.md"
SOURCE_TMP="$(mktemp "$TARGET.tmp.XXXXXX")"
sed '/^import androidx\.compose\.foundation\.layout\.weight$/d' "$TARGET" > "$SOURCE_TMP"
chmod "$(stat -c '%a' "$TARGET")" "$SOURCE_TMP"
mv -f "$SOURCE_TMP" "$TARGET"
PROGRESS_TMP="$(mktemp "$PROGRESS.tmp.XXXXXX")"
awk '
$0 == "## Tiếp theo" {
 print
 print ""
 print "- Workspace Interaction compile repair: bỏ import trực tiếp androidx.compose.foundation.layout.weight do compiler báo INVISIBLE_REFERENCE tại BuildSourceScreen.kt:15; chờ Build/device verification."
 next
}
{print}
' "$PROGRESS" > "$PROGRESS_TMP"
chmod "$(stat -c '%a' "$PROGRESS")" "$PROGRESS_TMP"
mv -f "$PROGRESS_TMP" "$PROGRESS"
