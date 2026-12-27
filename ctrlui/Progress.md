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
