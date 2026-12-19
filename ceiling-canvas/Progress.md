# Progress — Ceiling Canvas

> Hồ sơ trạng thái kiến trúc dựa trên source Cloud. Tài liệu này mô tả mức độ hiện thực của kiến trúc, không phải nhật ký phiên hoặc báo cáo runtime.

## 1. Tổng quan kiến trúc hiện tại

Source Cloud hiện có 8 module:

- `app`
- `model`
- `commands`
- `render`
- `storage`
- `ai`
- `export-anchor`
- `proposal`

Kiến trúc nền tảng Document → Command → EditorState → Render/Storage đã được hình thành.

Pipeline Proposal đã có các lớp Parser, Validator, Preview, Replay và Apply Gate.

Đường B đã được nối vào giao diện ứng dụng thông qua AiExchangeDialog.

Đường A chưa được xác nhận có pipeline tự động chuyển output LlmEngine thành Proposal dùng chung.

## 2. Các thành phần kiến trúc đã hiện thực trong source

| Thành phần | Hiện trạng source |
|---|---|
| Document schema 1 | Có |
| Frame / RectNode / TextNode | Có |
| Color / Dimension Token | Có |
| DocumentJson | Có |
| Command và inverse | Có |
| EditorState / Undo / Redo | Có |
| Viewport / DrawList / HitTest | Có |
| Room / ProjectRepository | Có |
| ProjectManager / ProjectSession | Có |
| LlmEngine abstraction | Có |
| LiteRtLmEngine | Có |
| ProposalV1 | Có |
| StrictJson | Có |
| ScenarioParser v1 | Có |
| ProposalValidator | Có |
| Preview / PreviewSession | Có |
| PreviewReplayEngine | Có |
| ContextExporter | Có |
| AsciiRenderer | Có |
| ProjectSessionGate | Có |
| AiExchangeDialog | Có |

## 3. Trạng thái luồng B

Đường B đã có các thành phần kết nối:

```text
CanvasScreen
    |
    v
AiExchangeDialog
    |
    +--> ContextExporter
    |
    +--> AsciiRenderer
    |
    +--> ScenarioParser
    |
    +--> ProposalValidator
    |
    +--> PreviewEngine
    |
    +--> PreviewReplayEngine
    |
    +--> ProjectSession.applyPreview
              |
              v
        ProjectSessionGate
              |
              v
        EditorState / Storage
```

Các khả năng hiện có trong source:
- Xuất Prompt.
- Xuất Context JSON.
- Xuất ASCII và Legend.
- Sao chép dữ liệu qua Clipboard.
- Nhập Scenario JSON.
- Parse và Validate.
- Tạo Preview.
- Xem bản đồ ASCII của candidate.
- Hủy Preview.
- Xác nhận áp dụng.
- Phát hiện Preview stale.
- Kiểm tra replay trước publish.

## 4. Trạng thái luồng A

Các thành phần AI Engine:
- LlmEngine.
- LiteRtLmEngine.
- CPU backend.
- GPU backend.

LlmEngine hiện cung cấp load và ask(prompt).

AiModule hiện là module định danh.

Chưa xác nhận implementation chuyển output LlmEngine thành ProposalV1 và nối vào pipeline Validator → Preview → Replay → Apply Gate.

Do đó, không đồng nhất việc tích hợp LiteRT-LM với việc hoàn thành luồng A.

## 5. Các ranh giới kiến trúc hiện hữu

### Proposal

Parser chịu trách nhiệm cú pháp, cấu trúc và chuyển đổi dữ liệu.

Validator chịu trách nhiệm ID, alias, parent/child, token, giới hạn và mô phỏng tài liệu.

### Preview

Preview lưu snapshot gốc và candidate.

PreviewSession có lifecycle một lần, hỗ trợ cancel, stale và consume.

### Replay

Replay tái dựng trạng thái từ baseState bằng command plan.

Kết quả phải bằng candidateState.

### Publish

ProjectSessionGate kiểm tra project identity và EditorState hiện hành trước khi công bố trạng thái.

### Persistence

ProjectSession gửi trạng thái đã publish tới ProjectManager.

Autosave bất đồng bộ; Applied không phải bằng chứng Persisted.

## 6. Giới hạn kiến trúc còn tồn tại

- Luồng A chưa được xác nhận nối vào Proposal pipeline.
- Scenario v1 chỉ hỗ trợ năm operation.
- Document schema hiện tại là 1.
- CommandJson schema hiện tại là 1.
- Undo vẫn theo từng command.
- Context v1 xuất toàn bộ tài liệu, chưa hỗ trợ chọn vùng.
- ASCII chỉ phục vụ hình dung bố cục.
- Frame chưa clipping node con trong mô hình tọa độ thế giới.
- UI và trạng thái lưu bền vững là hai tầng khác nhau.

## 7. Các vấn đề kiến trúc cần tiếp tục làm rõ

1. Hợp đồng chuyển đổi output AI tích hợp thành ProposalV1.
2. Cách chia sẻ Context và quyền thao tác giữa A và B.
3. Chiến lược mở rộng Scenario version mà không phá tương thích.
4. Chiến lược Undo theo nhóm Scenario trong các phiên bản sau.
5. Cách thể hiện trạng thái persistence rõ ràng trong UI.
6. Khả năng mở rộng Document và Node mà vẫn giữ tính tất định của serialization.

## 8. Ranh giới bằng chứng

Các trạng thái trong tài liệu này phản ánh sự hiện diện và quan hệ gọi được xác nhận qua source Cloud.

Chúng không tự chứng minh:
- APK hiện tại trên thiết bị.
- Runtime hiện tại.
- Trạng thái database.
- Build thành công.
- Unit test hoặc UI test PASS.
- Hiệu năng thực tế trên thiết bị.

Những vấn đề này không thuộc nội dung kiến trúc thuần túy của hai sổ.
