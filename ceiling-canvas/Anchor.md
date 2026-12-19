# Anchor — Ceiling Canvas

## 1. Định danh và mục tiêu sản phẩm

Ceiling Canvas là ứng dụng Android native phục vụ thiết kế UI/UX trên canvas vô hạn.

Mục tiêu là xây dựng một môi trường thiết kế trực quan, trong đó người dùng thao tác trực tiếp trên tài liệu và có thể sử dụng AI để tạo đề xuất thay đổi có cấu trúc.

Ứng dụng hỗ trợ hai hướng tiếp nhận đề xuất:

- A: AI Engine tích hợp trong ứng dụng.
- B: Trao đổi thủ công với AI bên ngoài thông qua gói Prompt, Context JSON, ASCII và Scenario JSON.

Hai hướng hội tụ về cùng một Proposal Model và cùng pipeline kiểm tra, Preview, xác nhận và thực thi.

Phạm vi nền tảng hiện tại:
- Android native.
- Package: `dev.bosz.ceilingcanvas`.
- minSdk/targetSdk: 37.
- Giao diện sử dụng Jetpack Compose.

## 2. Nguyên lý kiến trúc

### 2.1. Tách biệt dữ liệu và hành động

Document là mô hình dữ liệu của tài liệu thiết kế.

Command là đơn vị hành động làm thay đổi Document.

EditorState quản lý Document cùng lịch sử Undo/Redo và command log.

UI và AI không sửa trực tiếp cây Document. Mọi thay đổi được biểu diễn bằng Command và tạo EditorState mới.

### 2.2. Tính bất biến

Document và EditorState được thiết kế theo hướng bất biến.

Các thao tác tạo trạng thái mới thay vì thay đổi trực tiếp trạng thái đầu vào.

Nguyên lý này cho phép:
- Dựng trạng thái tạm.
- Mô phỏng chuỗi thao tác.
- Tạo Preview độc lập.
- Phát hiện trạng thái cũ.
- Replay và đối chiếu kết quả.

### 2.3. Ranh giới trách nhiệm

- Model quản lý cấu trúc và tính hợp lệ dữ liệu.
- Commands quản lý hành động và lịch sử.
- Render chuyển dữ liệu thành biểu diễn trực quan.
- Storage quản lý lưu trữ và phục hồi.
- Proposal quản lý đề xuất thay đổi từ AI.
- Export Anchor tạo dữ liệu ngữ cảnh và bản đồ ASCII.
- App kết nối giao diện với các module.
- AI cung cấp abstraction cho engine suy luận.

## 3. Kiến trúc module

| Module | Trách nhiệm | Phụ thuộc chính |
|---|---|---|
| `model` | Document, Node, ID, Geometry, Color, Token, JSON | Không phụ thuộc module nghiệp vụ |
| `commands` | Command, inverse, EditorState, Undo/Redo, log | `model` |
| `render` | Viewport, DrawList, HitTest | `model` |
| `storage` | Room, ProjectRepository, ProjectManager, autosave | `model`, `commands` |
| `ai` | LlmEngine, LiteRtLmEngine | LiteRT-LM |
| `export-anchor` | ContextExporter, AsciiRenderer | `model` |
| `proposal` | Proposal, StrictJson, ScenarioParser, Validator, Preview, Replay | `model`, `commands` |
| `app` | Activity, Compose UI, CanvasController, ProjectSession, Dialog | Các module nghiệp vụ |

Dependency tổng quát:

```text
model
 ├── commands
 ├── render
 ├── storage
 ├── export-anchor
 └── proposal
       ├── Parser
       ├── Validator
       ├── Preview
       └── Replay

ai ───────────────┐
                  │
Các module ───────┼── app
                  │
                  └── Compose UI
```

## 4. Domain Model

### 4.1. Document

Document là gốc của tài liệu thiết kế.

Schema hiện tại: `1`.

Các trường chính:
- `frames`
- `tokens`
- `nextSeq`

DocumentJson cung cấp mã hóa và giải mã JSON tất định.

### 4.2. Node

Node là sealed interface với ba loại:

- `Frame`
- `RectNode`
- `TextNode`

Frame có thể chứa các node con.

Frame là node gốc duy nhất được phép nằm trực tiếp trong Document.

RectNode và TextNode phải thuộc một Frame.

### 4.3. Geometry

Rect biểu diễn:

- x
- y
- width
- height

Đơn vị là dp dạng số thực.

Frame gốc sử dụng tọa độ canvas.

Node con sử dụng tọa độ tương đối với Frame cha.

Tọa độ thế giới được tính bằng cách cộng dồn offset từ cây cha/con.

DrawList và AsciiRenderer sử dụng nguyên tắc cộng dồn tọa độ này. Frame hiện không clipping các node con theo bounds của nó.

### 4.4. ID

ID được cấp theo chuỗi `n{nextSeq}`.

NodeId là kiểu định danh node.

Document.validate kiểm tra các ràng buộc ID và tham chiếu dữ liệu.

### 4.5. Token

Token là thực thể hạng nhất.

Hai nhóm hiện tại:
- Color token.
- Dimension token.

Node có thể tham chiếu token hoặc giữ giá trị trực tiếp.

Dimension sử dụng dp.

## 5. Command và EditorState

### 5.1. Command

Năm command hiện tại:

1. CreateNode
2. MoveNode
3. ResizeNode
4. SetPaint
5. DeleteNode

Mỗi command tạo trạng thái mới và có command nghịch đảo.

### 5.2. EditorState

EditorState quản lý:
- Document.
- Undo stack.
- Redo stack.
- Command log.

`newId()` cấp ID và tăng nextSeq nhưng không tự tạo LogEvent.

CreateNode phải được thực thi trên EditorState đã cấp ID tương ứng.

### 5.3. Lịch sử

Mỗi command tạo một đơn vị lịch sử.

Undo hiện lùi từng command.

Một Scenario gồm nhiều operation không mặc định trở thành một đơn vị Undo duy nhất.

CommandJson là codec lịch sử nội bộ, schema hiện tại là 1.

Scenario JSON là giao thức riêng, không sử dụng CommandJson thay thế.

## 6. Render và Canvas

Render có ba trách nhiệm chính:

- Viewport: phép chiếu giữa world và screen.
- DrawList: chuyển Document thành danh sách thao tác vẽ.
- HitTest: xác định node tại vị trí tương tác.

Phép chiếu:

`screen = world * scale + offset`

DrawList duyệt cha trước con và cộng dồn tọa độ.

CanvasController chuyển thao tác UI thành trạng thái CanvasUiState mới.

CanvasScreen hiển thị canvas, lựa chọn, thao tác kéo, pan và zoom.

## 7. Storage và vòng đời dự án

Storage sử dụng Room và các lớp:
- CanvasDatabase.
- RoomProjectStore.
- ProjectRepository.
- ProjectOpener.
- AutosaveCoordinator.
- ProjectManager.

ProjectRepository quản lý Document, event log và snapshot.

ProjectManager điều phối tạo, mở, đổi tên, xóa và chuyển dự án.

ProjectSession kết nối trạng thái UI với ProjectManager.

Autosave là bất đồng bộ.

Vì vậy cần phân biệt:
- Trạng thái đã áp dụng trong bộ nhớ.
- Trạng thái đã được lưu bền vững.

Hai trạng thái này không đồng nghĩa.

Khi kho lưu trữ không mở được, ProjectSession có thể sử dụng tài liệu mẫu trong bộ nhớ. Tài liệu mẫu không đại diện cho dự án đã lưu.

## 8. AI Engine

`LlmEngine` là abstraction của engine:

- `load()`
- `ask(prompt): Flow<String>`

`LiteRtLmEngine` là implementation tích hợp LiteRT-LM.

Backend hiện có:
- CPU.
- GPU.

Ranh giới LlmEngine cho phép thay đổi backend mà không buộc Proposal Model phụ thuộc vào implementation engine.

Sự tồn tại của AI Engine không đồng nghĩa với việc pipeline tự động A đã được tích hợp hoàn chỉnh.

## 9. Proposal Architecture

### 9.1. Proposal Model

Proposal là mô hình trung gian có kiểu.

Các thành phần:
- ProposalV1.
- ProposalBase.
- NodeRef.
- ProposedNode.
- CreateOperation.
- MoveOperation.
- ResizeOperation.
- PaintOperation.
- DeleteOperation.

Proposal không phải Scenario JSON và không phải CommandJson.

### 9.2. Scenario Parser

StrictJson xử lý cú pháp JSON nghiêm ngặt.

ScenarioParser chuyển Scenario JSON v1 thành ProposalV1.

Parser chịu trách nhiệm:
- Cú pháp.
- Schema.
- Version.
- Trường bắt buộc.
- Trường không được định nghĩa.
- Kiểu dữ liệu.
- Chuyển đổi số.

Parser không thay thế Validator.

### 9.3. Proposal Validator

ProposalValidator kiểm tra:
- Context identity.
- Document fingerprint.
- ID.
- Alias.
- Parent/child.
- Token.
- Bounds.
- Dimension.
- Giới hạn dữ liệu.
- Tính hợp lệ sau từng operation.

Validator mô phỏng trên EditorState tạm.

Chỉ trả ValidationResult.Validated khi toàn bộ chuỗi hợp lệ.

Nếu một operation thất bại, trạng thái gốc không bị thay đổi.

### 9.4. Preview Engine

PreviewEngine tạo Preview từ kết quả Validated.

Preview chứa:
- projectId.
- baseState.
- candidateState.
- command plan.
- aliases.

Preview không trực tiếp công bố trạng thái vào ProjectSession hoặc Storage.

PreviewSession quản lý vòng đời:
- ACTIVE.
- CANCELLED.
- STALE.
- CONSUMED.

Preview có tính sử dụng một lần.

### 9.5. Replay Engine

PreviewReplayEngine phát lại command plan từ baseState.

Với CreateNode, Replay phải cấp ID trước và kiểm tra ID được cấp khớp command.

Sau toàn bộ chuỗi, EditorState replay phải khớp candidateState.

Replay thất bại sẽ không trả trạng thái candidate hợp lệ.

### 9.6. Apply Gate

ProjectSessionGate bảo vệ:
- Project identity.
- CanvasUiState.
- Trạng thái chuyển dự án.
- Freshness của Preview.
- Ranh giới publish.

Gate sử dụng synchronized block để kết hợp kiểm tra trạng thái và công bố candidate.

ProjectSession thực hiện replay trước khi gọi gate.

APPLIED chỉ xác nhận trạng thái đã được áp dụng vào phiên, không xác nhận dữ liệu đã lưu bền vững.

## 10. Context JSON và ASCII

### 10.1. Context Exporter

ContextExporter tạo Context JSON v1 từ Document hiện tại.

Context gồm:
- schema.
- version.
- contextId.
- documentFingerprint.
- document.

Fingerprint được tạo từ SHA-256 của DocumentJson.

ContextId được tạo từ projectId và documentFingerprint.

Giới hạn:
- Context JSON: 1 MiB.
- Node: 500.
- Token: 256.
- Frame depth: 8.

Context JSON là nguồn dữ liệu cấu trúc và tọa độ chính xác.

### 10.2. ASCII Renderer

AsciiRenderer tạo bản đồ bố cục để hình dung tài liệu.

Đặc điểm:
- 96 ký tự mỗi dòng.
- 48 cột logic.
- Tỷ lệ ô thế giới rộng:cao = 1:2.
- Tối đa 200 dòng.
- Tối đa 500 node.
- Nhãn base36 hai ký tự.
- Legend UTF-8 ánh xạ nhãn sang ID, loại, tên và bounds.

ASCII không thay thế Context JSON.

Không clipping theo biên Frame.

Không vẽ nội dung Text vào lưới; nội dung thật nằm trong Context JSON.

## 11. Kiến trúc A/B

### 11.1. Đường A — AI tích hợp

```text
Natural Language
       |
       v
AI Engine
       |
       v
Structured Proposal
       |
       v
Proposal Validator
```

Đường A là hướng tích hợp AI trực tiếp trong ứng dụng.

Việc chuyển output của AI Engine thành Proposal dùng chung vẫn là phần kiến trúc cần hoàn thiện.

### 11.2. Đường B — Trao đổi thủ công

```text
Document
   |
   v
ContextExporter + AsciiRenderer
   |
   v
Prompt + Context JSON + ASCII
   |
   v
External AI
   |
   v
Scenario JSON v1
   |
   v
ScenarioParser
   |
   v
ProposalValidator
   |
   v
PreviewEngine
   |
   v
User Confirmation
   |
   v
PreviewReplayEngine
   |
   v
ProjectSessionGate
   |
   v
EditorState
   |
   v
Storage / Canvas
```

Đường B hiện đã có giao diện AiExchangeDialog kết nối với CanvasScreen.

Người dùng có thể:
- Tạo gói trao đổi.
- Sao chép Prompt, Context JSON, ASCII.
- Nhập Scenario JSON.
- Kiểm tra và xem Preview.
- Hủy Preview.
- Xác nhận áp dụng.

### 11.3. Điểm hội tụ

A và B phải cùng sử dụng:

- Proposal Model.
- Validator.
- Preview.
- Freshness.
- Replay.
- Apply Gate.
- Command hiện có.

Không có đường nào được phép bỏ qua pipeline này để sửa Document trực tiếp.

## 12. Hợp đồng Scenario v1

Scenario sử dụng schema:

`ceiling-canvas.scenario`

Version: `1`.

Năm operation:
- create.
- move.
- resize.
- paint.
- delete.

NodeRef có hai dạng:
- Existing ID.
- Scenario alias.

Alias phải được khai báo bằng create trước khi được tham chiếu.

Các operation được thực hiện theo thứ tự khai báo.

Giới hạn:
- Scenario: 256 KiB.
- Operations: 1..100.
- Text: tối đa 2.000 Unicode code points.
- Position: ±1.000.000 dp.
- Width/height: 0..100.000 dp.
- Dimension: 0..1.000 dp.

Scenario không được thực thi như mã nguồn.

Các trường không thuộc schema phải bị từ chối.

Không tự sửa JSON sai hoặc bỏ qua operation lỗi.

## 13. Architectural Invariants

1. Document là nguồn dữ liệu thiết kế chính.
2. Document và EditorState được xử lý theo hướng bất biến.
3. Mọi thay đổi Document đi qua Command.
4. Scenario và CommandJson là hai giao thức khác nhau.
5. Proposal là mô hình trung gian dùng chung cho A/B.
6. Parser chỉ xử lý cấu trúc và kiểu dữ liệu.
7. Validator chịu trách nhiệm kiểm tra ngữ nghĩa và mô phỏng.
8. Preview không sửa trạng thái gốc.
9. Preview phải kiểm tra stale-state trước khi áp dụng.
10. Replay phải khớp candidateState.
11. Publish được bảo vệ bởi ProjectSessionGate.
12. Applied không đồng nghĩa Persisted.
13. AI không thực thi mã tùy ý.
14. Chỉ các operation được định nghĩa mới có thể thay đổi tài liệu.

## 14. Phạm vi và giới hạn kiến trúc

Các giới hạn sản phẩm v0.1:
- Chỉ Frame, Rect, Text.
- Chưa có Image node.
- Chưa có Auto Layout.
- Chưa có Component system.
- Chưa có cộng tác thời gian thực.
- Chưa có tài khoản và dịch vụ cloud của sản phẩm.
- Chưa có plugin system.
- Chưa có phiên bản iOS/web.

Các giới hạn trên mô tả phạm vi sản phẩm, không phải trạng thái runtime của thiết bị.
