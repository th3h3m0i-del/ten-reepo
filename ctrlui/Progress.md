# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Source hiện triển khai trong Gradle module :app; package giữ ranh giới theo kiến trúc.
- App Shell / Navigation đã có Source.
- Debug, Unit Test, Release APK, Release AAB và Fresh R8: pipeline `all --fresh` đã PASS.
- Release APK hiện là unsigned; Release AAB đã xác minh chữ ký.
- Cài Debug APK và smoke test khởi động trên thiết bị: PASS.
- Chưa kiểm thử thao tác App Shell / Navigation.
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
- Cài Debug APK qua ADB: PASS.
- MainActivity cold start: PASS, 550 ms.
- Tiến trình ứng dụng còn sống sau 12 giây; Activity đúng foreground.
- Logcat không phát hiện crash marker trong cửa sổ kiểm tra.
- Startup smoke session: 20261227-CTRLUI-DEVICE-SMOKE-01.

## Đang làm

- Kiểm thử tương tác App Shell / Navigation trên thiết bị.
- Kiểm tra các tuyến điều hướng, Back Stack và trạng thái khi quay lại.

## Tiếp theo

1. Đọc UI hierarchy thực tế để xác định nội dung và vùng thao tác App Shell.
2. Kiểm thử các lối vào Xây dựng, Luồng, Mẫu, Mô phỏng, Cài đặt và Mở Live.
3. Kiểm thử chọn loại Live, Back và mở lại Feature; ghi nhận crash/runtime nếu có.
4. Đối chiếu kết quả với Source và tiêu chí chất lượng tại Sổ neo.
5. Chỉ nghiệm thu Feature khi đủ cả năm tiêu chí.

## File và backup

- Source: ctrlui/app/, các Gradle config tại ctrlui/, ctrlui/.gitignore.
- Hồ sơ: ctrlui/Progress.md, ctrlui/Sổ neo đặc tả.md.
- Build script: ctrlui/ctrlui-build.sh.
- History: ctrlui/artifacts/command-history/.
- Backup Progress trước cập nhật: ~/None/backup/ctrlui/20261227-CTRLUI-POSTBUILD-02/Progress.md.before.
- Build log: ~/None/tmp/ctrlui/20261227T125550Z-30361/logs/.
- History smoke test: ctrlui/artifacts/command-history/20261227-CTRLUI-DEVICE-SMOKE-01.md.
