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
- Project root `ctrlui/`: initialized and synchronized to origin/main.
- Progress.md: initialized; architecture decision recorded below.
- Kiến trúc logic: Approved; cấu hình kỹ thuật/build: Pending next session.
- UI/UX: Blocked until technical configuration is completed and approved.
- Source code/build config: Not started; no scaffold authorized.

### Phiên hiện tại
- Session: `CTRLUI-20261227-PROJECT-INIT-03`.
- Phạm vi file: chỉ `ctrlui/Progress.md`.
- Tiếp theo sau khi khởi tạo thành công: khảo sát local runtime/toolchain và đối chiếu toàn bộ Sổ neo; sau đó lập đề xuất kiến trúc + cấu hình app để Bosz duyệt.
<!-- CTRLUI-ARCH-APPROVED-20261227 -->
## Kiến trúc logic đã duyệt

### Trạng thái và phạm vi
- Bosz đã duyệt kiến trúc Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Core bất biến về hợp đồng, mô hình dữ liệu, luật nghiệp vụ, use case, capability contract và error contract; công nghệ thực thi nằm ngoài Core.
- Cây kiến trúc được duyệt ở mức trách nhiệm logic, chưa phải cây thư mục vật lý và chưa quyết định số lượng Gradle module.
- Không tạo source code, cây thư mục kiến trúc, module, build config hoặc dependency trong phiên cập nhật này.

### Ranh giới kiến trúc
1. **Foundation/Core:** contracts, domain models/rules, application use cases, capability contracts, provider API và serialization/schema versioning. Core không phụ thuộc Android SDK, Termux, ADB, Accessibility, thư viện phân tích hay dịch vụ mạng.
2. **Features:** Build, Flow, Template, Simulator và Live Session; gọi nghiệp vụ qua application/use-case contracts.
3. **Providers/Adapters:** các triển khai thay thế được cho Analysis (Dump Tree, Vision, OCR, Pixel Analysis, Hybrid), Storage local và Execution (Android Accessibility, ADB shell, Shizuku). Provider phụ thuộc hợp đồng Core, không được kéo dependency ngược vào Core.
4. **Platform:** adapter Android cho Accessibility, Overlay, MediaProjection, Foreground Service và Permission; Termux bridge chỉ là tích hợp tùy chọn, không phải điều kiện để Core hoạt động.
5. **Orchestration:** Provider Registry, Capability Resolver, Execution Planner, Fallback Policy và Dependency Assembly. Chỉ chọn provider khi capability, quyền, dữ liệu, tài nguyên và điều kiện thực thi đáp ứng.
6. **Data:** repositories, local persistence, migrations, import/export và backup/recovery; Domain/use case không phụ thuộc trực tiếp database cụ thể.
7. **Presentation:** navigation, design system, components và screens; UI không chứa luật nghiệp vụ.
8. **Quality:** unit, contract, integration, provider và regression tests.

### Bất biến nghiệp vụ và dữ liệu
- Canonical models tối thiểu: Screen, Node, Flow, Transition, Action, Template và Simulation Result.
- Node giữ bounds, properties, provenance, confidence khi có; kết quả Dump/Vision cùng đại diện một thành phần phải hợp nhất thành một Node và giữ nguồn gốc; không nhân bản hoặc gộp nhầm.
- Flow Previous không tạo màn hình/transition mới, không đổi thứ tự; chỉnh sửa cập nhật màn hình hiện có.
- Pause/Resume/Re-analysis tuân thủ đặc tả sản phẩm; Re-analysis không tự tạo thêm màn hình Flow và không xóa lịch sử cũ.
- Simulator Offline không mở app đích, không dùng Accessibility/ADB, không tác động thiết bị ngoài và không sửa Template gốc; thiếu dữ liệu/capability phải báo đúng trạng thái, không giả thành công.
- Schema có version; thay provider/storage không được âm thầm làm sai dữ liệu đã lưu.
- Provider phải qua contract validation và regression tests; timeout/cancellation/lỗi được chuẩn hóa; provider không được tự ý ghi đè luật nghiệp vụ.

### Quy tắc lắp ráp và thay thế
- Dependency direction: Presentation/Features/Providers/Platform phụ thuộc vào hợp đồng phù hợp; Core không phụ thuộc các lớp ngoài.
- Provider được tích hợp có kiểm soát; không tải và thực thi mã plugin tùy ý/dynamic code.
- Provider Registry chỉ công bố provider đã đăng ký và qua kiểm tra hợp đồng.
- Capability Resolver kiểm tra quyền, input, tài nguyên, tương thích và điều kiện runtime trước khi chạy.
- Fallback chỉ theo policy tường minh; không che giấu lỗi hoặc báo thành công giả.

### Online — Coming Soon / Out of Scope hiện tại
- Online là hướng tương lai, chưa thiết kế và chưa triển khai trong giai đoạn hiện tại.
- Không khảo sát, chọn, tích hợp hoặc thêm dependency cho Remote Engine, Online Provider, Networking, Cloud Storage, Sync hay dịch vụ Internet.
- Không tạo abstraction/API chỉ để phục vụ Online ở thời điểm này. Chỉ giữ nguyên tắc không khóa Core vào một provider cụ thể; xem xét Online trong một quyết định kiến trúc tương lai riêng.
- Hiện tại tập trung Local-first và Offline; không có truyền dữ liệu ra ngoài.

### Trình tự tiếp theo đã chốt
1. Phiên kế tiếp: khảo sát lại môi trường Android/Termux và toolchain thực tế; kiểm tra SDK/JDK/Gradle/AGP/Kotlin, build tools, thiết bị và khả năng build Android. Kết quả survey trước chỉ là dữ liệu tham khảo, không thay thế khảo sát mới.
2. Từ kết quả survey, đề xuất và chốt cấu hình kỹ thuật: module boundaries vật lý, package, min/target SDK, Gradle/AGP/JDK/Kotlin, dependency local cần thiết, quyền/Manifest, lưu trữ và chiến lược test.
3. Chỉ sau khi cấu hình kỹ thuật được duyệt mới chuyển sang thiết kế UI/UX theo trình tự đã chốt.
4. Chưa tạo cây thư mục, source, Gradle files hoặc build config trước các phê duyệt tương ứng.

### Phiên cập nhật
- Session: `CTRLUI-20261227-ARCH-APPROVED-01`.
- Chạm duy nhất: `ctrlui/Progress.md`.
- Backup trước cập nhật: `~/None/backup/ctrlui/CTRLUI-20261227-ARCH-APPROVED-01/Progress.md.before`.
