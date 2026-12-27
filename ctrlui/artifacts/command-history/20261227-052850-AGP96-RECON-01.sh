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

# ==================== Setup ====================
SESSION="${CTRLUI_SESSION:-$(date -u +%Y%m%d-%H%M%S)-AGP96-RECON-01}"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY="$SOURCE_ROOT/artifacts/command-history"

BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
LOG_DIR="$HOME/None/tmp/ctrlui/$SESSION/logs"
RECON_REPORT="$LOG_DIR/google-agp-9.6x-recon.txt"

CLOUD_BASELINE="db64f176d0290988a5a3a124236985a8a8095d02"
PREVIOUS_SESSION="20261227-105904-COMPAT-REPAIR-01"

for tool in bash realpath git date mkdir cp chmod mv mktemp \
            sha256sum stat python3; do
  command -v "$tool" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$tool"
    exit 1
  }
done

[[ -d "$SOURCE_ROOT" ]]
[[ -f "$PROGRESS" ]]
[[ -d "$HISTORY" ]]

SCRIPT_PATH="$(realpath -e "${BASH_SOURCE[0]:-$0}")"
[[ -f "$SCRIPT_PATH" ]]

[[ ! -e "$HISTORY/$SESSION.md" ]]
[[ ! -e "$HISTORY/$SESSION.sh" ]]

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | PREVIOUS_SESSION=%s\n' "$PREVIOUS_SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | RECON_TARGET=Google Maven AGP 9.6.x\n'
printf 'SETUP | NETWORK_CLIENT=Python urllib (stdlib)\n'
printf 'SETUP | PROJECT_MUTATION=NONE\n'

# ==================== Mutate ====================
mkdir -p "$BACKUP_DIR" "$LOG_DIR" "$HISTORY"
chmod 700 "$BACKUP_DIR" "$LOG_DIR"

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

# Lưu nguyên văn script vào CTRL-11, không ghi đè lịch sử cũ.
SCRIPT_STAGE="$HISTORY/.$SESSION.sh.stage"
cp -p "$SCRIPT_PATH" "$SCRIPT_STAGE"
chmod 700 "$SCRIPT_STAGE"
mv -f "$SCRIPT_STAGE" "$HISTORY/$SESSION.sh"

cat > "$HISTORY/.$SESSION.md.stage" <<EOF
# $SESSION

- Status: GENERATED
- Continues: $PREVIOUS_SESSION
- Cloud baseline: th3h3m0i-del/ten-reepo main @ $CLOUD_BASELINE
- Objective: Recon official Google Maven AGP 9.6.x artifacts and plugin marker availability.
- Scope: Repository metadata and artifact HTTP inspection only.
- Google Maven: dl.google.com/dl/android/maven2
- Comparator: Gradle Plugin Portal marker artifact.
- No Gradle build, no dependency installation, no project configuration changes.
- Temporary report: ~/None/tmp/ctrlui/$SESSION/logs/google-agp-9.6x-recon.txt
- Backup: ~/None/backup/ctrlui/$SESSION/Progress.md.before
- Exact executable: $SESSION.sh
- Runtime status: GENERATED — awaiting Bosz output review.
EOF
mv -f "$HISTORY/.$SESSION.md.stage" "$HISTORY/$SESSION.md"

python3 - "$PROGRESS" "$SESSION" "$PREVIOUS_SESSION" <<'PY'
from pathlib import Path
import os
import stat
import sys
import tempfile

path = Path(sys.argv[1])
session, previous = sys.argv[2], sys.argv[3]

text = path.read_text(encoding="utf-8")
marker = f"## Google Maven AGP 9.6.x recon — {session}"

if marker not in text:
    addition = (
        f"\n\n{marker}\n\n"
        f"- Continues: `{previous}`.\n"
        "- Runtime repair result: toolchain-check PASS; Debug, Release APK/AAB "
        "and explicit R8 stopped at unresolved AGP plugin marker "
        "`com.android.application:9.6.0`.\n"
        f"- Recon command: `ctrlui/artifacts/command-history/{session}.sh`.\n"
        f"- Recon report: `~/None/tmp/ctrlui/{session}/logs/google-agp-9.6x-recon.txt`.\n"
        "- Next: inspect official Google Maven 9.6.x metadata, AGP POM/module "
        "and plugin marker availability before selecting any version.\n"
        "- Product technical configuration remains Pending.\n"
    )

    fd, candidate = tempfile.mkstemp(
        prefix=".Progress.atomic.", dir=str(path.parent)
    )
    try:
        os.fchmod(fd, stat.S_IMODE(path.stat().st_mode))
        with os.fdopen(fd, "w", encoding="utf-8") as stream:
            stream.write(text.rstrip() + addition)
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(candidate, path)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise
PY

cat > "$LOG_DIR/recon.py" <<'PY'
import re
import sys
import urllib.request
import urllib.error
import xml.etree.ElementTree as ET

BASE = "https://dl.google.com/dl/android/maven2/"
PORTAL = "https://plugins.gradle.org/m2/"
TIMEOUT = 30

def fetch(url):
    request = urllib.request.Request(
        url,
        headers={
            "User-Agent": "CtrlUi-AGP-Recon/1.0",
            "Accept": "application/xml, application/json, */*",
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=TIMEOUT) as response:
            return response.status, response.read(), None
    except urllib.error.HTTPError as error:
        return error.code, error.read(), str(error)
    except Exception as error:
        return None, b"", repr(error)

def marker_dependencies(data):
    try:
        root = ET.fromstring(data)
        result = []
        for dep in root.findall(".//{*}dependency"):
            group = dep.findtext("{*}groupId", default="")
            artifact = dep.findtext("{*}artifactId", default="")
            version = dep.findtext("{*}version", default="")
            result.append(f"{group}:{artifact}:{version}")
        return result
    except Exception as error:
        return [f"PARSE_ERROR={error}"]

print("RECON | GOOGLE_REPOSITORY=" + BASE)

metadata_url = BASE + "com/android/tools/build/gradle/maven-metadata.xml"
status, body, error = fetch(metadata_url)
print(f"GOOGLE_AGP_METADATA_HTTP={status}")

if error:
    print(f"GOOGLE_AGP_METADATA_ERROR={error}")

if status != 200:
    print("VERDICT=UNKNOWN_METADATA_UNAVAILABLE")
    sys.exit(2)

try:
    root = ET.fromstring(body)
except Exception as error:
    print(f"METADATA_XML_PARSE_ERROR={error}")
    sys.exit(2)

last_updated = root.findtext(".//{*}lastUpdated", default="UNKNOWN")
all_versions = [
    node.text.strip()
    for node in root.findall(".//{*}version")
    if node.text and node.text.strip()
]

versions = [
    version for version in all_versions
    if re.match(r"^9\.6\.", version)
]

print(f"GOOGLE_METADATA_LAST_UPDATED={last_updated}")
print(f"AGP_9_6X_VERSION_COUNT={len(versions)}")

if not versions:
    print("AGP_9_6X_VERSIONS=NONE_IN_GOOGLE_METADATA")
    print("VERDICT=NO_9_6X_VERSION_LISTED_BY_GOOGLE")
    sys.exit(0)

print("AGP_9_6X_VERSIONS:")
for version in versions:
    print(f"  {version}")

marker_metadata_url = (
    BASE
    + "com/android/application/"
    + "com.android.application.gradle.plugin/maven-metadata.xml"
)
marker_meta_status, marker_meta_body, marker_meta_error = fetch(
    marker_metadata_url
)
print(f"GOOGLE_MARKER_METADATA_HTTP={marker_meta_status}")

if marker_meta_error:
    print(f"GOOGLE_MARKER_METADATA_ERROR={marker_meta_error}")

if marker_meta_status == 200:
    try:
        marker_root = ET.fromstring(marker_meta_body)
        marker_versions = [
            node.text.strip()
            for node in marker_root.findall(".//{*}version")
            if node.text and node.text.strip()
        ]
        print("GOOGLE_MARKER_9_6X_VERSIONS:")
        for version in marker_versions:
            if re.match(r"^9\.6\.", version):
                print(f"  {version}")
    except Exception as error:
        print(f"GOOGLE_MARKER_METADATA_PARSE_ERROR={error}")

for version in versions:
    print(f"\n===== AGP_VERSION={version} =====")

    agp_pom = (
        BASE
        + f"com/android/tools/build/gradle/{version}/"
        + f"gradle-{version}.pom"
    )
    agp_module = (
        BASE
        + f"com/android/tools/build/gradle/{version}/"
        + f"gradle-{version}.module"
    )

    marker_path = (
        "com/android/application/"
        + f"com.android.application.gradle.plugin/{version}/"
        + f"com.android.application.gradle.plugin-{version}.pom"
    )

    google_marker = BASE + marker_path
    portal_marker = PORTAL + marker_path

    for label, url in (
        ("GOOGLE_AGP_POM", agp_pom),
        ("GOOGLE_AGP_MODULE", agp_module),
        ("GOOGLE_PLUGIN_MARKER_POM", google_marker),
        ("PLUGIN_PORTAL_MARKER_POM", portal_marker),
    ):
        code, data, fetch_error = fetch(url)
        print(f"{label}_HTTP={code}")
        if fetch_error:
            print(f"{label}_ERROR={fetch_error}")

        if label.endswith("PLUGIN_MARKER_POM") and code == 200:
            dependencies = marker_dependencies(data)
            for dependency in dependencies:
                print(f"{label}_DEPENDENCY={dependency}")

        if label == "GOOGLE_AGP_POM" and code == 200:
            try:
                pom = ET.fromstring(data)
                group = pom.findtext("{*}groupId", default="UNKNOWN")
                artifact = pom.findtext("{*}artifactId", default="UNKNOWN")
                pom_version = pom.findtext("{*}version", default="UNKNOWN")
                print(
                    f"GOOGLE_AGP_COORDINATE="
                    f"{group}:{artifact}:{pom_version}"
                )
            except Exception as parse_error:
                print(f"GOOGLE_AGP_POM_PARSE_ERROR={parse_error}")

print("\nRECON | NOTE=HTTP_200_CONFIRMS_ARTIFACT_RETRIEVAL_ONLY")
print("RECON | NOTE=NO_GRADLE_BUILD_OR_COMPATIBILITY_CLAIM")
print("RECON | NOTE=MINIMUM_GRADLE_VERSION_NOT_INFERRED_FROM_VERSION_NAME")
PY

printf '\nMUTATE | START_GOOGLE_MAVEN_RECON\n'

set +e
python3 "$LOG_DIR/recon.py" > "$RECON_REPORT" 2>&1
RECON_EXIT=$?
set -e

printf 'MUTATE | RECON_EXIT=%s\n' "$RECON_EXIT"
printf 'MUTATE | RECON_REPORT=%s\n' "$RECON_REPORT"

# ==================== Report ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"

printf '\nREPORT | GOOGLE_AGP_9_6X_RESULTS:\n'
cat "$RECON_REPORT"

printf '\nREPORT | RECON_EXIT=%s\n' "$RECON_EXIT"

printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "$PROGRESS" \
  "$HISTORY/$SESSION.md" \
  "$HISTORY/$SESSION.sh"

printf '\nREPORT | TEMP_FILES:\n'
find "$LOG_DIR" -maxdepth 1 -type f -print | sort

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$PROGRESS" \
  "$HISTORY/$SESSION.md" \
  "$HISTORY/$SESSION.sh" \
  "$RECON_REPORT"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=OUTPUT_REQUIRED_FOR_ANALYSIS\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
