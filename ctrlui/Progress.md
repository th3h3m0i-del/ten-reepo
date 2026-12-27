# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Source hiện triển khai trong Gradle module :app; package giữ ranh giới theo kiến trúc.
- App Shell / Navigation đã có Source; Debug build đã PASS.
- Unit test :app:testDebugUnitTest: EXIT=1.
- Chưa xác nhận smoke test trên thiết bị. Chưa nghiệm thu Feature theo đủ năm tiêu chí tại Sổ neo.
- .gitignore đã tạo và đồng bộ; cache/build output được bỏ qua, không xóa dữ liệu.

## Đã hoàn tất

- Duyệt kiến trúc logic và cây trách nhiệm vật lý.
- Duyệt build baseline qua project thử nghiệm cô lập.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Tạo .gitignore.

## Đang làm

- Kiểm chứng lát cắt App Shell / Navigation.
- Unit test: EXIT=1.

## Tiếp theo

1. Phân tích unit-test.log để xác định lỗi build, compile hay assertion.
2. Sửa đúng nguyên nhân và chạy lại unit test.
3. Sau khi unit test đạt, kiểm tra App Shell trên thiết bị.

## File và backup

- Source: ctrlui/app/, các Gradle config tại ctrlui/, ctrlui/.gitignore.
- Hồ sơ: ctrlui/Progress.md, ctrlui/Sổ neo đặc tả.md.
- Backup Progress trước lần cập nhật này: ~/None/backup/ctrlui/20261227-PROGRESS-HISTORY-REPAIR-01/Progress.md.before.
- Log unit test: ~/None/tmp/ctrlui/20261227-PROGRESS-HISTORY-REPAIR-01/unit-test.log.
