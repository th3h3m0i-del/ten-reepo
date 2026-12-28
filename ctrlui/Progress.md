# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Phạm vi: local-first, offline, Android native.
- Gradle hiện chỉ có module `:app`; package boundary không đồng nghĩa Gradle module.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Debug Build, Unit Test, Release APK, Release AAB và Fresh R8: pipeline `all --fresh` đã PASS theo hồ sơ trước.
- Release APK unsigned; Release AAB đã xác minh chữ ký theo hồ sơ trước.
- App Shell, Navigation và Build Source đã có source triển khai.
- Build Source: Debug Build, Unit Test, cài Debug APK, mở MainActivity và smoke test chọn ảnh → màn hình chuẩn bị → quay lại: PASS theo runtime evidence.
- Chưa có Feature nào được nghiệm thu đủ năm tiêu chí tại Sổ neo.

## Đã hoàn tất

- Duyệt kiến trúc logic, cây trách nhiệm vật lý và build baseline.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Build baseline: Debug, Unit Test, Release APK, Release AAB và Fresh R8 đã PASS theo hồ sơ trước.
- Build Source:
  - UI State, Event và reducer độc lập để kiểm thử.
  - Android Photo Picker được cô lập trong Platform adapter.
  - Image validator kiểm tra MIME và khả năng mở/đọc nội dung.
  - Template Catalog contract; mặc định NotConfigured.
  - Session state chỉ giữ trong bộ nhớ process.
  - Continue mở bước chuẩn bị, chưa gọi provider phân tích.
  - Debug Build, Unit Test, cài APK, mở MainActivity và smoke test chọn ảnh → chuẩn bị → quay lại: PASS theo runtime evidence.
- UI compact + vertical scroll:
  - Build Source, Live Type Selection và Feature Placeholder có verticalScroll.
  - Thu gọn khoảng cách hiển thị tại ba màn hình.
  - Reducer test xác nhận hủy Photo Picker không làm mất ảnh hợp lệ trước đó.
  - Debug Build, APK signature/structure và Unit Test: PASS.
  - Runtime evidence: `ctrlui/artifacts/runtime-evidence/20261228-163200-UI-COMPACT-SCROLL-03/`.
  - History: `20261228-163200-UI-COMPACT-SCROLL-03`, `20261228-LOG-EVIDENCE-01`.
- Home compact + Build Source thumbnail:
  - Home compact: giảm cuộn không cần thiết.
  - Build Source: thumbnail ảnh, bỏ chọn ảnh, giữ ảnh hợp lệ khi hủy Photo Picker và chọn/bỏ chọn Template.
  - Cả bốn bước kiểm tra UI được người dùng xác nhận đạt; UI smoke: PASS.

## Đang làm

- Async image validation race:
  - Reducer dùng request ID để chỉ nhận kết quả của lượt kiểm tra hiện hành.
  - Chọn Template, bỏ chọn nguồn hoặc chọn ảnh mới sẽ vô hiệu hóa request cũ.
  - Regression tests bao phủ kết quả cũ đến muộn, request mới và thao tác hủy.
  - Debug Build và Unit Test: PASS; chờ runtime regression test.
- Runtime test Build Source:
  - Hủy Photo Picker khi chưa có nguồn và khi đã có ảnh hợp lệ.
  - Kiểm thử ảnh không đọc được; xác nhận nguồn hợp lệ trước đó không bị mất.
  - Kiểm thử chuyển đổi giữa nguồn ảnh và Template, xác nhận trạng thái lựa chọn.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa được duyệt/triển khai.
- Bước chuẩn bị hiện chỉ là UI/điều hướng; chưa có xử lý phân tích thực tế.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.

## Tiếp theo

1. Kiểm thử runtime Photo Picker: hủy chọn khi đã có ảnh hợp lệ và khi chưa có nguồn.
2. Kiểm thử ảnh không đọc được; xác nhận nguồn hợp lệ trước đó không bị mất.
3. Kiểm thử chuyển qua lại giữa nguồn ảnh và Template; xác nhận trạng thái lựa chọn.
4. Thiết kế canonical Template model, Repository và persistence trước khi nối Template Catalog.
5. Thiết kế hợp đồng chuẩn bị/phân tích, trạng thái đầu vào/đầu ra và ranh giới lỗi, loading, hủy, retry trước khi tích hợp Dump, Vision hoặc Hybrid.
6. Nghiệm thu Build theo đủ năm tiêu chí trong Sổ neo; chỉ PASS khi cả năm cùng đạt.

## Hồ sơ liên quan

- Progress reconciliation trước: `20261228-174500-PROGRESS-UI-RECON-01`.
- Progress cleanup + UI smoke: `20261228-172455-PROGRESS-CLEAN-UI-SMOKE-01`.

- Build Source implementation: `20261228-025323-BUILD-SOURCE-IMPL-02`.
- Build Source verification: `20261228-142200-BUILD-SOURCE-RECONCILE-01`.
- Device smoke: `20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03`.
- Smoke evidence reconciliation: `20261228-153153-BUILD-SOURCE-SMOKE-RECONCILE-01`.
- Progress restore: `20261228-153612-PROGRESS-RESTORE-01`.

## File và backup

- Backup: không tạo; Progress được Git bảo toàn tại baseline `d52f29e` trước cập nhật.

- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/core/application/build/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/platform/android/media/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/features/build/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/`.
- Test: `ctrlui/app/src/test/java/dev/bosz/ctrlui/features/build/`.
- Hồ sơ: `ctrlui/Progress.md`.
- Command history: `ctrlui/artifacts/command-history/`.
