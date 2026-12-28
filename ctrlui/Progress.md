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

## Quy tắc hồ sơ và runtime evidence

- Sổ neo đặc tả trong Project Files là tài liệu bất biến; không sao chép hoặc chỉnh sửa trong Source.
- `Progress.md` là sổ duy nhất lưu quyết định đã duyệt, trạng thái và kế hoạch hiện hành.
- `artifacts/runtime-evidence/` chỉ chứa log đầu ra của các Gradle Build stage.
- `artifacts/test-evidence/` chứa hồ sơ kiểm thử không phải Gradle Build log, gồm Unit Test log và manifest.
- `ctrlui-build.sh` phải lưu log từng Gradle stage vào `artifacts/runtime-evidence/<session>/build-<stage>.log`, kể cả khi stage thất bại.
- Khi Build thất bại, chẩn đoán dựa trên Source Cloud và Gradle Build logs đã đồng bộ; không sinh lệnh khảo sát Local.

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
- Async image validation race:
  - Reducer dùng request ID để loại kết quả kiểm tra ảnh cũ đến muộn.
  - Ba tình huống runtime: ảnh A → ảnh B; ảnh A → Template; ảnh A → bỏ chọn.
  - Người dùng xác nhận cả ba tình huống runtime đều PASS.
  - Debug Build và Unit Test: PASS.

## Đang làm

- Build Foundation — khảo sát và thiết kế trước triển khai:
  - Chốt Gradle module graph và dependency edges.
  - Chốt package/API boundaries giữa Core, Data, Providers, Platform, Features và App.
  - Thiết kế canonical Screen, Node, Bounds, Flow, Transition, Action và Template.
  - Chốt stable IDs, provenance, confidence, hệ tọa độ và schema versioning.
  - Thiết kế provider contracts, lifecycle, cancellation và normalized errors.
  - Thiết kế orchestration, Room3 schema, Repository và migration strategy.
  - Chốt test layers và provider contract/regression tests.
- Build Source đã có UI chọn nguồn và kiểm tra ảnh; Preparation vẫn chỉ là UI/điều hướng.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa triển khai.
- Chưa có pipeline phân tích ảnh, Node Editor hoặc Output.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.

## Tiếp theo

1. Hoàn tất khảo sát source Cloud và đối chiếu quyết định đã duyệt với Sổ neo đặc tả.
2. Đề xuất chính xác module graph, dependency edges và package/API boundaries.
3. Thiết kế canonical models, IDs, bounds, coordinate system và provenance.
4. Thiết kế provider contracts, cancellation, error taxonomy và orchestration.
5. Thiết kế Room3 schema, Repository, persistence và migration.
6. Chốt test strategy trước khi tạo source scaffold.
7. Triển khai Build theo từng lớp; chỉ nghiệm thu khi đủ năm tiêu chí.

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
