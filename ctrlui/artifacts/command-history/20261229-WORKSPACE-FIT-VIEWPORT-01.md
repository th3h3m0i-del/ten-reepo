# Workspace Fit Viewport

## Phạm vi
- BuildSourceScreen.kt
- Progress.md

## Thay đổi
- Chỉ giữ vertical scroll cho các trạng thái chưa có Screen.
- Workspace dùng chiều cao khả dụng; Canvas nằm trong vùng co giãn và được căn giữa.
- Giữ nguyên AndroidImageWorkspace, tỷ lệ ảnh, pixel Bounds, zoom/pan và hit-test.
- Node panel mặc định gọn; vùng danh sách chỉ cuộn khi mở rộng.
- Nút quay lại nguồn được neo bên dưới.
- Progress ghi nhận trạng thái chờ kiểm tra trực quan, không đánh dấu PASS.

## Ranh giới
Không sửa Vision, Core, Model, Navigation, dependency hoặc AndroidImageWorkspace.
Không Build, cài APK, commit hay push Cloud.
