# CtrlUi Command History

- Session: 20261227-CTRLUI-POSTBUILD-02
- Scope: Cập nhật trạng thái build/test và khảo sát khả năng cài/chạy Debug APK.
- Cloud baseline: th3h3m0i-del/ten-reepo — main — aa9edaf7ca7a2f0c978dc6462b1f73b5c2fe9c01
- Status: GENERATED
- Supersedes: 20261227-CTRLUI-POSTBUILD-01
- Backup: ~/None/backup/ctrlui/20261227-CTRLUI-POSTBUILD-02/Progress.md.before
- Temp/log: ~/None/tmp/ctrlui/20261227-CTRLUI-POSTBUILD-02/
- Source mutation: ctrlui/Progress.md
- Runtime result: Chưa có; chờ output của Bosz.

## Nguyên văn script thực thi

#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION="20261227-CTRLUI-POSTBUILD-02"
GIT_ROOT="$(git -C "$HOME/ten-reepo" rev-parse --show-toplevel)"
GIT_ROOT="$(realpath -e "$GIT_ROOT")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
PROGRESS="$SOURCE_ROOT/Progress.md"
PROGRESS_NEW="$SOURCE_ROOT/Progress.md.new"
APP_ID="dev.bosz.ctrlui"
SDK_ROOT="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/android-sdk}}"
AAPT2_BIN="$SDK_ROOT/build-tools/37.0.0/aapt2"

mkdir -p "$RUN_DIR" "$BACKUP_DIR" "$HISTORY_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | CLOUD_BASELINE=aa9edaf7ca7a2f0c978dc6462b1f73b5c2fe9c01\n'

# ==================== MUTATE ====================
if [[ -e "$HISTORY_MD" || -e "$HISTORY_SH" ]]; then
  printf 'MUTATE | STOP_HISTORY_COLLISION\n'
  exit 3
fi

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"
cp -p "$0" "$HISTORY_SH"
chmod 600 "$HISTORY_SH"

cat > "$HISTORY_MD" <<'HISTORY_META'
# CtrlUi Command History

- Session: 20261227-CTRLUI-POSTBUILD-02
- Scope: Cập nhật trạng thái build/test và khảo sát khả năng cài/chạy Debug APK.
- Cloud baseline: th3h3m0i-del/ten-reepo — main — aa9edaf7ca7a2f0c978dc6462b1f73b5c2fe9c01
- Status: GENERATED
- Supersedes: 20261227-CTRLUI-POSTBUILD-01
- Backup: ~/None/backup/ctrlui/20261227-CTRLUI-POSTBUILD-02/Progress.md.before
- Temp/log: ~/None/tmp/ctrlui/20261227-CTRLUI-POSTBUILD-02/
- Source mutation: ctrlui/Progress.md
- Runtime result: Chưa có; chờ output của Bosz.

## Nguyên văn script thực thi

HISTORY_META
cat "$HISTORY_SH" >> "$HISTORY_MD"

cat > "$PROGRESS_NEW" <<'PROGRESS_CONTENT'
# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Source hiện triển khai trong Gradle module :app; package giữ ranh giới theo kiến trúc.
- App Shell / Navigation đã có Source.
- Debug, Unit Test, Release APK, Release AAB và Fresh R8: pipeline `all --fresh` đã PASS.
- Release APK hiện là unsigned; Release AAB đã xác minh chữ ký.
- Chưa xác nhận cài đặt và smoke test App Shell / Navigation trên thiết bị.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí tại Sổ neo.

## Đã hoàn tất

- Duyệt kiến trúc logic và cây trách nhiệm vật lý.
- Duyệt build baseline qua project thử nghiệm cô lập.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Tạo .gitignore.
- Build Debug: PASS.
- Unit Test :app:testDebugUnitTest: PASS.
- Release APK: build và kiểm tra cấu trúc PASS; chưa ký.
- Release AAB: build, cấu trúc và chữ ký PASS.
- Fresh R8: PASS.

## Đang làm

- Khảo sát khả năng cài và chạy Debug APK trên thiết bị.
- Smoke test App Shell / Navigation chưa thực hiện.

## Tiếp theo

1. Dựa trên kết quả khảo sát runtime để chọn phương thức cài APK phù hợp, không tự cài khi chưa có bước xác nhận.
2. Cài Debug APK và mở `dev.bosz.ctrlui.app.MainActivity`.
3. Smoke test App Shell, điều hướng, Back Stack và ghi nhận lỗi runtime nếu có.
4. Chỉ nghiệm thu sau khi đối chiếu đủ năm tiêu chí tại Sổ neo.

## File và backup

- Source: ctrlui/app/, các Gradle config tại ctrlui/, ctrlui/.gitignore.
- Hồ sơ: ctrlui/Progress.md, ctrlui/Sổ neo đặc tả.md.
- Build script: ctrlui/ctrlui-build.sh.
- History: ctrlui/artifacts/command-history/.
- Backup Progress trước cập nhật: ~/None/backup/ctrlui/20261227-CTRLUI-POSTBUILD-02/Progress.md.before.
- Build log gần nhất: ~/None/tmp/ctrlui/20261227T125550Z-30361/logs/.
PROGRESS_CONTENT

mv -f "$PROGRESS_NEW" "$PROGRESS"
printf 'MUTATE | PROGRESS_UPDATED\n'
printf 'MUTATE | HISTORY_CREATED=%s\n' "$HISTORY_MD"
printf 'MUTATE | HISTORY_SCRIPT=%s\n' "$HISTORY_SH"

# ==================== REPORT ====================
printf '\nREPORT | DEVICE_RUNTIME\n'
for key in \
  ro.product.manufacturer \
  ro.product.model \
  ro.build.version.release \
  ro.build.version.sdk \
  ro.build.version.security_patch; do
  value="$(getprop "$key" 2>/dev/null || true)"
  printf '%s=%s\n' "$key" "$value"
done

printf '\nREPORT | USER_CONTEXT\n'
id
if command -v am >/dev/null 2>&1; then
  am get-current-user 2>&1 || true
fi

printf '\nREPORT | AVAILABLE_COMMANDS\n'
for tool in adb pm am cmd getprop termux-open termux-open-url termux-share aapt2 sha256sum; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '%s=%s\n' "$tool" "$(command -v "$tool")"
  else
    printf '%s=NOT_FOUND\n' "$tool"
  fi
done

printf '\nREPORT | PACKAGE_STATE\n'
if command -v pm >/dev/null 2>&1; then
  if pm path "$APP_ID" > "$RUN_DIR/package-state.txt" 2>&1; then
    printf 'PACKAGE_INSTALLED=YES\n'
    cat "$RUN_DIR/package-state.txt"
  else
    printf 'PACKAGE_INSTALLED=NO_OR_PM_RESTRICTED\n'
    cat "$RUN_DIR/package-state.txt"
  fi
else
  printf 'PACKAGE_STATE=PM_NOT_AVAILABLE\n'
fi

printf '\nREPORT | ADB_DEVICES\n'
if command -v adb >/dev/null 2>&1; then
  adb devices -l 2>&1 || true
else
  printf 'ADB=NOT_FOUND\n'
fi

printf '\nREPORT | DEBUG_APK\n'
DEBUG_APK="$SOURCE_ROOT/app/build/outputs/apk/debug/app-debug.apk"
if [[ -s "$DEBUG_APK" ]]; then
  printf 'APK_PATH=%s\n' "$DEBUG_APK"
  printf 'APK_SIZE=%s\n' "$(stat -c '%s' "$DEBUG_APK")"
  sha256sum "$DEBUG_APK"
  if [[ -x "$AAPT2_BIN" ]]; then
    if env -u LD_PRELOAD -u LD_AUDIT "$AAPT2_BIN" dump badging "$DEBUG_APK" > "$RUN_DIR/debug-badging.txt" 2>&1; then
      grep -E "^(package:|launchable-activity:|sdkVersion:|targetSdkVersion:)" "$RUN_DIR/debug-badging.txt" || true
    else
      printf 'AAPT2_BADGING=FAIL\n'
      cat "$RUN_DIR/debug-badging.txt"
    fi
  else
    printf 'AAPT2=NOT_FOUND_AT=%s\n' "$AAPT2_BIN"
  fi
else
  printf 'DEBUG_APK=NOT_FOUND\n'
fi

printf '\nREPORT | FILES_AND_BACKUP\n'
printf 'BACKUP=%s\n' "$BACKUP_DIR/Progress.md.before"
printf 'TOUCHED=%s\n' "$PROGRESS"
printf 'TOUCHED=%s\n' "$HISTORY_MD"
printf 'TOUCHED=%s\n' "$HISTORY_SH"
sha256sum "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s
printf '\nREPORT | GIT_DIFF_HEAD_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
