#!/data/data/com.termux/files/usr/bin/bash
set -uo pipefail

SESSION="20261229-WORKSPACE-FIT-VIEWPORT-VERIFY-01"
HOME_REAL="$(realpath "$HOME")"
GIT_ROOT="$(git -C "$HOME_REAL/ten-reepo" rev-parse --show-toplevel)"
GIT_ROOT="$(realpath "$GIT_ROOT")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
TMP_DIR="$HOME_REAL/None/tmp/ctrlui/$SESSION"
EVIDENCE_DIR="$SOURCE_ROOT/artifacts/test-evidence/$SESSION"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
BUILD_LOG="$TMP_DIR/build-orchestrator.log"
INSTALL_LOG="$EVIDENCE_DIR/install.log"
LAUNCH_LOG="$EVIDENCE_DIR/launch.log"
PROCESS_LOG="$EVIDENCE_DIR/process.txt"
LOGCAT_LOG="$EVIDENCE_DIR/logcat-pid.log"
SCREENSHOT="$EVIDENCE_DIR/startup.png"

mkdir -p "$TMP_DIR" "$EVIDENCE_DIR" "$HISTORY_DIR"

echo "===== SETUP ====="
SETUP_STATUS="PASS"
MUTATE_STATUS="NOT_RUN"
REPORT_STATUS="PENDING"
SERIAL=""
APK_PATH=""

for tool in bash git adb sha256sum awk sed tee; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf 'MISSING_TOOL=%s\n' "$tool"
        SETUP_STATUS="FAIL"
    fi
done

if [[ ! -f "$BUILD_SCRIPT" ]]; then
    echo "BUILD_ORCHESTRATOR=MISSING"
    SETUP_STATUS="FAIL"
else
    echo "BUILD_ORCHESTRATOR=$BUILD_SCRIPT"
fi

if [[ "$SETUP_STATUS" == "PASS" ]]; then
    DEVICE_LIST="$TMP_DIR/adb-devices.txt"
    adb devices -l | tee "$DEVICE_LIST"

    mapfile -t CONNECTED_DEVICES < <(
        awk 'NR > 1 && $2 == "device" {print $1}' "$DEVICE_LIST"
    )

    if [[ "${#CONNECTED_DEVICES[@]}" -ne 1 ]]; then
        printf 'DEVICE_COUNT=%s\n' "${#CONNECTED_DEVICES[@]}"
        echo "SETUP_REASON=Requires exactly one ADB device in state device"
        SETUP_STATUS="FAIL"
    else
        SERIAL="${CONNECTED_DEVICES[0]}"
        printf 'ADB_SERIAL=%s\n' "$SERIAL"
    fi
fi

printf 'SETUP_STATUS=%s\n' "$SETUP_STATUS"
printf 'GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'EVIDENCE_DIR=%s\n' "$EVIDENCE_DIR"

echo "===== MUTATE ====="

if [[ "$SETUP_STATUS" == "PASS" ]]; then
    echo "BUILD_STAGE=START"

    if bash "$BUILD_SCRIPT" debug >"$BUILD_LOG" 2>&1; then
        BUILD_STATUS="PASS"
    else
        BUILD_STATUS="FAIL"
    fi

    cat "$BUILD_LOG"
    printf 'BUILD_STATUS=%s\n' "$BUILD_STATUS"

    if [[ "$BUILD_STATUS" == "PASS" ]]; then
        APK_PATH="$(
            sed -n 's/^APK_PATH=//p' "$BUILD_LOG" | tail -n 1
        )"

        if [[ -n "$APK_PATH" && "$APK_PATH" != /* ]]; then
            APK_PATH="$SOURCE_ROOT/$APK_PATH"
        fi

        if [[ -z "$APK_PATH" || ! -f "$APK_PATH" ]]; then
            echo "APK_STATUS=FAIL"
            echo "APK_REASON=Current Orchestrator output has no usable APK_PATH"
            MUTATE_STATUS="FAIL"
        else
            printf 'APK_PATH=%s\n' "$APK_PATH"
            echo "INSTALL_STAGE=START"

            if adb -s "$SERIAL" install -r "$APK_PATH" >"$INSTALL_LOG" 2>&1; then
                INSTALL_STATUS="PASS"
            else
                INSTALL_STATUS="FAIL"
            fi

            cat "$INSTALL_LOG"
            printf 'INSTALL_STATUS=%s\n' "$INSTALL_STATUS"

            if [[ "$INSTALL_STATUS" == "PASS" ]]; then
                echo "LAUNCH_STAGE=START"

                if adb -s "$SERIAL" shell am start -W \
                    -n dev.bosz.ctrlui/.app.MainActivity \
                    >"$LAUNCH_LOG" 2>&1; then
                    LAUNCH_STATUS="PASS"
                else
                    LAUNCH_STATUS="FAIL"
                fi

                cat "$LAUNCH_LOG"
                printf 'LAUNCH_STATUS=%s\n' "$LAUNCH_STATUS"

                sleep 2

                PID="$(
                    adb -s "$SERIAL" shell pidof dev.bosz.ctrlui \
                    2>/dev/null | tr -d '\r' | awk '{print $1}'
                )"

                {
                    printf 'SERIAL=%s\n' "$SERIAL"
                    printf 'PID=%s\n' "${PID:-NOT_FOUND}"
                    adb -s "$SERIAL" shell dumpsys activity activities \
                        | grep -E 'mResumedActivity|topResumedActivity' \
                        | tail -n 3 || true
                } >"$PROCESS_LOG"

                if [[ -n "$PID" ]]; then
                    adb -s "$SERIAL" logcat -d --pid="$PID" -v threadtime \
                        >"$LOGCAT_LOG" 2>&1
                    PROCESS_STATUS="PASS"
                else
                    printf 'PROCESS_STATUS=FAIL\n' >>"$PROCESS_LOG"
                    printf 'PID_NOT_FOUND\n' >"$LOGCAT_LOG"
                    PROCESS_STATUS="FAIL"
                fi

                if adb -s "$SERIAL" exec-out screencap -p >"$SCREENSHOT" \
                    && [[ -s "$SCREENSHOT" ]]; then
                    SCREENSHOT_STATUS="PASS"
                else
                    SCREENSHOT_STATUS="FAIL"
                fi

                printf 'PROCESS_STATUS=%s\n' "$PROCESS_STATUS"
                printf 'SCREENSHOT_STATUS=%s\n' "$SCREENSHOT_STATUS"

                if [[ "$LAUNCH_STATUS" == "PASS" \
                   && "$PROCESS_STATUS" == "PASS" \
                   && "$SCREENSHOT_STATUS" == "PASS" ]]; then
                    MUTATE_STATUS="PASS"
                else
                    MUTATE_STATUS="FAIL"
                fi
            else
                MUTATE_STATUS="FAIL"
            fi
        fi
    else
        MUTATE_STATUS="FAIL"
        echo "STOP_REASON=Build failed; installation skipped"
    fi
else
    echo "STOP_REASON=Setup failed; Build and device actions skipped"
    MUTATE_STATUS="NOT_RUN"
fi

printf 'MUTATE_STATUS=%s\n' "$MUTATE_STATUS"

cat >"$EVIDENCE_DIR/summary.md" <<EOF
# Workspace Fit Viewport — Device Verification

- Session: $SESSION
- Build: ${BUILD_STATUS:-NOT_RUN}
- APK: ${APK_PATH:-NOT_AVAILABLE}
- Install: ${INSTALL_STATUS:-NOT_RUN}
- Launch: ${LAUNCH_STATUS:-NOT_RUN}
- Process: ${PROCESS_STATUS:-NOT_RUN}
- Screenshot: ${SCREENSHOT_STATUS:-NOT_RUN}

Visual acceptance remains pending manual inspection.
This evidence does not establish feature PASS.
EOF

cat >"$HISTORY_DIR/$SESSION.md" <<EOF
# Workspace Fit Viewport — Device Verification

## Scope
- Official Build Orchestrator debug.
- ADB install -r of current APK_PATH only.
- Launch MainActivity.
- Capture process-specific Logcat and startup screenshot.
- No Source mutation, package installation, uninstall, or data clearing.

## Evidence
$EVIDENCE_DIR

## Acceptance
Visual inspection and all five feature criteria remain pending.
EOF

cp -p "$CTRLUI_VERIFY_SCRIPT" "$HISTORY_DIR/$SESSION.sh"
chmod 700 "$HISTORY_DIR/$SESSION.sh"

echo "===== REPORT ====="

for file in \
    "$HISTORY_DIR/$SESSION.sh" \
    "$HISTORY_DIR/$SESSION.md" \
    "$EVIDENCE_DIR/summary.md" \
    "$INSTALL_LOG" \
    "$LAUNCH_LOG" \
    "$PROCESS_LOG" \
    "$LOGCAT_LOG" \
    "$SCREENSHOT"
do
    if [[ -f "$file" ]]; then
        sha256sum "$file"
    fi
done

printf '\nEVIDENCE_FILES:\n'
find "$EVIDENCE_DIR" -maxdepth 1 -type f -print | sort

printf '\nGIT_STATUS:\n'
git -C "$GIT_ROOT" status -s

printf '\nDIFF_STAT:\n'
git -C "$GIT_ROOT" diff HEAD --stat

REPORT_STATUS="COMPLETE"
printf '\nREPORT_STATUS=%s\n' "$REPORT_STATUS"

if [[ "$SETUP_STATUS" != "PASS" || "$MUTATE_STATUS" != "PASS" ]]; then
    exit 1
fi
