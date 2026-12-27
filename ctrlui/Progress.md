# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration; đã được duyệt. Quyết định chi tiết nằm trong `Sổ neo đặc tả.md`.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0 built-in, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Source hiện triển khai trong Gradle module `:app`; ranh giới package được giữ để có thể tách module khi cần.
- App Shell / Navigation đã có Source. Debug build PASS; unit test chưa chạy đúng do lần gọi trước thực hiện Gradle từ sai thư mục.
- `.gitignore` đã tạo và đồng bộ; bỏ qua cache, build output và file máy cục bộ. Không xóa dữ liệu build/cache.
- Compatibility build PASS chỉ áp dụng cho project thử nghiệm tách biệt, không đại diện cho runtime của CtrlUi.
- Chưa xác nhận smoke test App Shell trên thiết bị. Chưa nghiệm thu Feature theo năm tiêu chí tại Sổ neo.

## Đã hoàn tất

- Duyệt kiến trúc logic và cây trách nhiệm vật lý.
- Duyệt cấu hình build baseline qua project thử nghiệm cô lập.
- Duyệt App Shell / Navigation, các nguyên tắc Back Stack và phục hồi Live.
- Tạo Source lát cắt đầu: App Shell, Navigation, Design System và màn hình chọn loại Live.
- Tạo `ctrlui/.gitignore`.

## Đang làm

- Hoàn tất kiểm chứng lát cắt App Shell / Navigation:
  - Chạy lại unit test từ đúng Gradle project root.
  - Kiểm tra APK và hành vi điều hướng thực tế trên thiết bị.

## Tiếp theo

1. Sửa cách gọi unit test và lấy kết quả thực thi thật.
2. Kiểm tra App Shell trên thiết bị; xử lý lỗi nếu có.
3. Sau khi hoàn tất lát cắt này, thiết kế screen contract cho Build rồi triển khai theo phạm vi được duyệt.

## File và backup

- Source đã chạm: `ctrlui/app/`, các Gradle config tại `ctrlui/`, `ctrlui/.gitignore`.
- Hồ sơ: `ctrlui/Progress.md`, `ctrlui/Sổ neo đặc tả.md`.
- Backup gần nhất của App Shell: `~/None/backup/ctrlui/20261227-CTRLUI-SHELL-NAV-01/`.
- Backup `.gitignore`: không có file cũ; không phát sinh backup.
- Phiên viết lại sổ tiến độ: xem `ctrlui/artifacts/command-history/`.
