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
- Hồ sơ sống: `~/ten-reepo/ceiling-canvas/`.
- Anchor.md: `~/ten-reepo/ceiling-canvas/Anchor.md`.
- Progress.md: `~/ten-reepo/ceiling-canvas/Progress.md`.
- Artifacts: `~/ten-reepo/ceiling-canvas/artifacts/`.
- Khi gọi Git, dùng `git --no-pager -C "$GIT_ROOT" ...`; đường dẫn file tracked dùng đường dẫn tương đối từ Git root, không ép Git root trùng Source root.
- Backup: `~/None/backup/ceiling-canvas/<session>/`.
- Tmp/log: `~/None/tmp/ceiling-canvas/<session>/`.
- Cloud tham chiếu: `th3h3m0i-del/ten-reepo`, source prefix `ceiling-canvas/`; branch/ref được xác định động từ Git config và GitHub API tại từng lượt.
- GitHub Cloud chỉ đọc; Local Termux là nơi thực thi thay đổi, kể cả notebook. Trước EXECUTE bắt buộc xác minh Local HEAD bằng Cloud HEAD qua remote/upstream động; không tự đồng bộ hoặc thay đổi Git.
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
- Cấu trúc Cloud hiện hành gồm 8 module: `app`, `model`, `commands`, `render`, `export-anchor`, `storage`, `ai`, `proposal`.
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
| `proposal` | Proposal trung gian có kiểu và Scenario JSON parser | `Proposal.kt`, `ScenarioParser.kt`, `StrictJson.kt` |

- Số file tracked hiện hành được đo tại phiên cập nhật: 96. Đây là số liệu runtime, không phải baseline lịch sử.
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

> Đây là kiến trúc mục tiêu ở mức sản phẩm. Proposal Model, StrictJson và Scenario Parser đã có trong module `proposal`. Validator, Preview Engine, Context Exporter và bộ điều phối A/B chưa được xác nhận triển khai trong source hiện hành.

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
- `proposal/`: Proposal Model, StrictJson, ScenarioParser.

Cây module trên mô tả source đã có theo bản đồ hiện tại. Proposal Model, StrictJson và Scenario Parser đã tồn tại trong module `proposal`. Validator, Preview Engine, Context Exporter và bộ điều phối A/B chưa được xác nhận triển khai trong source hiện hành.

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

## Quy tắc vận hành Cloud/Local hiện hành

### Ranh giới và nguồn sự thật
- GitHub Cloud repository `th3h3m0i-del/ten-reepo` là nguồn đọc để khảo sát notebook, source, lịch sử, kiến trúc và dependency.
- Local Termux là nơi duy nhất thực thi thay đổi. AI chỉ sinh lệnh; người dùng chạy và cung cấp output.
- Cloud chỉ đọc; không ghi, commit hoặc push Cloud. Không tự fetch, pull, checkout, merge hoặc rebase.
- Cloud source không chứng minh runtime Local. Chỉ kết luận trạng thái thiết bị theo output Local.
- Không khảo sát Local lại nội dung Cloud đã có đủ. Chỉ khảo sát runtime, môi trường, quyền, công cụ, dependency và GUARD khi cần.

### Đọc notebook bắt buộc
- Trước mọi công việc dự án, kể cả phân tích, debug, đề xuất và sinh lệnh, phải đọc mới nhất cả `Anchor.md` và `Progress.md` qua GitHub API.
- Thiếu API hoặc thiếu một notebook: UNKNOWN; không dùng trí nhớ hay hội thoại thay thế.

### GUARD Git động bắt buộc
- Đo Git root, branch, Local HEAD, upstream, remote URL và merge ref từ Git config tại thời điểm chạy.
- Lấy Cloud HEAD bằng `git ls-remote` trên remote/ref vừa xác định; không hardcode branch hoặc SHA.
- Local HEAD phải bằng Cloud HEAD. Không xác định được remote/upstream, lỗi mạng/API, ref không tồn tại hoặc HEAD khác nhau: dừng trước EXECUTE.
- Đo riêng staged, unstaged, untracked, ignored và conflict. HEAD bằng nhau không chứng minh working tree sạch.
- Đo realpath, hash, nội dung và dữ liệu ngoài Git liên quan; lưu baseline runtime và backup trước khi ghi.
- Không tự đồng bộ hoặc thay đổi trạng thái Git để vượt GUARD.

### Quy trình Local
1. SETUP: đo môi trường, công cụ, quyền, realpath; tạo session, log và tmp.
2. GUARD + GIT: xác minh Cloud/Local HEAD, status, file liên quan; phân loại và backup dữ liệu cần bảo toàn.
3. EXECUTE: đo lại điều kiện ngay trước ghi; chỉ sửa phạm vi đã duyệt; ghi file tạm cùng filesystem rồi rename; không dùng symlink.
4. VERIFY + GIT: kiểm tra nội dung, hash, cú pháp, test/build nếu thuộc phạm vi; so sánh baseline và Git diff/status.
5. REPORT: báo từng trạm, session, file chạm, backup, hash, diff, trạng thái và bằng chứng.

- PASS mới được kết luận hoàn tất; UNKNOWN không phải PASS.
- Lỗi ở trạm nào dừng tại trạm đó; giữ hiện trạng và bằng chứng. Không rollback, tự sửa hoặc bỏ qua lỗi.
- Không tự commit, push, fetch, pull, reset, clean, stash, xóa dữ liệu hoặc đồng bộ.
- Backup tại `~/None/backup/ceiling-canvas/<session>/`.
- Tmp/log tại `~/None/tmp/ceiling-canvas/<session>/`.
- Không dùng `/tmp`, `~/tmp`; không tự cài công cụ hoặc mở rộng phạm vi.
- Không ghi SHA256 của chính hai notebook vào nội dung notebook.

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


## 10. Source Cloud hiện hành — MC-1b.2

- Phiên đối chiếu: `20261218T023217Z-notebook-sync-31376`.
- Cloud repository: `th3h3m0i-del/ten-reepo`.
- Cloud ref đã GUARD: `refs/heads/main`.
- Source commit được đối chiếu tại phiên này: `a807fa13c11a0573b7146fcb84d6de09f6d715f3`.
- Cấu trúc hiện hành có 8 module; số file tracked đo động: 96.
- Số file theo module tại lần cập nhật:

| Module | File tracked |
|---|---:|
| `app` | 12 |
| `model` | 13 |
| `commands` | 10 |
| `render` | 8 |
| `storage` | 25 |
| `ai` | 8 |
| `export-anchor` | 4 |
| `proposal` | 7 |

### Proposal module

- Module Gradle: `:proposal`, đã được include trong `settings.gradle.kts`.
- Namespace: `dev.bosz.ceilingcanvas.proposal`.
- Phụ thuộc: `:model`, `:commands`; test dùng JUnit.
- Không thêm thư viện ngoài trong phạm vi MC-1b.2.

### Thành phần source đã xác minh

- `Proposal.kt`: định nghĩa `ProposalV1`, `ProposalBase`, `NodeRef`, `ProposedNode` và năm loại operation: Create, Move, Resize, Paint, Delete.
- `StrictJson.kt`: parser JSON nghiêm ngặt, giữ lexeme số, giới hạn Scenario 256 KiB và độ sâu lồng tối đa 64.
- `ScenarioParser.kt`: chuyển Scenario JSON v1 thành `ProposalV1`; kiểm tra schema, version, trường đóng, kiểu, operation, NodeRef và chuyển đổi số hữu hạn.
- Test source: `ProposalTest.kt`, `ScenarioParserTest.kt`, `StrictJsonTest.kt`.

### Ranh giới trách nhiệm

- Parser chỉ kiểm tra cú pháp, cấu trúc, trường, kiểu và chuyển đổi số.
- Parser không xác nhận ID có tồn tại trong Context, alias có hợp lệ, quan hệ cha/con, token tồn tại hoặc trạng thái tài liệu sau từng thao tác.
- Các trách nhiệm trên thuộc Validator MC-1b.3.
- Không đồng nhất Scenario JSON với Proposal nội bộ hoặc `CommandJson`.
- Không sửa `CommandJson`, Room, Storage, UI hoặc Preview trong MC-1b.2.

### Trạng thái kiến trúc

- MC-0: PASS theo hồ sơ.
- MC-1a: PASS; hợp đồng nằm tại `artifacts/MC-1a-contract.md`.
- MC-1b.2: source Proposal Model + Scenario Parser + test đã tồn tại trên Cloud.
- MC-1b.3: Validator là phần tiếp theo, chưa xác nhận có implementation.
- MC-1c đến MC-1f: chưa xác nhận triển khai.
- Kiến trúc A/B vẫn hội tụ qua Proposal, Validator, Preview, xác nhận và Command Execution dùng chung.

> Mục này cập nhật bản đồ source hiện hành và thay thế các mô tả cũ cho rằng Proposal/Parser chưa tồn tại. Không thay đổi hợp đồng sản phẩm đã chốt.

<!-- MC-1B3-AND-MC1C-ARCH-20261218 -->
## 9. Trạng thái kiến trúc MC-1b và ranh giới MC-1c

- `proposal/Proposal.kt`, `ScenarioParser.kt`, `StrictJson.kt` và `ProposalValidator.kt` hiện tạo thành lớp Proposal/Parser/Validator trong module `proposal`.
- `ProposalValidator.validate(projectId, currentState, proposal)` mô phỏng trên `EditorState` tạm; chỉ trả `ValidationResult.Validated` khi toàn bộ operation hợp lệ. Kết quả chứa `projectId`, `baseState`, `candidateState`, `commands`, `aliases`.
- Validator không cập nhật `ProjectSession`, UI hoặc Storage. Không đổi `CommandJson` và Room trong MC-TEXT-ASCII-v1.
- MC-1c thuộc module `proposal`: tạo Preview từ kết quả Validated; giữ projectId, base EditorState và candidate EditorState; không công bố candidate vào phiên dự án.
- Stale-state phải so `projectId` và toàn bộ `EditorState`, gồm `document`, `undoStack`, `redoStack`, `log`. `EditorState` là data class nên phép bằng cấu trúc bao phủ bốn trường này.
- Kotlin `List`/`Map` chỉ bảo đảm giao diện chỉ đọc, không tự bảo đảm backing collection bất biến. Thiết kế Preview phải quyết định và kiểm thử defensive snapshot cho dữ liệu lồng nhau, tránh giữ alias tới collection mutable bên ngoài.
- Dữ liệu Preview bất biến và vòng đời Preview là hai trách nhiệm tách biệt. Hủy/đánh dấu stale/tiêu thụ một lần không được làm biến đổi payload Preview.
- MC-1c không áp command, không đổi ProjectSession, Canvas UI, autosave, Storage, Room, CommandJson, Context Exporter hoặc ASCII Renderer. Xác nhận và công bố trạng thái thuộc MC-1d.
- MC-1d phải kiểm tra freshness tại ranh giới áp dụng; không được xem một lần kiểm tra stale trước đó là bảo đảm nếu state có thể đổi trước lúc công bố.

<!-- MC1C-CLOSE-MC1D-DESIGN-20261218 -->

## MC-1c đóng mốc và quyết định kiến trúc MC-1d

- Cloud ref được đối chiếu: `refs/heads/main`; Cloud HEAD tại phiên cập nhật: `e15f7618e4f375e68967e19e306765f6a5ccd27a`.
- MC-1c Local runtime: session `mc1c-payload_20261218T075829Z_18219`.
- Kết quả test module `proposal`: 47 test chạy, 0 failed, 0 errors, 0 skipped; `BUILD SUCCESSFUL`.
- Ba file source MC-1c đã được người dùng đồng bộ lên Cloud; Preview payload hiện giữ defensive snapshot của `baseState`, `candidateState`, `commands`, `aliases`.
- Preview lifecycle dùng CAS cho `ACTIVE`, `CANCELLED`, `STALE`, `CONSUMED`.
- CAS của Preview không thay thế đồng bộ với `ProjectSession.update()` hoặc chuyển dự án.

### Quyết định triển khai MC-1d

1. MC-1d.1 đặt trong module `proposal`: replay command plan từ `Preview.baseState`; với `CreateNode`, cấp ID bằng `newId()` và bắt buộc khớp ID trong command trước khi execute; sau toàn chuỗi, so sánh toàn bộ `EditorState` với `Preview.candidateState`.
2. Replay lỗi hoặc candidate mismatch phải trả kết quả từ chối; không sửa state gốc và không công bố trạng thái dở dang.
3. MC-1d.2 đặt tại ranh giới `app/ProjectSession`: đồng bộ cập nhật state, bắt đầu chuyển dự án và publish Preview bằng cùng một cơ chế khóa/gate; kiểm tra lại projectId và toàn bộ EditorState tại thời điểm publish; consume một lần rồi mới công bố.
4. `app/build.gradle.kts` cần phụ thuộc `:proposal` để tích hợp API Preview.
5. `ProjectManager.submit()` và AutosaveCoordinator là bất đồng bộ. Kết quả publish chỉ được gọi là Applied; không gọi là Persisted nếu chưa có xác nhận lưu bền vững.
6. Không thay đổi `CommandJson`, Room, giao thức Scenario hoặc semantics command trong MC-1d.

### Ma trận kiểm thử bắt buộc

- Replay đúng chuỗi command tạo ra EditorState bằng candidate.
- CreateNode phải cấp đúng ID; ID không khớp thì từ chối.
- Command lỗi giữa chuỗi không làm đổi base state.
- Candidate mismatch bị từ chối.
- ProjectId/state stale không publish.
- Hai lần consume đồng thời chỉ có một lần thắng.
- Chuyển dự án và publish không thể xen kẽ gây ghi nhầm dự án.
- Undo/redo/log được giữ đúng theo từng command.
- Applied và Persisted không bị nhập làm một.

- Phiên cập nhật Local: `20261218T093607Z-mc1d-preflight-26013`; nhánh tại GUARD: `main`.
- Source Cloud chỉ đọc; người dùng tự đồng bộ Local/Cloud.

<!-- MC-1E-CLOSE-20261218 -->
## Trạng thái kiến trúc sau MC-1e — 2026-12-18

### MC-1e đã hoàn tất theo bằng chứng module

- MC-1e.1 — Context Exporter: source `export-anchor/.../ContextExporter.kt` đã được triển khai và kiểm thử module thành công trong phiên Local trước; không suy rộng thành full app/UI test.
- MC-1e.2a — ASCII Renderer: source `export-anchor/.../AsciiRenderer.kt` và test `export-anchor/.../AsciiRendererTest.kt` đã được tạo mới.
- Runtime MC-1e.2a: `:export-anchor:testDebugUnitTest --rerun-tasks --no-daemon --console=plain` thành công; 23 test, 0 failures, 0 errors, 0 skipped.
- Kiểm tra phạm vi: chỉ hai file ASCII Renderer mới; `ContextExporter.kt` và `ContextExporterTest.kt` giữ nguyên SHA-256 trong phiên triển khai.
- Người dùng đã đồng bộ source lên Cloud sau kiểm thử. Bản ghi chi tiết và SHA được lưu tại Progress.md.
- MC-1e PASS theo phạm vi module `export-anchor`; không tuyên bố đã tích hợp UI hoặc hoàn tất full Android app.

### Bản đồ source đã xác nhận sau MC-1e / MC-1d

- `export-anchor`: `ContextExporter` đóng gói Context JSON v1; `AsciiRenderer` tạo bản đồ ASCII v1 và legend.
- `proposal`: `ScenarioParser`, `ProposalValidator`, `PreviewEngine`, `PreviewSession`, `PreviewReplayEngine` đã có source.
- `app`: `ProjectSession.applyPreview()` replay candidate rồi chuyển qua `ProjectSessionGate`; gate kiểm tra project identity, freshness, trạng thái session và publish đồng bộ.
- `CanvasScreen.kt` hiện có Canvas, quản lý dự án, undo/redo và thêm hình; chưa có giao diện hoàn chỉnh cho xuất gói B, nhập Scenario, Preview và xác nhận.
- `app` đã phụ thuộc `export-anchor` và `proposal`; không tự thêm dependency nếu chưa có bằng chứng cần thiết.
- `APPLIED` chỉ xác nhận cập nhật state trong bộ nhớ; `ProjectSession` gửi state tới `ProjectManager.submit()` để autosave bất đồng bộ. Không đồng nhất `APPLIED` với `PERSISTED`.

### Ranh giới MC-1f

- MC-1f tập trung tích hợp UI cho luồng B: xuất Prompt + Context JSON + ASCII; nhập một Scenario JSON; parse/validate; tạo Preview chỉ đọc; hủy hoặc xác nhận; áp dụng qua `ProjectSession.applyPreview()`.
- Không viết lại Context Exporter, ASCII Renderer, Parser, Validator, Preview hoặc Replay nếu API hiện có đáp ứng hợp đồng.
- Không sửa `CommandJson`, Room schema, Storage protocol; không gọi AI bên ngoài qua mạng; không thực thi mã AI sinh.
- Phải chặn xuất Context khi `ProjectSession.currentId == null`; tài liệu mẫu trong bộ nhớ không được coi là project đã lưu.
- Phải hiển thị rõ lỗi parse/validation, trạng thái Preview stale/cancelled/consumed và kết quả apply.
- Chưa xác nhận persistence hoàn tất ngay sau apply; nếu UI cần trạng thái lưu bền vững thì phải khảo sát API autosave hiện có trước khi thiết kế.
- MC-1f chỉ bắt đầu sau preflight Cloud/Local và duyệt phạm vi file cụ thể.

<!-- END MC-1E-CLOSE-20261218 -->
