# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Source hiện triển khai trong Gradle module :app; package giữ ranh giới theo kiến trúc.
- App Shell / Navigation đã có Source.
- Debug, Unit Test, Release APK, Release AAB và Fresh R8: pipeline `all --fresh` đã PASS.
- Release APK hiện là unsigned; Release AAB đã xác minh chữ ký.
- Cài Debug APK, startup smoke và kiểm thử tương tác App Shell / Navigation: PASS theo kết quả thực tế đã ghi nhận.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí tại Sổ neo.

## Đã hoàn tất

- Duyệt kiến trúc logic và cây trách nhiệm vật lý.
- Duyệt build baseline qua project thử nghiệm cô lập.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Tạo .gitignore.
- Build Debug: PASS.
- Unit Test :app:testDebugUnitTest: PASS.
- Release APK: build và kiểm tra cấu trúc PASS; chưa ký.
- Release AAB: build, cấu trúc và chữ ký PASS.
- Fresh R8: PASS.
- Cài Debug APK qua ADB: PASS.
- MainActivity cold start: PASS, 550 ms.
- Tiến trình ứng dụng còn sống sau 12 giây; Activity đúng foreground.
- Logcat không phát hiện crash marker trong cửa sổ kiểm tra.
- Startup smoke session: 20261227-CTRLUI-DEVICE-SMOKE-01.
- Thu thập App Shell UI hierarchy và screenshot: PASS.
- Kiểm thử thủ công thao tác mở Feature và Back trên thiết bị: Bosz xác nhận đạt.
- Duyệt thiết kế màn hình chọn nguồn Build thường:
  - Màn hình đầu vào: `BuildSourceScreen`.
  - Hai nguồn: Ảnh chụp màn hình và Mẫu có sẵn.
  - Build thường tách biệt với luồng Build Live.
  - Chọn ảnh: mở trình chọn ảnh hệ thống; nhận ảnh thì hiển thị trạng thái đã chọn.
  - Hủy chọn ảnh: quay lại màn hình, không phát sinh dữ liệu.
  - Không đọc được ảnh: báo lỗi cụ thể và cho phép chọn lại.
  - Chọn mẫu: mở danh sách mẫu local; danh sách rỗng phải hiển thị trạng thái trống, không tạo dữ liệu giả.
  - Chỉ chuyển sang bước chuẩn bị phân tích khi có đầu vào hợp lệ; không tự khởi chạy phân tích khi chưa có đầu vào.
  - Giữ trạng thái local/offline; chưa có dữ liệu gần đây thì không hiển thị mục giả.
  - Chưa quyết định cách lưu ảnh, vòng đời URI, hợp đồng Template và Source placement.

## Đang làm

- Khóa UI State, event và luồng chuyển trạng thái cho màn hình đầu vào Build.
- Chưa có Feature nghiệp vụ nào được nghiệm thu đủ năm tiêu chí.

## Tiếp theo

1. Thiết kế UI State, event và trạng thái tải/chọn/hủy/lỗi/rỗng của Build.
2. Thiết kế hợp đồng nhận ảnh, vòng đời URI, truy xuất Template và chuẩn bị phân tích.
3. Đối chiếu canonical models và dependency boundaries; xác định vị trí Source mà không tự suy diễn Gradle module.
4. Duyệt hợp đồng và phạm vi Source trước khi triển khai.
5. Kiểm thử Feature theo đủ năm tiêu chí tại Sổ neo; chỉ PASS khi cả năm đều đạt.

## File và backup

- Source: ctrlui/app/, các Gradle config tại ctrlui/, ctrlui/.gitignore.
- Hồ sơ: ctrlui/Progress.md, ctrlui/Sổ neo đặc tả.md.
- Build script: ctrlui/ctrlui-build.sh.
- History: ctrlui/artifacts/command-history/.
- Backup Progress trước cập nhật: ~/None/backup/ctrlui/20261227-CTRLUI-POSTBUILD-02/Progress.md.before.
- Build log: ~/None/tmp/ctrlui/20261227T125550Z-30361/logs/.
- History smoke test: ctrlui/artifacts/command-history/20261227-CTRLUI-DEVICE-SMOKE-01.md.
- History App Shell capture: ctrlui/artifacts/command-history/20261227-135726-CTRLUI-APP-SHELL-CAPTURE-01.md.
