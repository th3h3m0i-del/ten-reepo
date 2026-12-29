# Workspace Weight Import Repair

- Scope: chỉ xóa import trực tiếp `androidx.compose.foundation.layout.weight` khỏi BuildSourceScreen.kt.
- Giữ nguyên các lời gọi `.weight(1f)` trong Column scope.
- Không sửa AndroidImageWorkspace.kt.
- Cập nhật Progress.md ghi nhận compiler failure và trạng thái chờ xác minh.
- Backup trước sửa nằm trong thư mục session tương ứng.
- Sau sửa chạy `bash "$SOURCE_ROOT/ctrlui-build.sh" debug`.
- Chỉ cài APK lấy từ APK_PATH của lần Build hiện tại nếu Build thành công.
