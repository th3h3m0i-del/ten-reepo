### ĐẶC TẢ SẢN PHẨM CtrlUi

### 1\. Mục tiêu sản phẩm

CtrlUi là ứng dụng Android native phục vụ cá nhân, không phát hành thương mại.

Mục tiêu: Phân tích ứng dụng Android đích, nhận diện và mô hình hóa giao diện, xây dựng quy trình tương tác, mô phỏng Offline và làm nền tảng cho việc tự động điều khiển UI ứng dụng đích.

Ứng dụng ưu tiên xử lý và lưu trữ local, khai thác các năng lực được cấp trên thiết bị, bao gồm:

* Android Accessibility.

* Android Overlay.

* Termux.

* ADB shell.

* Phân tích cấu trúc giao diện và hình ảnh.

* Xử lý, lưu trữ và thực thi dữ liệu tại thiết bị.

### 2\. Tiêu chí chất lượng

### 2.1. Tiêu chí toàn ứng dụng

* Sang: Giao diện cao cấp, nhất quán và chỉn chu.

* Mượt: Chuyển cảnh, thao tác và xử lý tự nhiên, không giật bất hợp lý.

* Local: Ưu tiên xử lý, lưu trữ và vận hành tại thiết bị.

* Chất lượng: Kiến trúc, dữ liệu, độ ổn định và trải nghiệm hoàn thiện.

* Cá nhân: Phục vụ nhu cầu sử dụng riêng, không định hướng phát hành đại trà.

### 2.2. Tiêu chí từng tính năng

Mỗi tính năng phải đạt đầy đủ năm tiêu chí:

* Thông minh: Nhận biết ngữ cảnh, hiểu dữ liệu và xử lý đúng mục đích.

* Chính xác: Kết quả đúng, không suy đoán tùy tiện, không làm sai dữ liệu.

* Mượt: Tương tác tự nhiên, không giật và không gây cản trở.

* Nhanh: Phản hồi và xử lý nhanh trong giới hạn phần cứng.

* Chất lượng: Nghiệp vụ, dữ liệu, giao diện, độ ổn định và khả năng phục hồi hoàn thiện.

Mỗi tính năng chỉ được nghiệm thu PASS khi cả năm tiêu chí đều đạt. Không lấy kết quả tốt của tiêu chí này bù cho tiêu chí khác.

### 3\. Build

### 3.1. Mục đích

Phân tích, mô hình hóa và chỉnh sửa một màn hình giao diện thành dữ liệu Node có cấu trúc.

### 3.2. Đầu vào

Ảnh tĩnh:

* Chọn một ảnh chụp màn hình.

* Hoặc chọn một Template có sẵn.

App đích:

* Chọn ứng dụng đích.

* Mở ứng dụng đích và làm việc trực tiếp trên màn hình thực tế.

### 3.3. Phương pháp phân tích

| Phương pháp | Ảnh tĩnh | App đích |
| ----------- | -------- | -------- |
| Dump Tree   | Không    | Có       |
| Vision      | Có       | Có       |
| Hybrid      | Không    | Có       |

Vision hỗ trợ các phương pháp như OCR, Pixel Analysis, OpenCV và các bộ phân tích hình ảnh phù hợp.

Hybrid:

* Dump Tree và Vision chạy song song.

* Đối chiếu kết quả để xác định các Node cùng đại diện một thành phần giao diện.

* Chỉ Dump phát hiện: một Node, nguồn `dump`.

* Chỉ Vision phát hiện: một Node, nguồn `vision`.

* Cả hai cùng phát hiện một thành phần: hợp nhất thành một Node, nguồn `dump+vision`.

* Node hợp nhất giữ provenance của cả hai nguồn để truy xuất dữ liệu gốc.

* Không nhân bản Node cùng thành phần.

* Không gộp các thành phần khác nhau chỉ vì gần nhau hoặc có hình dạng tương tự.

### 3.4. Chỉnh sửa

Ảnh tĩnh/Template:

* Hiển thị ảnh và Node trong giao diện Build.

* Vẽ Node và bounds trên ảnh.

* Chọn, thêm, sửa và xóa Node.

* Chỉnh sửa thuộc tính và dữ liệu liên quan bằng giao diện chỉnh sửa.

App đích/Live:

* CtrlUi thu nhỏ thành bong bóng nổi khi mở app đích.

* Overlay được vẽ trực tiếp trên màn hình app đích.

* Node được chọn, tạo và chỉnh sửa trực tiếp realtime.

* Không sử dụng panel chỉnh sửa kiểu ảnh tĩnh/Template.

* Bong bóng nổi là trung tâm điều khiển phiên Live.

### 3.5. Đầu ra

* Mô hình dữ liệu một màn hình.

* Danh sách Node và thuộc tính.

* Bounds và hệ tọa độ.

* Nguồn phân tích, provenance và confidence nếu có.

* Dữ liệu chú thích và chỉnh sửa.

* JSON.

* Template lưu local để sử dụng trong Flow và Simulator.

### 4\. Flow

### 4.1. Mục đích

Phân tích nhiều màn hình, liên kết chúng thành một quy trình liên tục và lưu thành Template.

### 4.2. Đầu vào

Ảnh tĩnh:

* Nhận nhiều ảnh màn hình.

* Hoặc nhận nhiều Template Build.

* Hoặc nhận Template Flow.

App đích:

* Chọn ứng dụng đích.

* Mở ứng dụng và vào chế độ Live Overlay.

### 4.3. Phương pháp phân tích

| Phương pháp | Ảnh tĩnh | App đích |
| ----------- | -------- | -------- |
| Dump Tree   | Không    | Có       |
| Vision      | Có       | Có       |
| Hybrid      | Không    | Có       |

Quy tắc phân tích và hợp nhất Node giống Build.

Mỗi màn hình được phân tích và chỉnh sửa riêng, có dữ liệu riêng.

### 4.4. Điều hướng và chỉnh sửa

Có hai thao tác điều hướng:

* `Next`: Chuyển sang màn hình tiếp theo.

* `Previous`: Quay lại màn hình trước để xem hoặc chỉnh sửa.

Quy tắc Previous:

* Không tạo thêm màn hình trong Flow.

* Không tạo thêm bước chuyển tiếp.

* Nếu chỉnh sửa thì cập nhật dữ liệu màn hình cũ.

* Nếu không chỉnh sửa thì giữ nguyên dữ liệu.

* Không nhân bản màn hình.

* Không làm thay đổi thứ tự Flow.

Ví dụ:

`A → B → C → Previous về B → sửa B → Next → C → D`

Flow đầu ra:

`A → B → C → D`

### 4.5. Chỉnh sửa ảnh tĩnh/Template

* Hiển thị ảnh và Node.

* Chỉnh sửa trong giao diện Flow.

* Next/Previous để xử lý từng màn hình.

* Hoàn tất toàn bộ danh sách ảnh.

### 4.6. Chỉnh sửa App đích/Live

* Mở app đích.

* CtrlUi thu nhỏ thành bong bóng nổi.

* Bấm `START` để bắt đầu thu thập.

* Phân tích màn hình thực tế bằng Dump Tree, Vision hoặc Hybrid.

* Vẽ Node và chỉnh sửa trực tiếp realtime trên app đích.

* Có công tắc bật/tắt Overlay.

* Có Next/Previous để điều hướng dữ liệu màn hình.

* Bấm `END` để kết thúc phiên thu thập.

### 4.7. Đầu ra

* JSON mô tả toàn bộ Flow.

* Danh sách màn hình theo thứ tự.

* Node và dữ liệu phân tích từng màn hình.

* Quan hệ chuyển tiếp giữa các màn hình.

* Action và dữ liệu liên quan.

* PNG Full.

* PNG Crop.

* Metadata.

* Template lưu local để tái sử dụng.

Mỗi Action có bộ dữ liệu:

`Before | Action Overlay trên Before | After | Metadata`

Các thành phần phải liên kết nhất quán bằng định danh tương ứng.

Flow đầu ra là chuỗi màn hình liên tục theo thứ tự thực tế. Thao tác Previous không tạo thêm bước Flow.

### 5\. Bong bóng nổi và Overlay trong Build/Flow Live

### 5.1. Bong bóng nổi

Khi mở app đích, CtrlUi thu nhỏ thành bong bóng nổi. Bong bóng là trung tâm điều khiển CtrlUi trong khi app đích đang hiển thị.

### 5.2. Điều khiển

| Điều khiển     | Chức năng                               |
| -------------- | --------------------------------------- |
| Overlay ON/OFF | Bật/tắt lớp vẽ Node trên app đích       |
| Pause          | Tạm dừng hoạt động Live                 |
| Resume         | Tiếp tục hoạt động Live                 |
| Re-analysis    | Phân tích lại trạng thái mới sau Resume |
| START          | Bắt đầu phiên Flow Live                 |
| END            | Kết thúc phiên Flow Live                |

START và END áp dụng cho Flow Live. Build Live không cần START/END theo nghĩa thu thập Flow.

### 5.3. Overlay ON/OFF

* ON: Hiển thị lớp vẽ Node trên app đích.

* OFF: Ẩn lớp vẽ Node.

* Chỉ thay đổi trạng thái hiển thị Overlay.

* Không mặc định dừng phiên hoặc hoạt động phân tích.

### 5.4. Pause

Khi Pause:

* Dừng thu thập dữ liệu mới.

* Dừng phân tích mới.

* Dừng cập nhật Overlay.

* Dừng thao tác chỉnh sửa Node.

* Không can thiệp vào thao tác chạm, kéo, nhập liệu của app đích.

* Giữ nguyên dữ liệu đã thu thập và trạng thái phiên.

* Bong bóng nổi vẫn tồn tại để điều khiển.

App đích được sử dụng bình thường trong thời gian Pause.

### 5.5. Resume

Khi Resume:

* Tiếp tục phiên từ trạng thái đã lưu.

* Không mất dữ liệu hoặc chỉnh sửa trước Pause.

* Không tự động sử dụng dữ liệu cũ để thay thế trạng thái mới của app đích.

* Cho phép sử dụng Re-analysis để phân tích lại trạng thái hiện tại.

### 5.6. Re-analysis

* Chỉ khả dụng sau khi đã Resume.

* Phân tích lại trạng thái app đích tại thời điểm sau Resume.

* Thu thập dữ liệu mới từ trạng thái hiện tại.

* Không sử dụng dữ liệu trước Resume làm dữ liệu đầu vào cho lần phân tích mới.

* Cập nhật kết quả phân tích theo trạng thái mới.

* Giữ lại dữ liệu và lịch sử đã lưu trước đó, không tự ý xóa dữ liệu cũ.

* Không tạo thêm màn hình Flow chỉ vì thực hiện Re-analysis trên màn hình hiện tại.

### 6\. Simulator

### 6.1. Mục đích

Nhận Template, json và mô phỏng quy trình tương tác Live trong môi trường Offline, không cần mở app đích.

Simulator có hai lớp chức năng.

### 6.2. Mô phỏng tương tác

* Hiển thị màn hình từ Template.

* Người dùng chạm, kéo và Back trực tiếp trên màn hình mô phỏng.

* Xác định Node và Action tương ứng.

* Kiểm tra bounds, điều kiện và Transition.

* Chuyển sang màn hình tiếp theo nếu hợp lệ.

* Hiển thị lỗi và nguyên nhân nếu không hợp lệ.

### 6.3. Mô phỏng thực thi

* Chạy Action theo thứ tự trong Template.

* Kiểm tra điều kiện trước và sau Action.

* Đối chiếu kết quả mong đợi.

* Ghi nhận trạng thái từng bước.

* Phát hiện Node không tồn tại, Action không hợp lệ, thiếu màn hình đích hoặc sai kết quả.

* Hỗ trợ chạy từng bước hoặc liên tục.

### 6.4. Điều khiển Simulator

* Pause/Resume.

* Restart.

* Back/Previous.

* Chạy lại từ checkpoint.

* Xem Before/After.

* Xem lịch sử Action.

* Xem lỗi và thời gian xử lý.

### 6.5. Đầu ra

* Kết quả mô phỏng từng bước.

* Báo cáo PASS/FAIL.

* Lý do thất bại.

* Thời gian thực thi.

* Lịch sử Action.

* Dữ liệu đối chiếu Before/After.

* Thông tin thiếu dữ liệu hoặc capability.

### 6.6. Ranh giới

* Chạy Offline trên dữ liệu Template local.

* Không mở app đích.

* Không thực thi Accessibility hoặc ADB.

* Không tác động thiết bị bên ngoài.

* Không giả lập thành công khi thiếu dữ liệu hoặc điều kiện kiểm chứng.

* Không thay đổi Template gốc.

### 7\. Quan hệ giữa các tính năng

BUILD

Phân tích và mô hình hóa một màn hình

Screen Model + JSON

FLOW

Liên kết nhiều màn hình thành quy trình

Flow JSON + PNG + Metadata

TEMPLATE

Dữ liệu quy trình có thể tái sử dụng

Template lưu local

SIMULATOR

Mô phỏng và kiểm thử Offline

Simulation Report

* Build tạo mô hình một màn hình.

* Flow tổ chức nhiều màn hình thành quy trình.

* Template lưu trữ quy trình có thể tái sử dụng.

* Simulator kiểm thử quy trình trong môi trường Offline.

* Dữ liệu Build, Flow và Template là nền tảng cho mục tiêu phân tích và tự động điều khiển UI ứng dụng đích.


### 7\. Ngôn ngữ thiết kế tổng thể

### 7.1. Phong cách Cosmic Black: giao diện công cụ kỹ thuật cao cấp, lấy cảm hứng từ không gian vũ trụ.

Tỷ lệ thị giác:
- 85%: đen sâu, đen không gian và xám than.
- 15%: xanh lá, đỏ và vàng phối hợp.
- Không dùng màu nhấn tràn lan hoặc chỉ để trang trí.

Bảng màu chuẩn:
| Tên | Mã màu | Vai trò |
|---|---|---|
| Void Black | `#050608` | Nền chính |
| Deep Space | `#0A0D12` | Nền trang |
| Surface | `#111720` | Thẻ và vùng nội dung |
| Surface Raised | `#19212C` | Panel và hộp nổi |
| Border | `#283342` | Viền phân cách |
| Green | `#22C55E` | Thành công, hành động chính, trạng thái bật |
| Red | `#EF4444` | Lỗi, xóa, dừng và hành động nguy hiểm |
| Yellow | `#FACC15` | Cảnh báo và thông tin cần chú ý |
| Text Primary | `#F8FAFC` | Nội dung chính |
| Text Secondary | `#A1AAB8` | Nội dung phụ |

Màu sắc phải có ý nghĩa thống nhất và không được là tín hiệu duy nhất. Trạng thái quan trọng phải đi kèm chữ hoặc biểu tượng.

### 7.2. Ngôn ngữ hiển thị và thuật ngữ

UI thuần tiếng Việt. Đây là quy tắc bắt buộc đối với toàn bộ nội dung người dùng nhìn thấy:
- Tên trang, chức năng, tiêu đề, nút, nhãn và mô tả.
- Hướng dẫn, thông báo, trạng thái, lỗi và hộp xác nhận.
- Câu chữ ngắn gọn, dễ hiểu, dễ hình dung; có hướng dẫn ngay tại nơi cần thao tác.
- Không yêu cầu người dùng phải biết thuật ngữ kỹ thuật mới sử dụng được ứng dụng.

Tiếng Anh được sử dụng trong source/backend, API, class, biến, schema, enum và định danh kỹ thuật. Các định danh và giá trị kỹ thuật được giữ nguyên trong source/backend. Chỉ chuyển đổi ở lớp hiển thị; không dịch hoặc sửa giá trị dữ liệu gốc.

### 8. Lịch sử khối lệnh CtrlUi — Cloud Artifacts (CTRL-11)

#### 8.1. Nguồn chuẩn và vị trí lưu

- Mỗi khối lệnh được AI sinh cho dự án CtrlUi phải có một bản ghi riêng trong Source repository tại `ctrlui/artifacts/command-history/`.
- Thư mục này được đồng bộ cùng repository lên GitHub; GitHub `main` là bản lưu cloud để tra cứu lịch sử.
- Không lưu hoặc tra cứu lịch sử khối lệnh CtrlUi trong ChatGPT Library. Library không còn là nguồn lưu trữ, nguồn chuẩn hoặc nguồn fallback cho CTRL-11.
- Khi cần tìm lại lệnh, lỗi, bản sửa hoặc trạng thái một phiên, phải tra `ctrlui/artifacts/command-history/` trên cloud trước; không tìm Library thay thế.
- `ctrlui/Progress.md` chỉ giữ trạng thái hiện hành, kế hoạch tạm, việc hoàn tất/đang làm/tiếp theo và tham chiếu tới mã bản ghi; không sao chép nguyên văn toàn bộ lịch sử lệnh vào Progress.

#### 8.2. Quy tắc ghi bản ghi

- Trước khi gửi một khối lệnh cho Bosz, AI phải tạo nội dung bản ghi tương ứng trong `ctrlui/artifacts/command-history/` để Bosz có thể đồng bộ lên cloud cùng source.
- Mỗi bản ghi dùng tên duy nhất, ổn định theo mẫu `YYYYMMDD-HHMMSS-<SCOPE>-<NN>.md`; không ghi đè bản ghi cũ.
- Bản ghi tối thiểu gồm: mã phiên; thời điểm; mục tiêu; phạm vi được duyệt; baseline cloud (repository, branch, commit); file dự kiến chạm; backup/temp; nguyên văn khối lệnh; trạng thái `GENERATED`, `PASS`, `FAIL` hoặc `UNKNOWN`; và liên kết/tham chiếu bản sửa hoặc bản tiếp nối nếu có.
- Trạng thái ban đầu luôn là `GENERATED`. Chỉ chuyển thành `PASS` hoặc `FAIL` khi Bosz trả output thực thi đủ căn cứ. Nếu chưa có output hoặc output không kết luận được thì giữ `UNKNOWN`/`GENERATED`; không tự tuyên bố thành công.
- Khi sửa lệnh sau lỗi, tạo bản ghi mới và liên kết `supersedes`/`continues` tới bản ghi trước; không xóa hoặc viết lại lịch sử cũ.
- Bản ghi phải lưu nguyên văn lệnh đã gửi, không chỉ lưu mô tả hoặc hash. Hash chỉ là dữ liệu bổ trợ, không thay thế nội dung lệnh.

#### 8.3. Ranh giới quyền và đồng bộ

- AI chỉ đọc/GraphQL cloud để khảo sát và đối chiếu; không tự ghi, commit hoặc push GitHub.
- AI sinh khối lệnh tạo/cập nhật file cục bộ theo cấu trúc repository; Bosz chạy lệnh, kiểm tra kết quả và tự đồng bộ lên GitHub theo quyền kiểm soát của Bosz.
- Không tuyên bố bản ghi đã có trên cloud cho tới khi dữ liệu GitHub được làm mới và xác nhận có đường dẫn/file tương ứng.
- Nếu cloud chưa có bản ghi, báo rõ trạng thái `LOCAL ONLY` hoặc `NOT SYNCED`; không giả định local đã đồng bộ.

#### 8.4. Quy trình tra cứu và xử lý lỗi

1. Làm mới GitHub API: repository, branch/tree và `ctrlui/Progress.md`.
2. Tra `ctrlui/artifacts/command-history/` theo session ID, scope hoặc tên file.
3. Đọc nguyên văn bản ghi gần nhất và các bản ghi `supersedes`/`continues` liên quan.
4. Đối chiếu baseline cloud, source hiện hành và output runtime Bosz cung cấp.
5. Xác định điểm gãy, nguyên nhân và phạm vi sửa; tạo bản ghi mới cho khối lệnh sửa tiếp theo.

#### 8.5. Bất biến

- Không dùng Library làm bản sao dự phòng cho CTRL-11.
- Không ghi lịch sử lệnh vào `Progress.md` thay cho artifacts.
- Không sửa/xóa bản ghi lịch sử cũ để làm đẹp trạng thái; mọi lần sửa đều tạo bản ghi nối tiếp.
- Không đánh đồng file local với file đã tồn tại trên cloud.

### 9. Quy tắc neo tạm trong thời gian Library hết quota

#### 9.1. Nguồn neo tạm thời

- Trong thời gian ChatGPT Library hết quota hoặc không thể truy cập, bản mới nhất của `ctrlui/Sổ neo đặc tả.md` đã được xác nhận trên GitHub `main` là nguồn neo đặc tả tạm thời.
- AI phải làm mới GitHub API, repository, branch/tree, `ctrlui/Progress.md`, Sổ neo và Artifacts trước mỗi công việc CtrlUi.
- Bản Sổ neo cũ trong Project Files không được dùng để phủ nhận hoặc ghi đè nội dung mới hơn đã xác nhận trên Cloud.
- Quy tắc này chỉ thay đổi nguồn neo tạm thời; không thay đổi quyền Cloud read-only. AI không được ghi, commit hoặc push GitHub.
- Mọi thay đổi được thực hiện tại Local bằng khối lệnh để Bosz chạy và tự đồng bộ.
- Lịch sử khối lệnh tiếp tục tuân thủ CTRL-11 tại mục 8; không lưu hoặc tra cứu lịch sử trong Library.

#### 9.2. Khôi phục và hợp nhất nguồn

- Khi Library hoạt động trở lại, phải đọc bản Cloud Sổ neo mới nhất cùng Bộ 3 File Kiến Thức trong Project Files.
- Hợp nhất các quyết định và quy tắc đã phát sinh trong thời gian tạm vào bộ file nguồn chính thức; không bỏ mất nội dung mới hoặc thay thế mù quáng bằng bản cũ.
- Sau hợp nhất, đọc lại toàn bộ các file nguồn liên quan, đối chiếu Cloud, kiểm tra các điểm trùng/mâu thuẫn và xác nhận lại `Progress.md`.
- Chỉ kết thúc trạng thái neo tạm sau khi việc hợp nhất và đối chiếu được xác nhận bằng nội dung file thực tế.
- `Progress.md` ghi trạng thái và bước tiếp theo; không sao chép toàn bộ nội dung Sổ neo hoặc lịch sử lệnh.

#### 9.3. Bất biến

- Cloud là nguồn đọc/đối chiếu; Local là nơi thực hiện thay đổi.
- Không tuyên bố Cloud đã cập nhật trước khi GitHub API đọc lại xác nhận.
- Không dùng Library làm nguồn fallback cho lịch sử CTRL-11.
- Không coi tài liệu cũ là bằng chứng cho trạng thái Cloud hiện hành.


## Kiến trúc vật lý đã duyệt — 20261227-141500-ARCH-TREE-01

- Bosz đã duyệt cây thư mục/trách nhiệm vật lý tại `ctrlui/architecture/Architecture.md`.
- Kiến trúc tổng thể: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Cây thư mục không đồng nghĩa mỗi thư mục là một Gradle module.
- Cấu hình compatibility được chọn làm baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0 built-in, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, compileSdk 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Không tự thay AGP RC bằng stable hoặc thay version đã thử nghiệm nếu chưa có quyết định mới.
- Compatibility build đã PASS trên project tách biệt; chưa có on-device smoke test và chưa có full permission inventory.
- WorkManager không thuộc dependency mặc định; chỉ bổ sung nếu có yêu cầu nghiệp vụ nền bền vững được xác định.
- Online/Cloud/Sync/Networking vẫn ngoài phạm vi.
- Chưa tạo source scaffold hoặc Gradle configuration.
- Bước tiếp theo: thiết kế Gradle module graph, package/API boundaries, canonical models, provider contracts, orchestration lifecycle, persistence/migration và test architecture.
- Session: `20261227-141500-ARCH-TREE-01`.


<!-- CTRLUI-NAV-PRINCIPLES-20261227-142500-NAV-PRINCIPLES-01 -->
## Quyết định Navigation State và phục hồi Live — 20261227-142500-NAV-PRINCIPLES-01

- Trạng thái: APPROVED — 5 nguyên tắc nền tảng.
- Navigation State tách biệt Feature State; Navigation chỉ sở hữu trạng thái điều hướng, Feature sở hữu trạng thái nghiệp vụ của chính nó.
- Back Stack giữ khả năng quay lại Feature mà không tự xóa Feature State hoặc dữ liệu đã có.
- Activity recreation khôi phục trạng thái giao diện/điều hướng; không tạo mới hoặc khởi chạy lại Live Session chỉ vì Activity được tạo lại.
- Process Death không tự động tiếp tục hoặc phát lại hành động thực thi. Việc khôi phục trạng thái giao diện không chứng minh phiên thực thi còn hoạt động.
- Live Session chỉ được xem là có thể phục hồi sau khi xác minh trạng thái runtime; không suy ra trạng thái ACTIVE hoặc resumable chỉ từ Navigation State đã khôi phục.
- Phạm vi quyết định hiện tại chỉ khóa 5 nguyên tắc trên. Route schema, Back Stack representation, Saved State payload, Live Session state machine, persistence schema, transition guards và API cụ thể vẫn cần thiết kế/duyệt riêng.
- Không tạo Source scaffold, Gradle module, package hoặc build config từ quyết định này.
- Session: `20261227-142500-NAV-PRINCIPLES-01`.

## Quyết định chi tiết Navigation — 20261227-CTRLUI-SHELL-NAV-01

- Trạng thái: APPROVED — bốn quyết định chi tiết được Bosz duyệt.
- Back Stack và instance:
  - Mặc định một instance cho mỗi cặp Feature + work context.
  - Mở lại cùng Feature/context phải tái sử dụng instance hiện có, không nhân bản.
  - Chỉ tạo instance khác khi context độc lập khác nhau; mỗi instance có định danh ổn định riêng.
  - Back Stack chỉ điều khiển thứ tự điều hướng; pop không tự xóa Feature State hoặc dữ liệu.
- Phân tầng Feature State:
  - RAM: dữ liệu tạm thời, có thể mất khi process kết thúc.
  - Saved State: dữ liệu UI nhỏ, có thể tuần tự hóa, dùng khôi phục giao diện/điều hướng.
  - Database: dữ liệu nghiệp vụ cần tồn tại bền vững.
  - Feature sở hữu state nghiệp vụ; Navigation không sở hữu hoặc tự ý xóa state đó.
- Rời khỏi Live:
  - Navigation không tự quyết định dừng, pause hay tiếp tục phiên.
  - Live Manager quyết định theo loại phiên, trạng thái runtime và capability thực tế của adapter.
  - Không xem phiên là ACTIVE/resumable chỉ vì màn hình hoặc Navigation State được khôi phục.
- Nhấn Back khi Live đang thực thi:
  - Phải xác định trạng thái runtime thật trước khi quyết định.
  - Có thể giữ người dùng ở phiên đang chạy, pause nếu adapter hỗ trợ, hoặc chỉ kết thúc sau xác nhận tường minh.
  - Không hiển thị hoặc báo Pause thành công nếu adapter không hỗ trợ hoặc thao tác thất bại.
- Process Death không tự động phát lại hành động thực thi. Khôi phục Navigation/UI không đồng nghĩa khôi phục phiên Live.
- Mọi Feature vẫn chịu cổng nghiệm thu năm tiêu chí tại mục 2.2: Thông minh, Chính xác, Mượt, Nhanh, Chất lượng. Chỉ PASS khi cả năm đều đạt; không bù trừ giữa các tiêu chí.
- Phạm vi triển khai đợt đầu: App Shell + Navigation nền. Chưa triển khai nghiệp vụ Build/Flow/Template/Simulator/Live.
- Cách tổ chức build tạm thời: một Gradle module `:app`, giữ ranh giới package theo kiến trúc; đồ thị module cuối cùng tiếp tục được quyết định theo dependency thực tế của các lát cắt tiếp theo.
- Session: `20261227-CTRLUI-SHELL-NAV-01`.

