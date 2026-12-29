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

## Quy tắc Build và cài APK — bắt buộc

### Build qua Build Orchestrator

- `ctrlui/ctrlui-build.sh` là cổng Build chính thức và duy nhất của CtrlUi.
- Trước khi Build, xác định Source root và gọi script tại Source root; không nhầm Git root với Source root.
- Dùng `bash "$SOURCE_ROOT/ctrlui-build.sh" debug` để tạo Debug APK; dùng các mode `test`, `release`, `bundle`, `r8`, `all` hoặc `--check` đúng mục đích.
- Không gọi Gradle/Gradle Wrapper trực tiếp, không tự viết lại chuỗi Gradle task và không tự tạo cơ chế Build thay thế khi Orchestrator đã hỗ trợ.
- Orchestrator chịu trách nhiệm kiểm tra toolchain, chạy Gradle stage, lưu log từng stage kể cả khi thất bại, hậu kiểm APK/AAB và xuất `APK_PATH=` cùng kết quả.
- Khi cần cài APK vừa Build, lấy đường dẫn `APK_PATH=` từ output của chính lần chạy Orchestrator đó; không mặc định dùng APK cũ trong `app/build/outputs`.
- Build thất bại: dừng luồng cài đặt, chẩn đoán từ Source Cloud và Gradle stage logs; không lấy APK cũ để thay thế kết quả Build lỗi.
- Orchestrator chỉ Build và hậu kiểm artifact; **không cài APK lên thiết bị**.

### Cài APK và Device Smoke qua ADB

- Cài đặt là bước riêng sau khi Orchestrator Build thành công và xác định được APK đầu ra.
- Kiểm tra `adb devices -l`; chỉ tự chọn thiết bị khi có đúng một thiết bị ở trạng thái `device`. Nếu không có hoặc có nhiều thiết bị, dừng và báo rõ; không tự đoán serial.
- Xác minh APK được lấy từ `APK_PATH` của lần Build hiện tại và file tồn tại trước khi cài.
- Cài/cập nhật bằng `adb -s "$SERIAL" install -r "$APK_PATH"`; không tự uninstall, clear-data hoặc xóa dữ liệu ứng dụng.
- Mở ứng dụng bằng `adb -s "$SERIAL" shell am start -W -n dev.bosz.ctrlui/.app.MainActivity`.
- Thu Logcat qua ADB, kiểm tra process bằng `pidof`, quét crash markers và lưu output vào `artifacts/test-evidence/`.
- Nếu cần dumpsys, gọi qua thiết bị bằng `adb -s "$SERIAL" shell dumpsys ...`; không giả định Android system binaries nằm trong Termux PATH.
- Không dùng `termux-open` để thay thế luồng cài ADB; không chờ `lastUpdateTime` hoặc tự tạo cơ chế xác nhận cài đặt bằng installer UI.
- Không coi mở được Activity hoặc smoke test khởi động là nghiệm thu Workspace. Overlay/Bounds, Node selection và hiệu năng phải có kiểm tra riêng; PASS tính năng vẫn cần đủ năm tiêu chí tại Sổ neo.

### Trình tự chuẩn và hồ sơ

1. Xác định Source root, đọc trạng thái thiết bị ADB và chọn serial hợp lệ.
2. Chạy `ctrlui-build.sh debug`; chỉ tiếp tục nếu Orchestrator PASS và có `APK_PATH` hợp lệ.
3. Cài APK bằng `adb install -r`, mở MainActivity, thu process state và Logcat.
4. Lưu Gradle stage logs trong `artifacts/runtime-evidence/`; lưu install/device/runtime test logs trong `artifacts/test-evidence/`.
5. Lưu command history `.sh` và `.md` trong `artifacts/command-history/`; cập nhật trạng thái hồ sơ bằng output runtime thực tế, không đánh dấu PASS khi chưa có bằng chứng.
6. Không tự push/commit Cloud. Bosz quản lý đồng bộ Local lên GitHub.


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

## Core Boundary Refactor — completed

- Core Boundary Refactor:
  - Chuẩn hóa dependency direction giữa Model, Contracts và Application.
  - Template Repository contract thuộc Core Contracts; Application điều phối qua Use Case và TemplateSummary DTO.
  - Android image preview thuộc Platform adapter; App giữ vai trò Composition Root.
  - Regression Build, Unit Test và Compile: PASS theo runtime evidence `20261229T001941Z-15099/build-unit-test.log`.
  - Chưa triển khai `:data:local`.

## Đang làm

- Hoàn thiện Feature Build end-to-end theo Sổ neo đặc tả.
  - Ưu tiên Build ảnh tĩnh trước, sau đó Build Live.
  - Không chuyển sang `:data:local`, Flow, Template hoặc Simulator khi Build chưa hoàn tất.
  - Build phải tạo canonical Screen/Node Model thực tế; không dùng mock data hoặc placeholder để giả lập kết quả.
  - Build ảnh tĩnh:
    - Chọn và kiểm tra ảnh đầu vào.
    - Phân tích Vision thực tế.
    - Vision foundation tranche 1: VisionAnalyzer contract, Application mapping sang canonical Screen/Node/Bounds/Provenance, Android ML Kit bundled adapter và AppGraph wiring.
    - OCR hiện tại nhận diện văn bản Latin và bounding box; chưa đại diện cho mọi loại UI component hoặc pixel segmentation.
    - Workspace tranche 2: nối Vision vào Build Source, hiển thị ảnh nguồn và overlay Bounds, danh sách/chọn Node, loading/error/retry.
    - Node Editor thêm/sửa/xóa, chỉnh thuộc tính/Bounds và xuất JSON/PNG/Metadata vẫn chưa triển khai.
    - Chọn, thêm, sửa, xóa Node.
    - Chỉnh sửa thuộc tính, Bounds và dữ liệu liên quan.
    - Tạo Screen Model, Node Model, Provenance và JSON.
  - Build Live:
    - Chọn ứng dụng đích và tích hợp quyền/năng lực Android cần thiết.
    - Dump Tree, Vision và Hybrid theo đúng đặc tả.
    - Overlay, bong bóng điều khiển và chỉnh sửa Node realtime.
    - Build Live không sử dụng START/END của Flow Live.
  - Hoàn thiện kiểm tra dữ liệu đầu ra: Bounds, hệ tọa độ, provenance, confidence, JSON, PNG Full/Crop và Metadata theo phạm vi Build.
  - UI phải tuân thủ Cosmic Black, tiếng Việt, điều hướng và phục hồi trạng thái.
  - Chưa tuyên bố nghiệm thu khi thiếu một trong năm tiêu chí: thông minh, chính xác, mượt, nhanh, chất lượng.
- `:data:local` chưa triển khai:
  - Chỉ bắt đầu sau khi Build tạo được dữ liệu Screen/Node thực tế và cấu trúc đầu ra đã ổn định.
  - Lưu Template bền vững là phạm vi của tầng Data sau đó.

## Tiếp theo

- Workspace Editor Scaffold — đang hoàn thiện tương tác Node Workspace:
  - Image Preview giữ aspect ratio, fit-center và vùng hiển thị độc lập.
  - Node Workspace mặc định thu gọn; chỉ hiển thị Node đang chọn, hoặc hướng dẫn chọn Node khi chưa có lựa chọn.
  - Chạm Node trên ảnh chỉ cập nhật lựa chọn hiện hành, không tự mở danh sách.
  - Khi mở danh sách, tự cuộn đến Node đang chọn; khi lựa chọn thay đổi trong trạng thái mở, danh sách tiếp tục cuộn đồng bộ.
  - Chọn Node trong danh sách đồng bộ với BBox và vùng thông tin; thu gọn trở lại chỉ hiển thị Node hiện hành.
  - Vùng thông tin chỉ hiển thị tọa độ, kích thước Bounds và nguồn phân tích; không hiển thị ID hoặc thông tin Provider.
  - UX-03 đã được Bosz xác nhận đạt; Node CRUD và Output JSON/PNG/Metadata vẫn chưa triển khai, không giả lập hành động.
  - UX-03 đã được Bosz xác nhận đạt sau FIX-01 và Device Smoke. Không tiếp tục lặp lại bước kiểm tra UX-03; phạm vi còn lại của Feature Build vẫn phải đáp ứng đầy đủ năm tiêu chí trước khi nghiệm thu toàn Feature.
- Tiếp theo:
  1. Thiết kế và triển khai Node Editor cho ảnh tĩnh/Template: thêm, sửa, xóa Node; chỉnh thuộc tính và Bounds theo pixel nguồn.
  2. Hoàn thiện dữ liệu đầu ra Screen/Node, provenance, confidence, JSON, PNG Full/Crop và Metadata.
  3. Kiểm thử Build ảnh tĩnh trên thiết bị, sửa lỗi theo runtime evidence.
  4. Khảo sát và thiết kế Build Live: target app, Dump Tree, Vision/Hybrid, Overlay và điều khiển.
  5. Triển khai, kiểm thử Build Live và hoàn thiện đầu ra JSON/PNG/Metadata.
  6. Chỉ nghiệm thu Build khi đủ năm tiêu chí tại Sổ neo.
  7. Sau Build mới thiết kế `:data:local`, rồi tiếp tục Flow, Template và Simulator.

## Hồ sơ liên quan

- Build static Workspace implementation: `20261229-091500-BUILD-STATIC-03`.
- Node Workspace selection/collapse and viewer-info refinement: `20261229-NODE-WORKSPACE-UX-02`.
- Node Workspace collapsed-current-node and synchronized list scrolling: `20261229-NODE-WORKSPACE-UX-03`.
- Node Workspace UX-03 repair: `20261229-NODE-WORKSPACE-UX-03-FIX-01`.
- Node Workspace UX-03 device smoke: `20261229-NODE-WORKSPACE-UX-03-DEVICE-01`.
- Node Workspace UX-03 close/status reconciliation: `20261229-NODE-WORKSPACE-UX-03-CLOSE-02`.

- Vision foundation implementation: `20261229-085636-BUILD-STATIC-02`.

- Build roadmap update: `20261229-073200-BUILD-ROADMAP-01` (Progress-only; chưa triển khai Feature Source).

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

- Backup phiên `20261229-NODE-WORKSPACE-UX-02`: `~/None/backup/ctrlui/20261229-NODE-WORKSPACE-UX-02/` (BuildSourceScreen.kt, Progress.md).
- File sửa trong phiên CLOSE-02: `Progress.md`; tạo mới command-history `.sh` và `.md`. Source không bị sửa.
- Không sửa Sổ neo đặc tả hoặc bộ 3 tài liệu Termux.


### UX-03 Device Smoke — 20261229-NODE-WORKSPACE-UX-03-DEVICE-01
- Debug APK đã cài/cập nhật và MainActivity đã mở; process còn hoạt động sau kiểm tra khởi động.
- Logcat đã được lưu và không phát hiện crash marker theo bộ lọc smoke.
- Ảnh màn hình thiết bị đã được lưu trong `artifacts/test-evidence/`.
- Bosz đã xác nhận nghiệm thu UX-03: trạng thái thu gọn, Node hiện hành và hành vi Workspace được chấp nhận. Device Smoke chỉ chứng minh cài đặt, mở Activity, process và crash-marker scan; không diễn giải các bước smoke đó thành bằng chứng độc lập cho toàn bộ năm tiêu chí chất lượng.
