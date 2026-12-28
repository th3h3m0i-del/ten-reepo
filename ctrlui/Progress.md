# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Phạm vi: local-first, offline, Android native.
- Gradle hiện chỉ có module `:app`; package boundary không đồng nghĩa Gradle module.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Debug Build, Unit Test, Release APK Release AAB và Fresh R8: pipeline all --fresh đã PASS theo hồ sơ trước.
- Release APK unsigned; Release AAB đã xác minh chữ ký theo hồ sơ trước.
- Build Source: Debug Build, Unit Test, cài đặt Debug APK, mở MainActivity và smoke test chọn ảnh → chuẩn bị → quay lại: PASS theo runtime output session `20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03`.
- Chưa có Feature nào được nghiệm thu đủ năm tiêu chí tại Sổ neo.

## Đã hoàn tất

- Duyệt kiến trúc logic và cây trách nhiệm vật lý.
- Duyệt build baseline qua project thử nghiệm cô lập.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Tạo `.igitignore` và màn hình cập nhật ngôi git chỉ sản.
- Build Debug, Unit Test, Release APK, Release AAB và Fresh R8 đã có kết PASS trong hồ sơ trước.
- Startup smoke và kiểm thử thủ công App Shell / Navigation đã có kết quả PASS trong hồ sơ trước.
- Duyệt Build Source:
  - Build thường tách biệt Build Live.
  - Hai nguồn: ảnh chụp màn hình và Template local.
  - Hủy Photo Picker không tạo nguồn mới.
  - Ảnh lỗi không làm mất nguồn hợp lệ trước đó.
  - Kho mẫu rỗng chỉ được báo rỗng khi Repository thực sự trả danh sách rỗng.
  - Chỉ Continue khi có đầu vào hợp lệ; Continue không tự chạy phân tích.
- Triển khai Source lần đầu cho Build Source:
  - UI State, Event và reducer độc lập để kiểm thử.
  - Android Photo Picker được cô lập trong Platform adapter.
  - Image validator kiểm tra MIME và khả năng mở/đọc nội dung.
  - Template Catalog application contract; mặc định NotConfigured, không giạ l�m kho mẫu rỗng.
  - Build Source session state giữ trong bộ nhớ khi process còn sống; không lưu URI vào database.
  - Continue mở bước chuẩn bị; chưa gọi provider phân tích.
  - Unit Test cho reducer: PASS trong session `20261228-025623-BUILD-SOURCE-VERIFY-01`.
- Device smoke Build Source:
  - Official build orchestrator `ctrlui-build.sh debug`: PASS.
  - `adb install -r`: PASS.
  - Mở `dev.bosz.ctrlui/.app.MainActivity`: PASS.
  - Chọn ảnh, vào màn hình chuẩn bị và quay lại màn hình trước: PASS���o xác nhận của Bosz.
  - Chưa kiểm thử hủy Photo Picker, ảnh không đọc được hoặc luồng Template.

## Đang làm

- Build Source: smoke test chọn ảnh và điều hướng chấp hạn trước; chưa chứa đuđạt thước theo đủ năm tiêu chí trong Sổ neo.
- Template Catalog chưa nhối Repository local; canonical Template model và persistence chưa được tự suy diễn.
- Bước chuẩn bị hiện chỉ là điều hướng/UI; chưa có xử lý phân tích thực tế.

## Tiếp theo

1. Thiết kế hợp đồng chuẩn bị/phân tích và trạng thái đầu vào/đầu ra trước khi tích hợp Dump, Vision hoặc Hybrid.
2. Xác định ranh giới lỗi, loading, hủy và retry cho bước phân tích; chưa tự chọn provider.
3. Thiết kế canonical Template model, Repository và persistence trước khi nối Template Catalog.
4. Bổ sung smoke test Photo Picker: hủy chọn, ảnh không đọc được, chuyển qua lại giữa nguồn ảnh và mẫu.
5. Nghiệm thu Build theo đủ năm tiêu chí trong Sổ neo; chỉ PASS khi cả năm cùng đạt.

## Hồ sơ liên quan

- Command history: `ctrlui/artifacts/command-history/20261228-025323-BUILD-SOURCE-IMPL-02.md` và `.sh`.
- Command history: `ctrlui/artifacts/command-history/20261228-142200-BUILD-SOURCE-RECONCILE-01.md` và `.sh`.
- Command history: `ctrlui/artifacts/command-history/20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03.md` và `.sh` (ba��n ghi cũ bất biến; trạng thải lịch sỡ giử) .
- Command history: `ctrlui/artifacts/command-history/` (tên session cáp nhật).
- Build Source verification: Debug Build=PASS; Unit Test=PASS.
- Device smoke evidence: `20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03`; đới sỡat bằng bản ghi tiếp nối của phien của Bosz.
- Backup Progress trước cập nhật: ghi tại bản ghi command-history của phiên cập nhật.

## File và backup

- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/core/application/build/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/platform/android/media/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/features/build/`.
- Source cập nhật: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/AppGraph.kt`.
- Source cập nhật: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/CtrlUiApp.kt`.
- Source cập nhật: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationHost.kt`.
- Test: `ctrlui/app/src/test/java/dev/bosz/ctrlui/features/build/`.
- Hồ sơ: `ctrlui/Progress.md`.
- Command history: `ctrlui/artifacts/command-history/`.
