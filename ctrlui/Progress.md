# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Phạm vi: Android native, local-first, offline.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37.
- Module graph đang được triển khai theo Build Foundation; module chưa tạo không được xem là đã có.
- App Shell, Navigation và Build Source giữ nguyên hành vi hiện hữu.
- Chưa có Feature nào được nghiệm thu đủ năm tiêu chí tại Sổ neo.

## Quy tắc hồ sơ và runtime evidence

- Sổ neo đặc tả trong Project Files là tài liệu bất biến.
- `Progress.md` là sổ duy nhất lưu quyết định đã duyệt, trạng thái và kế hoạch hiện hành.
- `artifacts/runtime-evidence/` chỉ chứa log Gradle Build stage.
- `artifacts/test-evidence/` chứa hồ sơ kiểm thử không phải Gradle Build log.
- `ctrlui-build.sh` lưu log từng Gradle stage, kể cả khi stage thất bại.
- Khi Build thất bại, chẩn đoán dựa trên Source Cloud và Gradle Build logs đã đồng bộ.

## Kiến trúc đã duyệt

### Module graph mục tiêu

- `:app`: Composition Root, navigation và lifecycle.
- `:features:*`: giao diện và tương tác.
- `:designsystem`: theme, components và icons.
- `:orchestration`: registry, capability resolution, planner và fallback policy.
- `:data:local`: Room3, DAO, Repository, migration và asset storage.
- `:providers:analysis:*`: các Provider phân tích.
- `:platform:android`: Android API và media adapters.
- `:core:application`: use cases và application services.
- `:core:contracts`: Repository và Provider contracts.
- `:core:domain`: nghiệp vụ và invariants.
- `:core:model`: canonical models và typed IDs.
- `:core:common`: kiểu dữ liệu, kết quả và lỗi nền tảng.

### Dependency rules

- Core không phụ thuộc Android, Termux, Provider hoặc Data.
- Dependency graph không có chu trình.
- Feature không gọi Provider trực tiếp và không phụ thuộc Platform adapter.
- Provider không quyết định quy tắc nghiệp vụ.
- Data triển khai Repository contract.
- App lắp ráp implementation và điều phối lifecycle.

### Canonical data rules

- Entities: Screen, Node, Bounds, Flow, Transition, Action, Template và SimulationResult.
- Typed IDs phân biệt theo loại; Observation ID riêng cho từng lần quan sát.
- Bounds dùng pixel nguồn, gốc trên-trái, kích thước và rotation.
- Provenance giữ nguồn, Provider, Observation và confidence.
- Hybrid chỉ hợp nhất khi có bằng chứng cùng thành phần; không nhân bản Node.
- Room3 schema có version; migration phải kiểm thử dữ liệu trước/sau.
- Asset nhị phân lưu trong file nội bộ; Database giữ metadata, relative path và content hash.

### Provider, Orchestration và bảo mật

- Provider khai báo ID/version, capability, input, giới hạn, lifecycle, cancellation và normalized errors.
- Cancellation dùng structured concurrency; kết quả cũ không ghi đè request mới.
- Không fallback ngầm; không ghi hoàn tất khi tác vụ bị hủy hoặc thiếu kiểm chứng.
- Local-first, Offline; không thêm Cloud, Sync, Networking hoặc dynamic Provider code.
- Simulator không thực thi thao tác lên app/thiết bị bên ngoài.

## Đã hoàn tất

- Duyệt kiến trúc logic, cây trách nhiệm vật lý và build baseline.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Build baseline Debug, Unit Test, Release APK, Release AAB và Fresh R8 đã PASS theo hồ sơ trước.
- Build Source:
  - UI State, Event và reducer độc lập để kiểm thử.
  - Photo Picker cô lập trong Platform adapter qua `ImagePicker`.
  - Image validator kiểm tra MIME và khả năng mở/đọc nội dung.
  - Template Catalog contract mặc định NotConfigured.
  - Session state chỉ giữ trong bộ nhớ process.
  - Continue mở bước chuẩn bị, chưa gọi Provider phân tích.
  - Debug Build, Unit Test, cài APK, mở MainActivity và smoke test: PASS theo runtime evidence.
- UI compact, vertical scroll, thumbnail và thao tác chọn/bỏ chọn nguồn đã được kiểm tra.
- Async image validation race: reducer dùng request ID loại kết quả cũ; các tình huống race đã PASS theo xác nhận runtime.
- Build log archive: `ctrlui-build.sh` lưu log từng Gradle stage.
- Build Foundation tranche 1:
  - Tách `:core:contracts`, `:core:application`, `:features:build`, `:designsystem`, `:platform:android`.
  - Giữ `:app` làm Composition Root.
  - Đồng bộ Java/Kotlin JVM target 17.
  - Build/Unit Test PASS theo log `20261228T164104Z-20455/build-unit-test.log`.
- Sửa `.gitignore`: mở lại `features/build/`, tiếp tục ignore `features/build/build/`.
- Module `:features:build` và source/test đã được push lên `origin/main`; commit đồng bộ gần nhất đã được xác nhận.

- Build Foundation tranche 2 — Core Foundation:
  - Tạo `:core:common`, `:core:model`, `:core:domain`.
  - Tạo `AppResult`/`AppError`, typed canonical IDs và các model nền.
  - Tạo `FlowValidator` cùng Unit Test cho Common, Model và Domain.
  - Build/Unit Test: PASS; `BUILD SUCCESSFUL`, 86 tác vụ Gradle được thực thi.
  - Runtime evidence: `ctrlui/artifacts/runtime-evidence/20261228T174811Z-24700/build-unit-test.log`.
  - Command history: `20261228-CORE-FOUNDATION-02`.

## Đang làm

- Core Boundary Refactor:
  - Chuẩn hóa dependency direction giữa Model, Contracts và Application.
  - Chuyển Template Repository contract về Contracts; Application điều phối qua Use Case.
  - Feature giữ UI projection và reducer; không gọi Repository/validator trực tiếp.
  - Android image preview thuộc Platform adapter; App là Composition Root.
  - Regression Build/Unit Test: PASS; Core, Application, Features Build, Platform Android và App đã chạy qua.
  - Chưa triển khai `:data:local`.

## Tiếp theo

1. Rà soát kết quả regression và chốt Core Boundary Refactor; chưa triển khai data:local.
2. Sửa lỗi compile/test phát sinh theo runtime evidence.
3. Thiết kế `:data:local`: Room3 schema, Repository implementation, migration và asset storage.
4. Thiết kế `:orchestration`: registry, capability resolution, cancellation và fallback policy.
5. Tạo Provider theo hợp đồng; không để Feature gọi Provider trực tiếp.
6. Tích hợp Build Source với Repository local.
7. Chỉ nghiệm thu Feature khi đủ năm tiêu chí tại Sổ neo.

## Hồ sơ liên quan

- Core Boundary Refactor repair: 20261229-020000-CORE-BOUNDARY-REPAIR-01.

- Core Foundation tranche 2 và boundary review: 20261229-005000-CORE-BOUNDARY-01.

- Build Source implementation: `20261228-025323-BUILD-SOURCE-IMPL-02`.
- Build Source verification: `20261228-142200-BUILD-SOURCE-RECONCILE-01`.
- Device smoke: `20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03`.
- UI compact + scroll: `20261228-163200-UI-COMPACT-SCROLL-03`.
- Async image race: `20261228-ASYNC-IMAGE-RACE-02`.
- Build log archive: `20261228T162124Z-9344`.
- Features Build ignore correction and Cloud sync: `20261229-FEATURES-BUILD-GITIGNORE-FIX-01`.

## File và backup

- Backup: không tạo; các file mới được Git quản lý, file hồ sơ có baseline trong Git history.
- Không sửa Sổ neo đặc tả hoặc bộ 3 tài liệu Termux.
