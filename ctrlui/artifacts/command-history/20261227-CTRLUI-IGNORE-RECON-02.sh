#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ── SETUP ──────────────────────────────────────────────────────────
SESSION="20261227-CTRLUI-IGNORE-RECON-02"
GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"
HISTORY_ROOT="$SOURCE_ROOT/artifacts/command-history"
HISTORY_MD="$HISTORY_ROOT/$SESSION.md"
HISTORY_SH="$HISTORY_ROOT/$SESSION.sh"
LOG="$TMP_ROOT/recon.log"

mkdir -p "$TMP_ROOT" "$HISTORY_ROOT"

echo "SETUP | SESSION=$SESSION"
echo "SETUP | GIT_ROOT=$GIT_ROOT"
echo "SETUP | SOURCE_ROOT=$SOURCE_ROOT"
echo "SETUP | LOCAL_HEAD=$(git -C "$GIT_ROOT" rev-parse HEAD)"
echo "SETUP | LOG=$LOG"

# ── MUTATE ─────────────────────────────────────────────────────────
printf '%s\n' \
  "# $SESSION" \
  "" \
  "- Purpose: Read-only Local reconnaissance for CtrlUi .gitignore." \
  "- Cloud baseline: badede857c7529f1aa9b1895e95362a9fa4face1." \
  "- Local HEAD: $(git -C "$GIT_ROOT" rev-parse HEAD)" \
  "- Scope: inspect ignore files, generated outputs, caches and local-only files." \
  "- Source mutation: none." \
  "- Runtime result: GENERATED; awaiting Bosz output." \
  "- Log: ~/None/tmp/ctrlui/$SESSION/recon.log" \
  > "$HISTORY_MD"

cp "$0" "$HISTORY_SH"
chmod 600 "$HISTORY_SH"

echo "MUTATE | HISTORY_MD_CREATED"
echo "MUTATE | HISTORY_SH_CREATED"
echo "MUTATE | SOURCE_FILES_CHANGED=0"

# ── REPORT ─────────────────────────────────────────────────────────
{
  echo
  echo "REPORT | EXISTING_GITIGNORE_FILES"
  find "$GIT_ROOT" -name .gitignore -type f -print 2>/dev/null

  echo
  echo "REPORT | EXISTING_GITIGNORE_CONTENTS"
  while IFS= read -r file; do
    echo "--- $file"
    cat "$file"
  done < <(find "$GIT_ROOT" -name .gitignore -type f -print 2>/dev/null)

  echo
  echo "REPORT | GENERATED_CACHE_BUILD_DIRECTORIES"
  find "$SOURCE_ROOT" -type d \
    \( -name .gradle -o -name build -o -name .kotlin \
       -o -name .idea -o -name .cxx -o -name .externalNativeBuild \
       -o -name captures -o -name lint \) -prune -print 2>/dev/null

  echo
  echo "REPORT | MACHINE_LOCAL_OR_GENERATED_FILES"
  find "$SOURCE_ROOT" -type f \
    \( -name local.properties -o -name '*.iml' \
       -o -name '*.apk' -o -name '*.aab' -o -name '*.ap_' \
       -o -name '*.class' -o -name '*.dex' -o -name '*.hprof' \
       -o -name '*.jks' -o -name '*.keystore' \
       -o -name keystore.properties -o -name .DS_Store \) \
    -print 2>/dev/null

  echo
  echo "REPORT | SOURCE_TOP_LEVEL"
  find "$SOURCE_ROOT" -mindepth 1 -maxdepth 2 -print 2>/dev/null | sort

  echo
  echo "REPORT | TRACKED_GENERATED_CANDIDATES"
  git -C "$GIT_ROOT" ls-files \
    'ctrlui/**/.gradle/**' 'ctrlui/**/build/**' \
    'ctrlui/**/.kotlin/**' 'ctrlui/**/local.properties' \
    'ctrlui/**/*.apk' 'ctrlui/**/*.aab' 'ctrlui/**/*.class' \
    'ctrlui/**/*.dex'

  echo
  echo "REPORT | GIT_STATUS_ALL_UNTRACKED"
  git -C "$GIT_ROOT" status --short --untracked-files=all

  echo
  echo "REPORT | CACHE_SIZE"
  for path in "$SOURCE_ROOT/.gradle" "$SOURCE_ROOT/app/build" \
              "$SOURCE_ROOT/.kotlin" "$SOURCE_ROOT/app/.gradle"; do
    if [ -e "$path" ]; then
      du -sh "$path" 2>/dev/null || true
    fi
  done

  echo
  echo "REPORT | SESSION_COMPLETE=RECON_ONLY"
  echo "REPORT | SOURCE_MUTATION=NONE"
} 2>&1 | tee "$LOG"

echo
echo "REPORT | HISTORY_MD=$HISTORY_MD"
echo "REPORT | HISTORY_SH=$HISTORY_SH"
echo "REPORT | LOG=$LOG"
echo "REPORT | GIT_STATUS_FINAL"
git -C "$GIT_ROOT" status -s
echo "REPORT | GIT_DIFF_STAT"
git -C "$GIT_ROOT" diff HEAD --stat
