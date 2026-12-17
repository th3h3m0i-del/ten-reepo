# Progress — Ceiling Canvas

> Sổ điều phối công việc. Chỉ ghi trạng thái hiện hành, mốc đã hoàn tất, bằng chứng quan trọng và bước kế tiếp. Quyết định kiến trúc nằm trong `Anchor.md`.

## 1. Trạng thái hiện hành

- Ngày cập nhật: 2026-12-17.
- Repository: `~/ten-reepo`, nhánh `main`.
- Source root: `~/ten-reepo/ceiling-canvas`.
- HEAD Local tại lần GUARD cập nhật sổ (notebook-update_20261217_091135_2hlsvU): `962e67ece516cee2515eddd04cf3df907a9d5929`; nhánh `main`; upstream `origin/main`.
- Git tại lần GUARD: 88 file tracked; 0 staged; 0 unstaged; 0 untracked; 0 ignored. Untracked/ignored được giữ nguyên, không dọn.
- Source: 7 module, khoảng 1.1 MB.
- Mốc sản phẩm gần nhất đã hoàn tất: M9d.
- Hướng công việc đang ưu tiên: MC-TEXT-ASCII-v1.
- Source chưa được sửa trong công việc chuẩn hóa notebook này.

## 2. Mốc đã hoàn tất

| Mốc | Kết quả được ghi nhận |
|---|---|
| M0–M3 | Dựng khung 7 module, build/test/smoke, tích hợp LiteRT-LM |
| M4–M5 | Bộ đo AI và ToolSuite; đã có dữ liệu CPU/GPU và lỗi gọi công cụ cần khắc phục bằng kiểm tra |
| M6 | `model`: tài liệu bất biến, ID, hình học, màu/token, JSON tất định |
| M7 | `commands`: 5 lệnh đầu, nghịch đảo, undo/redo, nhật ký và phát lại |
| M8 | `render` và canvas UI; kiểm tra tương tác, đo hiệu năng, công tắc `ccDebuggable` |
| M9a | Codec JSON cho nút/màu và nhật ký lệnh |
| M9b-1 | Room schema v1, kho dự án và repository |
| M9b-2 | Kiểm tra Room thật trên thiết bị: write 25/25, verify 9/9 hai lần, cleanup 2/2; dữ liệu còn nguyên qua cài đè |
| M9c | Nối lưu trữ vào app; lưu, khôi phục và giữ lịch sử undo/redo qua mở lại, xoay màn hình và kill |
| M9d | Quản lý dự án: mở, tạo, đổi tên, xóa, chuyển dự án; sửa crash khi đóng autosave |

### Bằng chứng kiểm chứng gần nhất của M9d

- Các commit mốc: `8722a2e` (M9d-1), `a6d4265` (M9d-1b), `a97a6af` (M9d-2).
- Test: `TESTS_RUN=116`, `TESTS_FAILED=0`, không có lỗi KSP trong lần kiểm được ghi.
- Kiểm trên thiết bị bằng `ui-auto`: tạo/chuyển/đổi tên/xóa dự án; cài đè khi app mở; kiểm tra dữ liệu và tiến trình; không crash trong lượt xác minh cuối.
- Nguyên nhân crash đã sửa: `AutosaveCoordinator.close()` đóng channel khi worker còn chờ nhận; thứ tự sửa là hủy scope trước, đóng channel sau, worker xử lý `ClosedReceiveChannelException`.
- Nghi vấn còn mở: cold start trung vị M9d khoảng 496 ms so với M8c khoảng 360 ms; chưa xác định nguyên nhân. Ba test hồi quy mới chưa được chứng minh đỏ trên mã cũ.
- Chi tiết thiết kế, commit và log thiết bị nằm trong Anchor lịch sử cũ; không dùng số liệu này để khẳng định trạng thái APK hiện tại.

## 3. Công việc hiện tại: MC-0 (chỉ đọc)
### Phạm vi kiến trúc A/B trong MC-0

MC-0 phải khảo sát hợp đồng của kiến trúc tổng thể, không chỉ riêng luồng B. Đây vẫn là công việc chỉ đọc; không triển khai trong MC-0.

- Lập bản đồ hai đường vào:
  - A: yêu cầu tự nhiên trong app → ngữ cảnh/quyền → AI Engine tích hợp → đề xuất có cấu trúc.
  - B: Prompt + Context JSON + ASCII → người dùng chuyển thủ công sang AI ngoài → Scenario JSON → nhập lại app.
- Xác định định dạng đề xuất trung gian chung mà A và B phải tạo ra trước pipeline.
- Xác định ranh giới và trách nhiệm của Parser, Validator, Preview Engine, xác nhận người dùng, Command Execution, EditorState và Storage.
- Xác minh hợp đồng Context JSON; cách biểu diễn Frame/Rect/Text, tọa độ và quan hệ cha/con trong ASCII; phiên bản Scenario JSON và bí danh ID.
- Xác minh giới hạn quyền, giới hạn số lượng/tham số và quy tắc kiểm tra phải giống nhau giữa A và B.
- Xác minh xử lý chuỗi nhiều lệnh, lỗi giữa chuỗi, tính nguyên tử và cách phát hiện tài liệu đã đổi sau preview.
- Đề xuất file/test cho MC-1 nhưng không sửa source, không build và không đổi CommandJson hoặc Room trong MC-0.

Đầu ra MC-0 phải có cây kiến trúc tổng thể, sơ đồ luồng A/B và điểm hội tụ, bảng hợp đồng source thật, các trường hợp từ chối an toàn, danh sách file/test MC-1 và trạng thái PASS/FAIL/UNKNOWN cho từng hợp đồng. Phân biệt rõ source đã xác minh với kiến trúc mục tiêu và phần còn UNKNOWN.


MC-TEXT-ASCII-v1 đã được duyệt về thiết kế, nhưng chưa bắt đầu triển khai. Bước kế tiếp là khảo sát hợp đồng source, không sửa mã.

### Các điểm phải xác minh

1. `model/DocumentJson.kt`: codec tài liệu, cấu trúc JSON, quy tắc encode/decode.
2. `model/Ids.kt`, `Nodes.kt`, `Document.kt`: định dạng ID, loại nút, quan hệ cha/con, điều kiện hợp lệ của tài liệu.
3. `model/Geometry.kt`, `render/Viewport.kt`, `DrawList.kt`, `HitTest.kt`: tọa độ frame/con, hình học tuyệt đối và cách tái sử dụng.
4. `model/Tokens.kt`, `Color.kt`: token màu/kích thước, tham chiếu token và giá trị trực tiếp.
5. `commands/CommandJson.kt`, `Commands.kt`, `Command.kt`, `EditorState.kt`: codec lệnh, tham số, nghịch đảo, undo/redo, phát lại và khả năng dựng preview trên trạng thái bất biến.
6. `app/CanvasController.kt`, `CanvasScreen.kt`, `ProjectSession.kt`: điểm nạp văn bản, chọn phạm vi ngữ cảnh, tạo preview và xác nhận áp dụng.

### Đầu ra bắt buộc của MC-0

- Bảng hợp đồng thật: kiểu dữ liệu, trường JSON, API công khai, điều kiện hợp lệ.
- Bản đồ luồng: văn bản → parser/validator → preview bất biến → xác nhận → command → lưu.
- Các trường hợp từ chối an toàn: JSON sai, tham số ngoài giới hạn, ID trùng/không hợp lệ, cha/con sai, token không tồn tại, tài liệu đổi sau preview.
- Danh sách file dự kiến cho MC-1 và test cần có.
- Kết luận PASS/FAIL/UNKNOWN cho từng hợp đồng; thiếu bằng chứng thì khảo sát tiếp, không đoán.

Sau MC-0: chỉ đề xuất MC-1 và chờ duyệt riêng. Không tự chuyển sang thực thi.

## 4. Ràng buộc khi triển khai MC

- Một phản hồi AI chỉ chứa một kịch bản JSON có phiên bản.
- Không thực thi mã do AI sinh; không tự sửa JSON sai; không tự áp thay đổi.
- Kiểm tra cú pháp, schema, tên công cụ, tham số, giới hạn, ID, token và quan hệ cha/con trước preview.
- Preview dùng trạng thái bất biến; chỉ áp qua command hiện có sau xác nhận.
- Nếu hủy, lỗi, hoặc tài liệu thay đổi sau preview: không áp.
- Không đổi `CommandJson` hoặc Room trong MC-TEXT-ASCII-v1.
- Không thêm MCP, server, OAuth, mạng AI, gửi ảnh hoặc ảnh chụp màn hình.
- Build chỉ là cổng kiểm chứng của mốc đã duyệt; không build trong MC-0.

## 5. Rủi ro / UNKNOWN còn mở

- Hiệu năng và độ chính xác AI trên tài liệu thật, vòng lặp công cụ và ngữ cảnh dài chưa được xác minh.
- NPU MediaTek và AICore/Gemini Nano chưa được kiểm chứng.
- Nhiệt khi suy luận dài chưa được đo đáng tin cậy.
- Nguyên nhân cold start M9d cao hơn M8c chưa rõ.
- Kịch bản lỗi snapshot KSP gốc chưa tái hiện ổn định; giữ `ksp.incremental=false` cho đến khi có bằng chứng mới.
- Không dùng trạng thái APK, database, mô hình AI hoặc dữ liệu thiết bị từ nhật ký lịch sử như trạng thái hiện tại.

## 6. Quy trình và điểm dừng

- Mỗi lượt: đọc hai notebook Cloud trước; sau đó xác định đúng câu hỏi và bằng chứng cần có.
- Khảo sát Local chỉ đọc trước khi đề xuất thay đổi source.
- Trước khi sửa: trình nguyên nhân đã xác minh, phạm vi file, cách bảo toàn, cách kiểm tra và hành vi sau sửa; chờ duyệt.
- Sau duyệt: SETUP → GUARD + backup → EXECUTE → VERIFY + đối chiếu baseline → REPORT.
- FAIL dừng ngay, giữ hiện trạng, không rollback hoặc chạy trạm sau. UNKNOWN không phải PASS.
- Không commit/push/reset/clean/stash/xóa nếu chưa có yêu cầu riêng.
- Hai notebook không lưu nhật ký phiên dài; bằng chứng chi tiết để trong `~/None/active/ceiling-canvas/artifacts/` và dẫn đường dẫn từ đây khi cần.

## 7. Kết quả đọc source Cloud (read-only)

- Phiên đọc: `notebook-update_20261217_091135_2hlsvU`; repository `th3h3m0i-del/ten-reepo`, ref `main`.
- File đã đọc: `model/Document.kt`, `Nodes.kt`, `DocumentJson.kt`, `Ids.kt`, `Geometry.kt`, `Tokens.kt`; `commands/Command.kt`, `Commands.kt`, `EditorState.kt`, `CommandJson.kt`; `render/Viewport.kt`, `DrawList.kt`, `HitTest.kt`; `app/CanvasController.kt`, `CanvasScreen.kt`, `ProjectSession.kt`; `storage/ProjectRepository.kt`, `ProjectManager.kt`; `ai/LlmEngine.kt`, `AiModule.kt`; `export-anchor/ExportAnchorModule.kt`; `settings.gradle.kts`, `build.gradle.kts`, `gradle/libs.versions.toml`, `scripts/cc-build.sh`.
- Đã xác nhận các hợp đồng Document/Node/Token/Command/EditorState/Render/Storage được ghi trong Anchor.
- `Document` schema và `CommandJson` schema hiện đều là 1. Không đổi schema, codec lệnh hoặc Room trong phạm vi MC-TEXT-ASCII-v1.
- `cc-build.sh` có đường dẫn project mặc định lệch Source root; cần truyền `--project` rõ ràng khi build. Chưa chạy build/test trong phiên cập nhật sổ.
- Việc đọc trên Cloud chỉ phục vụ hiểu source; không thực hiện ghi Cloud hoặc kiểm tra/so sánh trạng thái đồng bộ Cloud/Local.
- MC-0 vẫn là công việc khảo sát hợp đồng đầy đủ; phần đọc source này chưa tự động đánh dấu MC-0 hoàn tất.
- Source ứng dụng không được sửa trong phiên này.

## 8. Lộ trình MC-1a → MC-1f

> Lộ trình triển khai MC-TEXT-ASCII-v1. Các mốc được thực hiện tuần tự; mỗi mốc phải có hợp đồng, kiểm thử và bằng chứng riêng. Không tự động chuyển mốc khi điều kiện trước chưa PASS.

| Mốc | Phạm vi | Đầu ra / điều kiện hoàn tất |
|---|---|---|
| MC-1a | Thiết kế hợp đồng chung A/B: Proposal trung gian, Context JSON, ASCII, Scenario JSON có phiên bản, bí danh ID, giới hạn và quy tắc từ chối | Schema, ví dụ hợp lệ/không hợp lệ, quy tắc tương thích và quyết định kỹ thuật được chốt |
| MC-1b | Parser + Validator cho Scenario và Proposal | Parse tất định; kiểm tra schema, tên lệnh, tham số, giới hạn, token, ID, bí danh và quan hệ cha/con; từ chối an toàn |
| MC-1c | Preview bất biến và phát hiện stale state | Dựng trạng thái dự kiến mà không sửa tài liệu gốc; phát hiện tài liệu đổi sau preview; hủy/lỗi/stale thì không áp |
| MC-1d | Xác nhận người dùng và thực thi nhóm lệnh | Chỉ dùng command hiện có; cấp ID nội bộ; áp toàn bộ hoặc không áp; giữ undo/redo và lịch sử đúng hợp đồng |
| MC-1e | Context Exporter và ASCII Renderer | Xuất Context JSON và ASCII theo quy tắc đã chốt; JSON giữ tọa độ chính xác, ASCII phục vụ hình dung |
| MC-1f | Tích hợp giao diện nhập/xuất và kiểm thử đầu cuối | Hoàn thành luồng B từ xuất gói đến nhập, preview, xác nhận và lưu; giữ ranh giới để A dùng chung Proposal sau này |

### Thứ tự và ranh giới

1. MC-1a chỉ thiết kế hợp đồng, chưa sửa source.
2. MC-1b đến MC-1f chỉ bắt đầu sau khi hợp đồng MC-1a được chốt và mốc trước PASS.
3. Không thay đổi CommandJson hoặc Room trong MC-TEXT-ASCII-v1.
4. Không thêm MCP, server, transport, OAuth hoặc gọi AI ngoài qua mạng từ app.
5. Không gửi ảnh/ảnh chụp màn hình; không thực thi mã do AI sinh.
6. A và B phải dùng chung Proposal, Validator, Preview, quyền, giới hạn, xác nhận và cơ chế thực thi.
7. Không áp dụng khi người dùng hủy, có lỗi, hoặc tài liệu đã thay đổi sau preview.

### Trạng thái khởi động

- MC-1a: đang khởi động ở pha thiết kế hợp đồng; chưa có schema được chốt.
- MC-1b: chưa bắt đầu.
- MC-1c: chưa bắt đầu.
- MC-1d: chưa bắt đầu.
- MC-1e: chưa bắt đầu.
- MC-1f: chưa bắt đầu.
- MC-0: giữ nguyên trạng thái ghi nhận hiện tại cho đến khi đối chiếu đủ đầu ra và bằng chứng hoàn tất; không tự đánh dấu PASS chỉ vì bắt đầu thiết kế MC-1a.
