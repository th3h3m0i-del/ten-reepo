# CtrlUi — Progress

<!-- CTRLUI-PROJECT-INIT-20261227 -->
## Khởi tạo dự án CtrlUi

### Mục tiêu
- Tạo Source root local tại `~/ten-reepo/ctrlui/`.
- Sổ tiến độ là `ctrlui/Progress.md`.
- Giai đoạn khởi tạo này chỉ tạo thư mục dự án và sổ tiến độ; không tạo cây kiến trúc, source code, cấu hình build hoặc thư mục con.

### Baseline
- Repository cloud: `th3h3m0i-del/ten-reepo`, branch `main`.
- Tại thời điểm khởi tạo, repository cloud chưa có nội dung CtrlUi; `ctrlui/Progress.md` và Sổ neo trên cloud chưa tồn tại.
- Sổ neo đặc tả hiện được cung cấp riêng trong Project Files; chưa đồng bộ lên cloud.

### Trình tự dự án đã chốt
1. **Khởi tạo dự án:** tạo `ctrlui/` và `Progress.md`.
2. **Thiết kế kiến trúc và cấu hình app:** khảo sát yêu cầu trong Sổ neo; xác định kiến trúc tổng thể, module/trách nhiệm, data flow, ranh giới Android/Termux/ADB/Accessibility/Overlay, lưu trữ local, bảo mật/quyền, stack kỹ thuật, build configuration, dependency và chiến lược kiểm thử. Chưa tạo code/config trước khi kiến trúc được duyệt.
3. **Thiết kế UI/UX:** chỉ bắt đầu sau khi kiến trúc và cấu hình app đã được thiết kế, phản biện và duyệt. Sau đó triển khai tuần tự từng màn hình, bắt đầu Home; màn hình cha phải được duyệt/khóa trước khi mở nhánh con.
4. **Triển khai:** thực hiện sau khi các thiết kế tương ứng được duyệt; giữ source, kiến trúc và runtime khớp nhau.

### Quy tắc
- Sổ neo đặc tả giữ quyết định sản phẩm/kiến trúc bền vững; Progress.md giữ trạng thái, kế hoạch tạm thời, việc xong/đang làm/tiếp theo và file chạm/backup.
- Không tự suy diễn stack, package, module, dependency hoặc quyền Android khi chưa phân tích và chốt.
- Không tạo cây thư mục hoặc file cấu hình trước khi kiến trúc tương ứng được duyệt.
- Mỗi tính năng phải đồng thời đạt: thông minh, chính xác, mượt, nhanh, chất lượng.
- CTRL-11: lưu từng khối lệnh riêng trong Library `/CtrlUi/Command History/`; chỉ cập nhật PASS/FAIL khi có output thực tế.

### Trạng thái
- Project root `ctrlui/`: đang khởi tạo.
- Progress.md: đang khởi tạo.
- Thiết kế kiến trúc và cấu hình app: Pending.
- UI/UX: Blocked until architecture and app configuration are approved.
- Source code/build config: Not started.

### Phiên hiện tại
- Session: `CTRLUI-20261227-PROJECT-INIT-03`.
- Phạm vi file: chỉ `ctrlui/Progress.md`.
- Tiếp theo sau khi khởi tạo thành công: khảo sát local runtime/toolchain và đối chiếu toàn bộ Sổ neo; sau đó lập đề xuất kiến trúc + cấu hình app để Bosz duyệt.
