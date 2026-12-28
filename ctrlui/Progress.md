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

- UI compact + vertical scroll:
  - Build Source, Live Type Selection và Feature Placeholder hỗ trợ cuộn dọc.
  - Thu gọn khoảng cách hiển thị tại ba màn hình.
  - Reducer test: hủy Photo Picker khi đã có ảnh hợp lệ vẫn giữ nguyên lựa chọn trước đó.
  - Debug Build: PASS; APK signature và structure: VERIFIED.
  - Unit Test: PASS.
  - Runtime evidence: `ctrlui/artifacts/runtime-evidence/20261228-163200-UI-COMPACT-SCROLL-03/`.
  - Command history: `20261228-163200-UI-COMPACT-SCROLL-03`, `20261228-LOG-EVIDENCE-01`.


- Duyệt kiến trúc logic và cây trách nhiệm vật lý.
- Duyệt build baseline qua project thử nghiệm cô lập.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Tạo `.gitignore`.
- Build Debug, Unit Test, Release APK, Release AAB và Fresh R8 đã có kết quả PASS trong hồ sơ trước.
- Startup smoke và kiểm thử thủ công App Shell / Navigation đã có kết quả PASS trong hồ sơ trước.
- Duyệt Build Source:
  - Build thường tách biệt Build Live.
  - Hai nguồn: ảnh chụp màn hình và Template local.
  - Hủy Photo Picker không tạo nguồn mới.
  - Ảnh lỗi không làm mất nguồn hợp lệ trước đó.
  - Kho mẫu rỗng chỉ được báo rỗng khi Repository thực sự trả danh sách rỗng.
  - Chỉ Continue khi có đầu vào hợp lệ; Continue không tự chạy phân tích.
- Triển khai Build Source:
  - UI State, Event và reducer độc lập để kiểm thử.
  - Android Photo Picker được cô lập trong Platform adapter.
  - Image validator kiểm tra MIME và khả năng mở/đọc nội dung.
  - Template Catalog application contract; mặc định `NotConfigured`.
  - Build Source session state giữ trong bộ nhớ khi process còn sống; không lưu URI vào database.
  - Continue mở bước chuẩn bị; chưa gọi provider phân tích.
  - Unit Test cho reducer: PASS trong session `20261228-025623-BUILD-SOURCE-VERIFY-01`.
- Build Source verification:
  - Debug Build: PASS.
  - Unit Test: PASS.
  - Cài Debug APK: PASS.
  - Mở MainActivity: PASS.
  - Smoke test thủ công: chọn ảnh, vào màn hình chuẩn bị và quay lại: PASS theo xác nhận của Bosz.

## Đang làm

- UI compact + vertical scroll: source và Debug Build/Unit Test đã PASS; chưa có runtime smoke test trực tiếp xác nhận thao tác cuộn trên thiết bị.
- Build Source: smoke test cơ bản đã PASS.
- Chưa kiểm thử đầy đủ hủy Photo Picker, ảnh không đọc được và chuyển qua lại giữa nguồn ảnh và Template.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa được tự suy diễn.
- Bước chuẩn bị hiện chỉ là UI/điều hướng; chưa có xử lý phân tích thực tế.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.


- Build Source: smoke test cơ bản đã PASS.
- Chưa kiểm thử đầy đủ hủy Photo Picker, ảnh không đọc được và chuyển qua lại giữa nguồn ảnh và Template.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa được tự suy diễn.
- Bước chuẩn bị hiện chỉ là UI/điều hướng; chưa có xử lý phân tích thực tế.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.

## Tiếp theo

1. Smoke test thiết bị cho cuộn dọc tại Build Source, Live Type Selection và Feature Placeholder.
2. Kiểm thử Photo Picker: hủy chọn khi đã có ảnh hợp lệ và khi chưa có nguồn.
3. Kiểm thử ảnh không đọc được; xác nhận nguồn hợp lệ trước đó không bị mất.
4. Kiểm thử chuyển qua lại giữa nguồn ảnh và Template; xác nhận trạng thái lựa chọn.
5. Thiết kế canonical Template model, Repository và persistence trước khi nối Template Catalog.
6. Thiết kế hợp đồng chuẩn bị/phân tích, trạng thái đầu vào/đầu ra và ranh giới lỗi, loading, hủy, retry trước khi tích hợp Dump, Vision hoặc Hybrid.
7. Nghiệm thu Build theo đủ năm tiêu chí trong Sổ neo; chỉ PASS khi cả năm cùng đạt.

## Hồ sơ liên quan

- Build Source implementation: `20261228-025323-BUILD-SOURCE-IMPL-02`.
- Build Source verification: `20261228-142200-BUILD-SOURCE-RECONCILE-01`.
- Device smoke: `20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03`.
- Smoke evidence reconciliation: `20261228-153153-BUILD-SOURCE-SMOKE-RECONCILE-01`.
- Progress restore: `20261228-153612-PROGRESS-RESTORE-01`.
- UI compact + scroll reconciliation: 20261228-174500-PROGRESS-UI-RECON-01.
- Phiên cập nhật hiện trạng và đối chiếu runtime: ghi trong command history tương ứng của session hiện tại.

## File và backup

- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/core/application/build/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/platform/android/media/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/features/build/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/`.
- Test: `ctrlui/app/src/test/java/dev/bosz/ctrlui/features/build/`.
- Hồ sơ: `ctrlui/Progress.md`.
- Command history: `ctrlui/artifacts/command-history/`.
- Backup Progress trước cập nhật: ghi trong history của session hiện tại.
