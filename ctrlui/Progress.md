# CtrlUi — Progress

## Hiện trạng

- Kiến trúc mục tiêu: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Phạm vi: local-first, offline, Android native.
- Build baseline giữ nguyên: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Gradle module graph đang được tách theo Build Foundation; chưa xem các module chưa tạo là đã triển khai.
- App Shell, Navigation và Build Source hiện hữu vẫn giữ nguyên hành vi.
- Chưa có Feature nào được nghiệm thu đủ năm tiêu chí tại Sổ neo.

## Quy tắc hồ sơ và runtime evidence

- Sổ neo đặc tả trong Project Files là tài liệu bất biến; không sao chép hoặc chỉnh sửa trong Source.
- `Progress.md` là sổ duy nhất lưu quyết định đã duyệt, trạng thái và kế hoạch hiện hành.
- `artifacts/runtime-evidence/` chỉ chứa log đầu ra của các Gradle Build stage.
- `artifacts/test-evidence/` chứa hồ sơ kiểm thử không phải Gradle Build log.
- `ctrlui-build.sh` phải lưu log từng Gradle stage vào `artifacts/runtime-evidence/<session>/build-<stage>.log`, kể cả khi stage thất bại.
- Khi Build thất bại, chẩn đoán dựa trên Source Cloud và Gradle Build logs đã đồng bộ; không sinh lệnh khảo sát Local.

## Quyết định Build Foundation đã duyệt

### Gradle module graph mục tiêu

- `:app`: Composition Root, navigation và lifecycle.
- `:features:*`: giao diện và tương tác; phụ thuộc Application, Model và Design System.
- `:designsystem`: theme, components và icons.
- `:orchestration`: registry, capability resolution, planner và fallback policy.
- `:data:local`: Room3, DAO, Repository, migration và asset storage.
- `:providers:analysis:vision`, `:providers:analysis:dump`, `:providers:analysis:hybrid`: các Provider phân tích.
- `:platform:android`: Android API và media adapters.
- `:core:application`: use cases và application services.
- `:core:contracts`: Repository và Provider contracts.
- `:core:domain`: nghiệp vụ và invariants.
- `:core:model`: canonical models và typed IDs.
- `:core:common`: kiểu dữ liệu, kết quả và lỗi nền tảng.

### Dependency rules

- Core không phụ thuộc Android, Termux, Provider hoặc Data.
- Feature không gọi Provider trực tiếp; Feature không phụ thuộc Platform adapter.
- Provider không quyết định quy tắc nghiệp vụ.
- Data triển khai Repository contract.
- App lắp ráp implementation và điều phối lifecycle.
- Dependency graph không có chu trình.

### Canonical model và dữ liệu

- Canonical entities: Screen, Node, Bounds, Flow, Transition, Action, Template và SimulationResult.
- Typed IDs ổn định; Observation ID riêng cho từng lần quan sát.
- Bounds lưu theo pixel nguồn, gốc trên-trái, kèm kích thước và rotation; UI scale không ghi ngược vào dữ liệu nguồn.
- Provenance giữ nguồn, Provider, Observation và confidence; Hybrid chỉ hợp nhất khi có bằng chứng cùng thành phần.
- Room3 schema có version; migration phải kiểm thử dữ liệu trước/sau.
- Asset nhị phân lưu trong file nội bộ; Database chỉ lưu metadata, relative path và content hash.

### Provider và Orchestration

- Provider khai báo ID/version, capability, input, giới hạn, lifecycle, cancellation và normalized errors.
- Cancellation dùng structured concurrency; kết quả cũ không được ghi đè request mới.
- Capability resolution phân biệt ảnh tĩnh và App đích; ảnh tĩnh không gọi Dump hoặc Hybrid.
- Không fallback ngầm; không ghi kết quả hoàn tất khi tác vụ bị hủy hoặc thiếu kiểm chứng.

### Test và bảo mật

- Test layers: Core Unit, Contract, Orchestration, Data, Integration, Regression và Runtime.
- Bắt buộc kiểm tra stale result, identity merge, Previous không nhân bản dữ liệu, migration/recovery và Simulator không execution.
- Local-first, Offline; không thêm Cloud, Sync, Networking hoặc dynamic Provider code.
- Không mở quyền Android diện rộng; Simulator không thực thi thao tác lên app/thiết bị bên ngoài.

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
  - Continue mở bước chuẩn bị, chưa gọi Provider phân tích.
  - Debug Build, Unit Test, cài APK, mở MainActivity và smoke test chọn ảnh → chuẩn bị → quay lại: PASS theo runtime evidence.
- UI compact + vertical scroll:
  - Build Source, Live Type Selection và Feature Placeholder có verticalScroll.
  - Reducer test xác nhận hủy Photo Picker không làm mất ảnh hợp lệ trước đó.
  - Debug Build, APK signature/structure và Unit Test: PASS.
- Home compact + Build Source thumbnail:
  - Home compact; Build Source có thumbnail, bỏ chọn ảnh và chọn/bỏ chọn Template.
  - Bốn bước kiểm tra UI được người dùng xác nhận PASS.
- Async image validation race:
  - Reducer dùng request ID loại kết quả kiểm tra ảnh cũ đến muộn.
  - Ba tình huống ảnh A → ảnh B; ảnh A → Template; ảnh A → bỏ chọn đều PASS theo xác nhận runtime.
- Build log archive:
  - `ctrlui-build.sh` lưu log từng Gradle stage, kể cả stage thất bại.
  - `20261228T162124Z-9344/build-unit-test.log` đã được đồng bộ Cloud.
  - Unit Test stage gần nhất báo `UP-TO-DATE`; chưa xem đó là lần thực thi test mới.

## Đang làm

- Build Foundation — triển khai đợt 1:
  - Tách `:core:contracts` và `:core:application`.
  - Tách `:features:build`, `:designsystem`, `:platform:android`.
  - Giữ `:app` làm Composition Root.
  - Di chuyển source và Unit Test hiện hữu vào module tương ứng.
  - Đưa Photo Picker qua `ImagePicker` contract để Feature Build không phụ thuộc Platform.
  - Build/Unit Test sau đồng bộ Java/Kotlin JVM target 17: PASS; log: `/data/data/com.termux/files/home/ten-reepo/ctrlui/artifacts/runtime-evidence/20261228T164104Z-20455/build-unit-test.log`.
- Các module Core Model/Domain/Common, Data, Orchestration và Providers chưa triển khai.
- Build Source Preparation vẫn chỉ là UI/điều hướng; chưa gọi Provider phân tích.
- Template Catalog chưa nối Repository local.
- Chưa có pipeline phân tích ảnh, Node Editor hoặc Output.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.

## Tiếp theo

1. Hoàn tất và nghiệm thu module extraction đợt 1 bằng Gradle Build/Unit Test.
2. Tạo `:core:common`, `:core:model`, `:core:domain` và typed canonical IDs/models.
3. Chốt package/API boundaries và Provider/Repository contracts đầy đủ.
4. Triển khai `:data:local`: Room3 schema, Repository, migration và asset storage.
5. Triển khai `:orchestration`: registry, capability resolution, cancellation và fallback policy.
6. Tạo các Provider theo hợp đồng; không để Feature gọi Provider trực tiếp.
7. Tích hợp Build Source vào Application Use Case và Repository.
8. Kiểm thử Regression/Integration; chỉ nghiệm thu khi đủ năm tiêu chí.

## Hồ sơ liên quan

- Progress reconciliation trước: `20261228-174500-PROGRESS-UI-RECON-01`.
- Progress cleanup + UI smoke: `20261228-172455-PROGRESS-CLEAN-UI-SMOKE-01`.
- Build Source implementation: `20261228-025323-BUILD-SOURCE-IMPL-02`.
- Build Source verification: `20261228-142200-BUILD-SOURCE-RECONCILE-01`.
- Device smoke: `20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03`.
- Smoke evidence reconciliation: `20261228-153153-BUILD-SOURCE-SMOKE-RECONCILE-01`.
- Progress restore: `20261228-153612-PROGRESS-RESTORE-01`.
- UI compact + scroll: `20261228-163200-UI-COMPACT-SCROLL-03`.
- Async image race: `20261228-ASYNC-IMAGE-RACE-02`.
- Build log archive verification: `20261228T162124Z-9344`.

## File và backup

- Backup: chưa tạo; các đường dẫn sẽ chuyển đổi đang sạch tại baseline.
- Source và hồ sơ được quản lý bằng Git; không sửa Sổ neo đặc tả hoặc bộ 3 tài liệu Termux.
