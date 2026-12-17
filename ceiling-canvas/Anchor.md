# Anchor — Ceiling Canvas

> Sổ kiến trúc và quyết định còn hiệu lực. Không dùng sổ này làm nhật ký phiên. Trạng thái công việc và bước kế tiếp nằm trong `Progress.md`.

## 1. Định danh và mục tiêu

- Dự án: Ceiling Canvas, ứng dụng Android native cá nhân, chạy local trên Xiaomi 15T Pro.
- Mục tiêu: trình thiết kế UI/UX trên canvas vô hạn; AI hiểu prompt tiếng Việt và đề xuất thao tác có cấu trúc.
- AI không trực tiếp sửa tài liệu. Mọi thay đổi phải đi qua bộ lệnh của ứng dụng, có xem trước, xác nhận, undo/redo và lưu lịch sử.
- Đầu ra dài hạn: `UIUX-ANCHOR.md` và `UIUX-ANCHOR.json`; JSON là dữ liệu máy đọc, Markdown là tài liệu độc lập. Token theo DTCG 2025.10.
- Ngoài phạm vi v0.1: cộng tác thời gian thực, tài khoản/đám mây, phát hành cửa hàng, plugin, iOS/web.

## 2. Workspace và quy tắc vận hành

- Git repository: `/data/data/com.termux/files/home/ten-reepo`.
- Source root: `/data/data/com.termux/files/home/ten-reepo/ceiling-canvas`.
- Ranh giới Git đã xác minh: Git root `/data/data/com.termux/files/home/ten-reepo`; Source root `/data/data/com.termux/files/home/ten-reepo/ceiling-canvas`; source prefix từ Git root là `ceiling-canvas/`.
- Khi gọi Git, dùng `git --no-pager -C "$GIT_ROOT" ...`; đường dẫn file tracked dùng đường dẫn tương đối từ Git root, không ép Git root trùng Source root.
- Hồ sơ: `~/None/active/ceiling-canvas/`.
- Backup: `~/None/backup/ceiling-canvas/<session>/`.
- Tmp/log: `~/None/tmp/ceiling-canvas/<session>/`.
- Cloud tham chiếu: `th3h3m0i-del/ten-reepo`, nhánh `main`, thư mục `ceiling-canvas/`.
- GitHub Cloud chỉ là nguồn đọc: AI được đọc notebook, source và lịch sử; không dùng thao tác ghi, không commit/push Cloud. Local Termux là nơi duy nhất được sửa, kể cả hai notebook. Người dùng tự đồng bộ Cloud/Local; không kiểm tra hoặc so sánh trạng thái đồng bộ.
- Trước mỗi lượt làm việc: đọc cả `Anchor.md` và `Progress.md` trên Cloud API trước khi suy luận hoặc sinh lệnh.
- Trước khi ghi Local: GUARD repo, nhánh, HEAD, trạng thái Git, blob baseline và backup đúng phạm vi. Không suy ra trạng thái máy từ ghi chép lịch sử.
- Người dùng chạy lệnh; AI không tự tuyên bố lệnh đã chạy thành công khi chưa có output thật.
- Chỉ sửa phạm vi được duyệt. Ghi nguyên tử, kiểm tra diff và dữ liệu bảo toàn.
- Không tự commit, push, reset, clean, stash, rollback hoặc xóa dữ liệu.
- FAIL dừng ngay; UNKNOWN không được tính PASS. Không tự chạy trạm tiếp theo sau lỗi.
- Không ghi SHA256 của chính hai notebook vào nội dung notebook.

## 3. Trạng thái source được xác nhận

- Cloud/Local baseline dùng cho lần chuẩn hóa: commit `4c8c743ca2636d6bf1b0e5be08eb4bf6bfcd7f5f`, nhánh `main`.
- Cloud Anchor blob trước chuẩn hóa: `bed57f600be5a2e8c78d6e5ede81811d2bb98f8f`.
- Cloud Progress blob trước chuẩn hóa: `984770629e691409a8c3dbc3fce4aa8e58245a73`.
- Khảo sát Local ngày 2026-12-17: repository root và source root đúng như trên; Git `main`, HEAD `4c8c743`; working tree sạch; 88 file tracked; 0 modified, 0 untracked; source khoảng 1.1 MB.
- Cấu trúc gồm 7 module: `app`, `model`, `commands`, `render`, `export-anchor`, `storage`, `ai`.
- Các số liệu trên là baseline tại lần khảo sát/chuẩn hóa, không thay thế GUARD của lần thao tác sau.

## 4. Quyết định sản phẩm và miền dữ liệu

- v0.1 có ba loại nút: `Frame`, `Rect`, `Text`; chưa có ảnh, auto layout hoặc component.
- Token là thực thể hạng nhất: màu và độ dài. Nút có thể tham chiếu token hoặc giữ giá trị trực tiếp.
- Đơn vị kích thước là dp dạng số thực.
- Frame định vị theo tọa độ canvas; nút con định vị theo tọa độ của frame cha.
- Mỗi lệnh có lệnh nghịch đảo. Nhật ký lệnh tuần tự hóa được và phát lại tất định.
- Thứ tự lộ trình lõi: M6 `model` → M7 `commands` → M8 `render`/canvas → M9 `storage` → M10 lớp AI → M11 `export-anchor`.
- Mọi thay đổi tài liệu đi qua `EditorState` và command; không sửa trực tiếp cây tài liệu từ UI hoặc AI.

## 5. Kiến trúc và bản đồ source

| Module | Trách nhiệm | Điểm vào / file quan trọng |
|---|---|---|
| `model` | Mô hình tài liệu bất biến, ID, hình học, màu, token, JSON | `Document.kt`, `DocumentJson.kt`, `Nodes.kt`, `Geometry.kt`, `Ids.kt`, `Tokens.kt` |
| `commands` | Lệnh, nghịch đảo, undo/redo, nhật ký, phát lại, codec lệnh | `Command.kt`, `Commands.kt`, `CommandJson.kt`, `EditorState.kt` |
| `render` | Viewport, danh sách vẽ, hit-test | `Viewport.kt`, `DrawList.kt`, `HitTest.kt` |
| `storage` | Room, kho dự án, mở/khôi phục, autosave, quản lý dự án | `CanvasDatabase.kt`, `RoomProjectStore.kt`, `ProjectRepository.kt`, `ProjectOpener.kt`, `AutosaveCoordinator.kt`, `ProjectManager.kt` |
| `app` | Activity, canvas UI, điều khiển, phiên dự án, hộp thoại dự án | `MainActivity.kt`, `CanvasScreen.kt`, `CanvasController.kt`, `ProjectSession.kt`, `ProjectsDialog.kt` |
| `ai` | Giao diện engine và tích hợp LiteRT-LM | `LlmEngine.kt`, `LiteRtLmEngine.kt`, `AiModule.kt` |
| `export-anchor` | Xuất gói neo UI/UX tất định | `ExportAnchorModule.kt` |

- Source tree tại khảo sát có 88 file tracked: `app` 12, `model` 13, `commands` 10, `render` 8, `export-anchor` 4, `storage` 25, `ai` 8; phần còn lại là cấu hình, Gradle và script.
- File build gốc: `settings.gradle.kts`, `build.gradle.kts`, `gradle.properties`, `gradle/libs.versions.toml`, `scripts/cc-build.sh`.
- Schema Room được quản lý tại `storage/schemas/dev.bosz.ceilingcanvas.storage.db.CanvasDatabase/1.json`.
- Debug-only tools nằm trong source set `src/debug`; không đưa công cụ thử nghiệm vào bản release.


### Hợp đồng source đã đọc trực tiếp trên Cloud main (chỉ đọc)

- `Document` là data class bất biến; schema tài liệu hiện là `1`, gồm `frames`, `tokens`, `nextSeq`.
- `Node` là sealed interface với ba kiểu `Frame`, `RectNode`, `TextNode`. Chỉ `Frame` được đặt ở gốc; nút con nằm trong `Frame.children`.
- `Rect` dùng dp. Khung gốc dùng tọa độ canvas; nút con dùng tọa độ tương đối với khung cha. `DrawList` cộng dồn offset để tạo tọa độ thế giới tuyệt đối; hiện chưa cắt xén theo biên Frame.
- ID được cấp theo `n{nextSeq}`. `NodeId` chỉ kiểm tra không rỗng; `Document.validate()` kiểm tra ID trùng, ID vượt `nextSeq` và tham chiếu token thiếu/sai loại.
- `DocumentJson` mã hóa tất định, token được xếp theo tên; decode kiểm schema, loại nút, màu và tham chiếu token.
- Token hiện có hai loại: màu và độ dài. Tên token theo biểu thức kiểm tra trong `Tokens.kt`; giá trị độ dài tính bằng dp.
- `Command` hiện có `CreateNode`, `MoveNode`, `ResizeNode`, `SetPaint`, `DeleteNode`. Mỗi lệnh trả tài liệu mới và lệnh nghịch đảo.
- `EditorState` bất biến, giữ undo/redo và log. `newId()` tăng `nextSeq`; việc cấp ID không tự thêm một sự kiện vào log.
- `CommandJson.SCHEMA_VERSION` hiện là `1`. Không tự thay đổi codec này trong MC-TEXT-ASCII-v1.
- `Viewport` dùng phép chiếu `screen = world * scale + offset`. `CanvasController` biến thao tác thành trạng thái mới; `ProjectSession` chuyển trạng thái qua `ProjectManager`.
- `ProjectRepository` lưu tài liệu gốc, log sự kiện và snapshot. Khi replay không đạt, có thể fallback snapshot và mất lịch sử undo/redo.
- `ProjectManager` điều phối mở/tạo/đổi tên/xóa dự án và flush dự án hiện tại trước khi chuyển. `ProjectSession` có nhánh chạy tài liệu mẫu trong bộ nhớ khi mở kho lỗi; nhánh này không đồng nghĩa dữ liệu đã được lưu.
- `LlmEngine` hiện công khai `load()` và `ask(prompt): Flow<String>`. Các file AI/module đã đọc không đủ chứng minh parser, validator, preview hoặc luồng nhập kịch bản MC đã được triển khai.
- Hợp đồng trên là kết quả đọc các file lõi, không thay thế MC-0 đầy đủ và không chứng minh trạng thái Local ngoài lần khảo sát runtime.

### Kiến trúc mục tiêu A/B và điểm hội tụ

> Đây là kiến trúc mục tiêu ở mức sản phẩm. Các khối Parser, Validator, Preview Engine, Context Exporter và bộ điều phối A/B chưa được xác nhận là đã triển khai trong source.

```text
CEILING CANVAS
Ứng dụng thiết kế UI/UX trên canvas vô hạn
│
├── A. ĐẦU VÀO TÍCH HỢP
│   ├── Người dùng nhập yêu cầu tự nhiên trong app
│   ├── App thu thập ngữ cảnh tài liệu và phạm vi được phép
│   ├── AI Engine tích hợp (LlmEngine / LiteRT-LM)
│   └── Tạo đề xuất có cấu trúc
│
├── B. ĐẦU VÀO THỦ CÔNG
│   ├── App xuất gói dữ liệu
│   │   ├── Prompt
│   │   ├── Context JSON
│   │   └── ASCII
│   ├── Người dùng tự sao chép sang AI bên ngoài
│   ├── AI bên ngoài tạo Scenario JSON có phiên bản
│   └── Người dùng nhập Scenario JSON vào app
│
└── ĐIỂM HỘI TỤ A + B
    └── Đề xuất có cấu trúc trung gian thống nhất
        │
        ├── Parser + Validator
        ├── Preview Engine
        │   └── Dựng preview trên EditorState bất biến
        ├── User Confirmation
        ├── Command Execution
        │   └── Chỉ dùng command hiện có
        ├── EditorState
        │   └── Trạng thái mới, undo/redo, command log
        ├── Storage
        │   └── Repository, event log, snapshot
        └── Canvas cập nhật
```

#### Hợp đồng đường A

- Đầu vào gồm yêu cầu tự nhiên, ngữ cảnh tài liệu hiện tại, phạm vi thao tác được người dùng cho phép và danh sách khả năng/quy tắc được phép.
- AI tích hợp tạo đề xuất có cấu trúc.
- Các trường ngữ cảnh, quyền và định dạng đề xuất cụ thể vẫn là nội dung phải khảo sát/thiết kế; không mặc định chúng đã là API hiện có.

#### Hợp đồng đường B

- App xuất Prompt, Context JSON và ASCII.
- Người dùng chuyển gói dữ liệu sang AI bên ngoài bằng thao tác thủ công.
- AI trả về một Scenario JSON có phiên bản, danh sách lời gọi `name/arguments` và quy tắc bí danh cho nút mới.
- Người dùng nhập kịch bản trở lại app.
- Không gọi AI bên ngoài qua mạng từ app; không MCP/server/transport/OAuth; không gửi ảnh hoặc ảnh chụp màn hình; không thực thi mã do AI sinh.

#### Quy tắc biểu diễn B

- ASCII mặc định 96 cột, tỷ lệ ô ngang:dọc 1:2.
- Ký tự trong lưới là ASCII; chú giải UTF-8 ánh xạ nhãn sang ID.
- ASCII chỉ hỗ trợ hình dung bố cục. Context JSON/Scenario JSON là dữ liệu cấu trúc; JSON là nguồn tọa độ chính xác.
- Phải khảo sát cách biểu diễn Frame, Rect, Text và quan hệ cha/con trước khi chốt giao thức.

#### Nguyên tắc hội tụ

- A và B chỉ khác cách tiếp nhận yêu cầu và tạo đề xuất.
- Cả hai phải chuyển thành cùng một định dạng đề xuất trung gian trước Parser/Validator.
- Cả hai dùng chung quy tắc quyền, giới hạn, kiểm tra, preview, xác nhận và thực thi.
- AI không sửa trực tiếp Document, không bỏ qua xác nhận và không ghi thẳng Storage.
- Chỉ áp dụng qua command hiện có sau khi người dùng xác nhận.
- Hủy, lỗi hoặc tài liệu đổi sau preview thì không áp dụng.

#### Cây module source hiện có

- `app/`: giao diện, CanvasController, ProjectSession.
- `model/`: Document, Nodes, IDs, Geometry, Tokens, JSON.
- `commands/`: Command, CommandJson, EditorState, undo/redo.
- `render/`: Viewport, DrawList, HitTest.
- `storage/`: Room, ProjectRepository, ProjectManager.
- `ai/`: LlmEngine, LiteRtLmEngine, AiModule.
- `export-anchor/`: ExportAnchorModule.

Cây module trên mô tả source đã có theo bản đồ hiện tại. Nó không chứng minh các thành phần Parser, Validator, Preview Engine, Context Exporter hoặc bộ điều phối A/B đã tồn tại.

## 6. Quyết định kỹ thuật và giới hạn đã biết

- Android `minSdk`/`targetSdk` 37; package `dev.bosz.ceilingcanvas`.
- AI engine chính đã tích hợp: LiteRT-LM; `LlmEngine` là ranh giới để thay backend. Không coi benchmark cũ là bảo đảm hiệu năng hiện tại.
- KSP: `ksp.incremental=false` do lỗi snapshot đã gặp với KSP 2.3.15. Chỉ xem xét lại khi phiên bản mới có bản vá tương ứng và được kiểm chứng.
- `cc-build.sh` là cổng build/test chuẩn của dự án. PASS cần báo cáo test mới; nếu Gradle bỏ qua test vì UP-TO-DATE và `TESTS_RUN=0`, kết quả là UNKNOWN.
- Source `scripts/cc-build.sh` hiện đặt mặc định `PROJ="$HOME/ceiling-canvas"`, trong khi Source root đã xác minh là `$HOME/ten-reepo/ceiling-canvas`. Khi cần build phải truyền `--project "$SOURCE_ROOT"`; chưa tự sửa script và không dùng mặc định cho tới khi được khảo sát/duyệt riêng. Script còn phụ thuộc `$HOME/android-build`.
- Với Room, không dùng `pm clear` hoặc gỡ cài đặt trong kiểm thử có nguy cơ xóa dữ liệu mô hình AI nằm trong `filesDir`.
- Dữ liệu dự án không đọc được phải được giữ nguyên; không tự ghi đè hoặc xóa để “sửa”.
- Khi kiểm crash Android, không dùng `logcat -c` trên toàn bộ buffer crash; phải phân biệt lỗi ứng dụng với lỗi phép đo.
- Khi kiểm UI, dùng `ui-auto`; kiểm tra cả tiến trình/cửa sổ tiêu điểm, không chỉ dựa vào một dòng log.

### Các kết quả hiệu năng AI đã đo (tham khảo, không phải cam kết)

- Gemma 4 E2B: CPU khoảng 77.9 ± 5.4 ký tự/giây; GPU khoảng 54.1 ± 1.3.
- GPU có lợi thế độ trễ gọi công cụ trong phép thử đã làm; CPU nhanh hơn khi sinh văn bản.
- Bộ ToolSuite cũ đạt tên công cụ đúng 11/12, tham số đúng 10/12 trên 14 prompt; còn lỗi về chiều rộng và thiếu lệnh thứ hai.
- Chưa xác minh vòng lặp công cụ trên tài liệu thật, ngữ cảnh dài, NPU MediaTek, AICore/Gemini Nano và nhiệt khi chạy dài.
- Các phép đo trên được thực hiện trong các phiên 2026-12-16; cần đo lại trong app thật trước khi chọn backend cho tính năng mới.

## 7. Lộ trình và quyết định đang có hiệu lực

### M6–M9: nền tảng đã hoàn thành

- M6 `model`: tài liệu bất biến, token, JSON tất định.
- M7 `commands`: lệnh tuyệt đối, nghịch đảo, undo/redo, nhật ký và phát lại.
- M8 `render`/canvas: vẽ, chọn, kéo, zoom, đo hiệu năng và công tắc build không debuggable.
- M9 `storage`: Room schema, kho dự án, lưu/khôi phục, quản lý dự án và sửa lỗi đóng autosave gây crash.
- Chi tiết lịch sử và bằng chứng gọn nằm trong `Progress.md`; không nhân bản nhật ký ở đây.

### MC-TEXT-ASCII-v1

- Đã được người dùng duyệt ngày 2026-12-16.
- Luồng: app xuất gói nhắc + ngữ cảnh JSON + ASCII; người dùng sao chép sang chat; AI trả về một kịch bản JSON; app kiểm tra, dựng preview, người dùng xác nhận rồi mới áp dụng.
- Không MCP thật, không server/transport/OAuth, không gọi AI qua mạng từ app, không gửi ảnh/chụp màn hình cho AI, không thực thi mã do AI sinh.
- ASCII mặc định 96 cột, tỷ lệ ô ngang:dọc 1:2; ký tự trong lưới là ASCII, chú giải giữ UTF-8 và ánh xạ nhãn sang ID. ASCII chỉ để nhìn bố cục; JSON là nguồn tọa độ chính xác.
- AI trả đúng một kịch bản JSON có phiên bản, danh sách lời gọi `name/arguments` và bí danh tham chiếu nút mới. Không tự sửa JSON, không chạy mã.
- Kiểm tra cú pháp, tham số, cha/con, ID, token và giới hạn trước khi dựng preview.
- Preview trên `EditorState` bất biến. Chỉ áp toàn bộ qua command hiện có sau xác nhận. Lỗi, hủy hoặc tài liệu thay đổi sau preview thì không áp.
- Không đổi `CommandJson` hoặc Room trong v1.

## 8. SHA256 source lõi

> Hash được tạo từ source Local ngay trong phiên chuẩn hóa. Đây không phải hash của notebook. Nếu source thay đổi, phải đo lại trước khi dùng bảng này làm baseline.

| File | SHA256 |
|---|---|
| `settings.gradle.kts` | `c6ca0304b267622ae761307b21bc316f649b80bba81ecd366c32b844242fc908` |
| `build.gradle.kts` | `188ed6f1f2085a0c280fd57a4d92c0ab4cd3298542c8e1c4cb03eb2b304ed6be` |
| `gradle.properties` | `41319fa26c4759de8bd519935d88a6436daaa11275aff62fbfcfdfc11af4921f` |
| `gradle/libs.versions.toml` | `7c97d160f45f745c4a8d09391bd3f5d4342327c132cbe3634a069fe6a2deb9d3` |
| `scripts/cc-build.sh` | `d83c46f141c8d39379d3e7688eb4d51fa8dfbe55f669b5640adbfe0e11066ab2` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Ids.kt` | `5ce0742665a7fea8a0fccb633134601a0debdeedef678f3b9d4c911c8e42ef34` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Geometry.kt` | `8ad47c199332b1d9179cabccd7f34e48e06d7a38d4801d6937532d2a80bc47c5` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Color.kt` | `b477533bbd565c1cd22f10a7a9992150261794138fb382b2c1e7f3ea2c79409a` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Tokens.kt` | `088d365009a7289165fe9a926ffeb3a417901beac0a7495a2d2352d5850e4d51` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Nodes.kt` | `9c2ac46dbbf2863b1ee84cef997a434c182b521751290f4de36b043dd66f6cf2` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Document.kt` | `4b849e51fa7f3c913cb57c1ae878721a636ed3c18f1dae921dc3576f8db9c308` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/DocumentJson.kt` | `836f818bc3ffd60f8645a9f2249f511be38a58b0095f8e0e68fdcb4d81977b58` |
| `commands/src/main/kotlin/dev/bosz/ceilingcanvas/commands/Command.kt` | `d352bc23f01f114166bc7b065991750369f82376ef163cecb9d6e265ad0d7671` |
| `commands/src/main/kotlin/dev/bosz/ceilingcanvas/commands/CommandJson.kt` | `15d06f97af0fdbaeb7be6313205e7ec44cd73b6a31a641b76c8175f8f18d90bf` |
| `commands/src/main/kotlin/dev/bosz/ceilingcanvas/commands/Commands.kt` | `d1908dc9c680b32a39886b10b88160deed5be4cea7d5709132d57c188fb2236f` |
| `commands/src/main/kotlin/dev/bosz/ceilingcanvas/commands/EditorState.kt` | `77f0bf9b4ab4643a7403af5e40d3c52908bbade14a05525517c64179d61da8cf` |
| `render/src/main/kotlin/dev/bosz/ceilingcanvas/render/DrawList.kt` | `481fcbd60eec1061108bc8a4b0d0b2a10b2ee850c3a1d6e4d4ab3caf3058f62e` |
| `render/src/main/kotlin/dev/bosz/ceilingcanvas/render/HitTest.kt` | `7fee22b949cb3c10b41f1b7c155b962800c9813b23a5737f87d9dbce37945fca` |
| `render/src/main/kotlin/dev/bosz/ceilingcanvas/render/Viewport.kt` | `8a20bbc705d5a974a1850ae91a57e4cf69d1e01c410945bf51be5df5697a2597` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/AutosaveCoordinator.kt` | `1f177c284567c599cc350270916fc90477ab00de773bf5b7b1eb968ea5bffde4` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/ProjectManager.kt` | `3ff7473299fc6b04da3dc1e9c271dbeabee88a7fa09e0f594363b0cd24dcd969` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/ProjectOpener.kt` | `4475c6e5116474d3e121de5450d5c0177e3ca7a8ebb71d0337b03963c4b48928` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/ProjectRepository.kt` | `026060254c0aac088c33e49dff3b4721811925711e6dfe6c5e9735319a487efe` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/ProjectStorage.kt` | `1455805f76a97896a6577f4a1c1d1a4ef600211208c384357a553d7897a55c43` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/CanvasDatabase.kt` | `477a8166e4419653595d6eb5988720d6af2e0f5254a69d2ef5e91bc598b9e4e6` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/RoomProjectStore.kt` | `dc46f574f944231d00593e54d014478d744f3d051add2a3a661ecef4d6e651c9` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/MainActivity.kt` | `74e44da5dd0167041a5db791c71d34081f493d4514bda9cfeb7fccb102aaf650` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/canvas/CanvasController.kt` | `18e69a39ec5b1c9e3d682fc792764ac2c46be6eb602142d1da37f128738a36d8` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/canvas/CanvasScreen.kt` | `146eb24855862e9be8ca2b674e7f2f27d180555835575e4fb74fde0b3d5b25ae` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/canvas/ProjectSession.kt` | `0269868bf1ff74b149ac3057f12bd1375a166abad3f929b790f9af7ef9e69752` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/canvas/ProjectsDialog.kt` | `f390ed95fb63b7ab58f9e688ee5014b22db335c86803abcdf1a5d4c84e9ae829` |
| `ai/src/main/kotlin/dev/bosz/ceilingcanvas/ai/AiModule.kt` | `f37a138949a90de461f4403375159469a6ee9f384fa6a7960164f43d556cd9d9` |
| `ai/src/main/kotlin/dev/bosz/ceilingcanvas/ai/LlmEngine.kt` | `3fa07a07f731061b3413baba6ac8aca9ada471293a54b8b5fefcf6bbdde2e723` |
| `ai/src/main/kotlin/dev/bosz/ceilingcanvas/ai/LiteRtLmEngine.kt` | `9b95c9d49d745fcc2a57d2c232da53779871ad5dd5fb6d604161f57d49db5678` |
| `export-anchor/src/main/kotlin/dev/bosz/ceilingcanvas/exportanchor/ExportAnchorModule.kt` | `af8c43c4a83572566175a7a588d26b4b10debadaab6994c030e27300538acdb8` |

## 9. Giới hạn của sổ

- Bản đồ SHA chỉ bao phủ các file lõi liệt kê ở mục 8, không phải checksum toàn bộ repository.
- Các SHA trong bảng là baseline Local của lần chuẩn hóa trước, không phải hash Local hiện tại. Lần đọc Cloud main không thay thế việc đo SHA256 trên Local; không dùng Git blob SHA của Cloud để ghi đè bảng này.
- Phiên bản thư viện chính xác phải đọc từ `gradle/libs.versions.toml`; không dùng các con số trong nhật ký cũ làm nguồn cấu hình.
- Trạng thái máy, APK đang cài, dữ liệu runtime và kết quả build phải khảo sát lại khi công việc cần đến chúng.
- Khi source đổi, cập nhật bản đồ module và SHA trong cùng lần ghi Progress có bằng chứng.


<!-- SESSION-RULE-CLOUD-LOCAL-BOUNDARY-20261217 -->

## Quy tắc vận hành Cloud/Local theo session 2026-12-17

### Ranh giới dữ liệu và trách nhiệm

- Cloud repository `th3h3m0i-del/ten-reepo`, thư mục `ceiling-canvas/`, nhánh `main`, là bàn dữ liệu realtime và nguồn sự thật để AI tra cứu, khảo sát, phân tích, lập bản đồ, sơ đồ và truy xuất source/tài liệu.
- Hai sổ Cloud là `ceiling-canvas/Anchor.md` và `ceiling-canvas/Progress.md`.
- Local Termux là bàn làm việc để AI sinh lệnh cho người dùng chạy nhằm khảo sát môi trường Local khi thật sự cần, hoặc thao tác chỉnh sửa source/dữ liệu theo phạm vi được duyệt.
- Người dùng tự đồng bộ Cloud và Local. Theo quy ước vận hành của session này, Cloud được xem là đồng bộ với Local. AI không cần kiểm tra, so sánh, xác nhận hay xử lý đồng bộ Cloud/Local; không tự fetch/pull/push để đồng bộ.
- Không dùng Local làm nguồn tra cứu thay thế cho dữ liệu đã có trên Cloud. Không khảo sát ngược Local những thông tin Cloud đã cung cấp đầy đủ.
- Chỉ khảo sát Local khi câu hỏi phụ thuộc trạng thái runtime, quyền, công cụ, thư viện, cấu hình, dữ liệu hoặc môi trường thực tế mà Cloud không thể chứng minh.
- Cloud là nguồn thông tin về dự án; dữ liệu Cloud không tự chứng minh trạng thái runtime trên thiết bị.

### Bắt buộc đọc sổ trước khi làm

- Trước mọi hoạt động liên quan dự án, gồm suy luận, phân tích, lập kế hoạch, sinh lệnh, sửa lỗi, fix hoặc debug, AI phải dùng GitHub API/connector đã liên kết để đọc mới nhất cả `Anchor.md` và `Progress.md` từ Cloud.
- Phải đọc hai sổ trước, sau đó mới tra cứu source Cloud và tài liệu liên quan theo đúng nút thắt.
- Không dùng trí nhớ, bản tóm tắt phiên cũ hoặc bản Local để thay thế việc đọc hai sổ Cloud mới nhất.
- Nếu không truy cập được một trong hai sổ, phải nói rõ và dừng phần công việc phụ thuộc nội dung sổ đó; không giả vờ đã đọc.

### Quy tắc GUARD + GIT động tại Local

- Không hardcode commit SHA, blob SHA, HEAD lịch sử, checksum hoặc trạng thái Git tạm thời vào điều kiện GUARD.
- Khi cần thao tác Local, đo động tại thời điểm chạy: Git root bằng `rev-parse --show-toplevel`, branch bằng `branch --show-current`, HEAD bằng `rev-parse HEAD`, trạng thái staged/unstaged/untracked/ignored bằng `status --porcelain=v2`, và hash file bằng công cụ đo trực tiếp.
- Dùng `git --no-pager -C "$GIT_ROOT" ...`; đường dẫn Git là tương đối từ Git root.
- HEAD và trạng thái Git đo được tại đầu phiên là baseline của chính lần chạy đó. Đối chiếu sau thao tác với baseline để phát hiện thay đổi ngoài phạm vi.
- Không yêu cầu working tree phải sạch một cách máy móc. Phải phân loại và bảo toàn thay đổi có sẵn; không ghi đè dữ liệu người dùng.
- Không so sánh HEAD Local với HEAD Cloud, không dùng `git ls-remote` để xác nhận đồng bộ, không fetch/pull/push chỉ nhằm GUARD.
- Nếu Git không hoạt động, chỉ dùng phương án dự phòng dựa trên realpath, metadata và SHA256 khi đủ khả năng bảo toàn. Nếu không bảo toàn được thì dừng trước EXECUTE.
- HEAD động chỉ xác định trạng thái Git tại thời điểm chạy; không thay thế kiểm tra nội dung file, trạng thái dữ liệu ngoài Git hoặc quyền truy cập thực tế.

### Quy trình thao tác Local

1. SETUP: đo môi trường và công cụ cần thiết; xác minh realpath, quyền; tạo thư mục session, log, tmp.
2. GUARD + GIT: xác minh repo/branch/HEAD động; phân loại thay đổi Git và dữ liệu ngoài Git; lập baseline; backup tối thiểu đúng phạm vi.
3. EXECUTE: đo lại điều kiện ngay trước thao tác; chỉ sửa đúng phạm vi đã được duyệt; ưu tiên ghi nguyên tử và không mở rộng phạm vi.
4. VERIFY + GIT: kiểm tra nội dung, cú pháp, chức năng; so sánh với baseline; xác minh file thay đổi, dữ liệu bảo toàn và trạng thái Git.
5. REPORT: báo PASS/FAIL/UNKNOWN từng trạm; nêu file đã chạm, hash, diff, backup và bằng chứng kiểm tra.

- PASS mới được đi tiếp. FAIL dừng ngay. UNKNOWN không được xem là PASS.
- Khi lỗi, giữ nguyên hiện trạng; không rollback, không tự sửa tiếp và không chạy trạm sau.
- Không tự commit, push, reset, clean, stash hoặc xóa dữ liệu nếu chưa có yêu cầu riêng.
- Người dùng chạy lệnh; AI chỉ kết luận thành công khi có output thật.

<!-- END SESSION-RULE-CLOUD-LOCAL-BOUNDARY-20261217 -->


<!-- MC-1B2-DECISION-20261217 -->
## 9. Quyết định triển khai MC-1b

- MC-1a đã PASS theo hợp đồng `artifacts/MC-1a-contract.md`, trạng thái trong hợp đồng là `Đã chốt`.
- MC-1b.2 chỉ gồm Proposal Model, Scenario Parser và kiểm thử tương ứng.
- Proposal là mô hình trung gian có kiểu, độc lập với Scenario JSON và Command JSON.
- Scenario Parser chuyển `StrictJsonValue` thành `ProposalV1`; từ chối sai cấu trúc, thiếu trường, trường lạ, sai kiểu, sai phiên bản và số không hợp lệ.
- Parser dùng lại `StrictJson`; không viết parser JSON thứ hai và không sửa `StrictJson.kt` nếu chưa có bằng chứng lỗi.
- Giữ nguyên lexeme số trong bước đọc; chuyển kiểu có kiểm soát, không chấp nhận giá trị không hữu hạn hoặc tràn kiểu.
- Alias, ID, quan hệ cha/con, token và mô phỏng trạng thái thuộc Validator MC-1b.3; không nhét logic mô phỏng vào Parser.
- Không thêm thư viện hoặc thay đổi Gradle trong MC-1b.2.
- Không sửa `CommandJson`, Room, Storage, UI, Preview hoặc source ngoài module `proposal`.
- MC-1b.3 phải kiểm tra trạng thái tài liệu tạm sau từng thao tác và `Document.validate()`; không sửa tài liệu gốc.
- Source Cloud đã đối chiếu: `proposal/StrictJson.kt`, `proposal/StrictJsonTest.kt`, `proposal/build.gradle.kts`, `model/Document.kt`, `Nodes.kt`, `Geometry.kt`, `Ids.kt`, `Tokens.kt`, `commands/Commands.kt`, `EditorState.kt`.
<!-- MC-1B2-DECISION-20261217 -->
