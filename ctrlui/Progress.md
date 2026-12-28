# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Phạm vi: local-first, offline, Android native.
- Gradle hiện chỉ có module `:app`; package boundary không đồng nghĩa Gradle module.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- App Shell / Navigation đã có Source; Build trước đây là placeholder.
- Debug, Unit Test, Release APK, Release AAB và Fresh R8: pipeline `all --fresh` đã PASS theo hồ sơ trước.
- Release APK unsigned; Release AAB đã xác minh chữ ký theo hồ sơ trước.
- Cài Debug APK, startup smoke và thao tác App Shell / Navigation: PASS theo kết quả đã ghi nhận trước.
- Chưa có Feature nào được nghiệm thu đủ năm tiêu chí tại Sổ neo.

## Đã hoàn tất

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
- Triển khai Source lần đầu cho Build Source:
  - UI State, Event và reducer độc lập để kiểm thử.
  - Android Photo Picker được cô lập trong Platform adapter.
  - Image validator kiểm tra MIME và khả năng mở/đọc nội dung.
  - Template Catalog application contract; mặc định `NotConfigured`, không giả làm kho mẫu rỗng.
  - Build Source session state giữ trong bộ nhớ khi process còn sống; không lưu URI vào database.
  - Continue mở bước chuẩn bị; chưa gọi provider phân tích.
  - Unit Test cho reducer: PASS trong session 20261228-025623-BUILD-SOURCE-VERIFY-01.

## Đang làm

- Build Source: Debug Build và Unit Test PASS; chờ smoke test Photo Picker trên thiết bị.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa được tự suy diễn.

## Tiếp theo

1. Smoke test Photo Picker: chọn ảnh hợp lệ, hủy chọn, chọn ảnh không đọc được, chuyển qua lại giữa nguồn ảnh và mẫu.
3. Xác nhận URI chỉ dùng trong phiên process hiện tại; sau khi process kết thúc phải chọn lại nếu không có cơ chế lưu trữ được duyệt.
4. Thiết kế canonical Template model, Repository và persistence trước khi nối Template Catalog.
5. Thiết kế hợp đồng chuẩn bị/phân tích trước khi tích hợp Dump, Vision hoặc Hybrid.
6. Nghiệm thu Build theo đủ năm tiêu chí trong Sổ neo; chỉ PASS khi cả năm cùng đạt.

- Command history: `ctrlui/artifacts/command-history/20261228-080350-BUILD-SOURCE-DEVICE-SURVEY-01.md` và `20261228-080350-BUILD-SOURCE-DEVICE-SURVEY-01.sh`.
- Backup Progress: `/data/data/com.termux/files/home/None/backup/ctrlui/20261228-080350-BUILD-SOURCE-DEVICE-SURVEY-01/Progress.md.before`.
- Build Source verification: Debug Build=PASS; Unit Test=PASS (session 20261228-142200-BUILD-SOURCE-RECONCILE-01, Bosz runtime output).
- Device smoke: đang chờ khảo sát môi trường và kiểm thử thủ công.

## File và backup

- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/core/application/build/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/platform/android/media/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/features/build/`.
- Source cập nhật: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/AppGraph.kt`.
- Source cập nhật: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/CtrlUiApp.kt`.
- Source cập nhật: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationHost.kt`.
- Test: `ctrlui/app/src/test/java/dev/bosz/ctrlui/features/build/`.
- Hồ sơ: `ctrlui/Progress.md`.
- Command history: `ctrlui/artifacts/command-history/20261228-025323-BUILD-SOURCE-IMPL-02.md` và `20261228-025323-BUILD-SOURCE-IMPL-02.sh`.
- Backup file đích đã tồn tại: `~/None/backup/ctrlui/20261228-025323-BUILD-SOURCE-IMPL-02/source/`.
- Tmp/log: `~/None/tmp/ctrlui/20261228-025323-BUILD-SOURCE-IMPL-02/`.
- Command history: `ctrlui/artifacts/command-history/20261228-142200-BUILD-SOURCE-RECONCILE-01.md` và `20261228-142200-BUILD-SOURCE-RECONCILE-01.sh`.
- Backup Progress: `/data/data/com.termux/files/home/None/backup/ctrlui/20261228-142200-BUILD-SOURCE-RECONCILE-01/Progress.md.before`.
- History reconciliation: session `20261228-142200-BUILD-SOURCE-RECONCILE-01` ghi nhận `20261228-054050-GITIGNORE-SRC-WHITELIST-02` PASS theo runtime output và GitHub push; bản ghi cũ không bị ghi đè.
- Build Source verification: Debug Build=PASS; Unit Test=PASS.
