# MC-1a: Hợp đồng A/B, Scenario, Context và Proposal

- Phiên bản thiết kế: 1.0
- Trạng thái: Đã chốt theo quyết định MC-1a.
- Phạm vi: thiết kế giao thức và quy tắc kiểm tra; chưa triển khai source.
- Source tham chiếu: `th3h3m0i-del/ten-reepo`, nhánh `main`.
- Không thay đổi `Document` schema, `CommandJson`, Room hoặc giao thức lưu trữ hiện tại.

## 1. Mục tiêu và ranh giới

Hai đường A và B chỉ khác cách tiếp nhận yêu cầu:

- A: yêu cầu tự nhiên → AI tích hợp → Proposal.
- B: Prompt + Context JSON + ASCII → AI ngoài → Scenario JSON → Proposal.

Sau điểm hội tụ, cả hai phải dùng chung:

`Proposal → Validator → Preview → xác nhận → Command → EditorState → Storage`

AI không được sửa Document trực tiếp, gọi Storage trực tiếp, thực thi mã sinh ra hoặc bỏ qua xác nhận.

Scenario là giao thức trao đổi bên ngoài. Proposal là cấu trúc nội bộ đã chuẩn hóa. Command là lệnh thực sự được ứng dụng thực thi. Không được dùng `CommandJson` làm Scenario.

## 2. Hợp đồng source đã xác minh

| Source | Hợp đồng thực tế | Hệ quả thiết kế |
|---|---|---|
| `model/Document.kt` | Document schema 1, bất biến; Frame là nút gốc; có `nextSeq`, tokens và frames | Context v1 mang nguyên tài liệu hiện tại |
| `model/Nodes.kt` | Frame, RectNode, TextNode; Frame có children | Chỉ hỗ trợ ba loại nút |
| `model/Geometry.kt` | Rect yêu cầu x/y/width/height hữu hạn; width/height không âm | Validator phải kiểm tra số và kích thước |
| `model/Ids.kt` | NodeId chỉ chặn chuỗi rỗng | ID ngoài phải được đối chiếu chính xác với Context |
| `model/Tokens.kt` | Token màu và độ dài; tên token có biểu thức riêng; Dim.Fixed không âm | Không cho AI tự thêm/sửa token trong v1 |
| `model/DocumentJson.kt` | Encode tất định; parser đã từ chối khóa trùng và dữ liệu thừa sau JSON | Không thiết kế lại phần đã có; vẫn phải kiểm tra trường lạ và cú pháp số nghiêm ngặt |
| `commands/Commands.kt` | CreateNode, MoveNode, ResizeNode, SetPaint, DeleteNode | Scenario v1 chỉ có năm thao tác này |
| `commands/EditorState.kt` | Bất biến; execute tạo trạng thái mới và log; newId tăng nextSeq nhưng không tự ghi log | Cấp ID và execute trên cùng trạng thái tạm |
| `commands/CommandJson.kt` | Codec log nội bộ schema 1; chưa kiểm tra tổng quát trường lạ | Không dùng làm parser Scenario |
| `render/DrawList.kt` | Cha trước con, con nằm trên; cộng dồn offset; không cắt xén theo Frame | ASCII dùng cùng thứ tự, không giả định có clipping |
| `render/HitTest.kt` | Nút duyệt sau thắng; biên được tính là trúng | Thứ tự chồng lớp phải nhất quán |
| `app/ProjectSession.kt` | UI nhận state trước khi gửi state tới ProjectManager | Áp dụng trong bộ nhớ và lưu bền vững là hai trạng thái riêng |
| `storage/AutosaveCoordinator.kt` | Nối phần log tăng thêm, tự lưu bất đồng bộ | Không tuyên bố đã lưu bền vững ngay khi UI đổi |
| `storage/db/RoomProjectStore.kt` | append một nhóm sự kiện trong write transaction | Có giao dịch cho nhóm event append, không phải giao dịch chung UI + Room |
| `ai/LlmEngine.kt` | load() và ask(prompt): Flow<String> | Chưa có parser hoặc tool-call pipeline được xác minh |

### Các giới hạn source cần Validator bù

- `Document.validate()` kiểm tra ID trùng, một phần quy tắc nextSeq và tham chiếu token; không thay thế Validator của Scenario.
- `TokenValue.DimensionToken` chỉ kiểm tra số hữu hạn, không chặn số âm. Khi dùng token độ dài cho cornerRadius/fontSize, Validator phải kiểm tra giá trị đã resolve không âm.
- `SetPaint` không chấp nhận màu null cho TextNode; Frame và RectNode có thể có fill null.
- `MoveNode` nhận tọa độ đích tuyệt đối trong hệ tọa độ của cha. Với Frame gốc, đó là tọa độ canvas; với nút con, đó là tọa độ tương đối với Frame cha.
- `DeleteNode` xóa cả cây con.
- `CreateNode` chỉ cho Frame ở gốc; nút con phải nằm dưới Frame. Frame con được phép.
- `EditorState.newId()` không tạo LogEvent. Mỗi thao tác tạo phải cấp ID trên state tạm rồi gọi CreateNode trên chính `temp`.
- Một Scenario có N thao tác sẽ tạo N mục lịch sử. Undo hiện tại lùi từng command một. Gộp toàn Scenario thành một lần undo cần thay đổi mô hình lịch sử/codec, không thuộc v1.

## 3. Context JSON v1

Schema gốc:

```json
{
  "schema": "ceiling-canvas.context",
  "version": 1,
  "contextId": "ctx-sha256:...",
  "documentFingerprint": "sha256:...",
  "document": {
    "schema": 1,
    "name": "Untitled",
    "nextSeq": 2,
    "tokens": {},
    "frames": []
  }
}
```

Quy tắc:

1. `document` là cấu trúc đầy đủ theo `DocumentJson`, không phải bản rút gọn.
2. Context v1 xuất toàn bộ tài liệu đang mở; chưa hỗ trợ chọn vùng hoặc chọn nhóm nút.
3. `documentFingerprint` là SHA-256 chữ thường của UTF-8 bytes từ `DocumentJson.encode(document)`, có tiền tố `sha256:`.
4. `contextId` là SHA-256 chữ thường của chuỗi UTF-8:
   `ceiling-canvas.context.v1\n` + projectId + `\n` + documentFingerprint
   và có tiền tố `ctx-sha256:`.
5. Không xuất Context khi không có projectId hợp lệ. Tránh Scenario từ nhánh tài liệu mẫu trong bộ nhớ bị hiểu nhầm là dữ liệu dự án đã lưu.
6. Context chỉ là dữ liệu tham chiếu. Có Context hợp lệ không đồng nghĩa được phép áp dụng.
7. Giới hạn Context JSON: 1 MiB, tối đa 500 nút, 256 token và độ sâu Frame tối đa 8. Vượt giới hạn thì báo lỗi rõ, không cắt ngầm.

## 4. Scenario JSON v1

### 4.1 Cấu trúc gốc

```json
{
  "schema": "ceiling-canvas.scenario",
  "version": 1,
  "base": {
    "contextId": "ctx-sha256:...",
    "documentFingerprint": "sha256:..."
  },
  "operations": [
    {
      "name": "create",
      "arguments": {
        "alias": "hero",
        "type": "rect",
        "name": "Hero card",
        "parent": {
          "id": "n1"
        },
        "bounds": {
          "x": 24,
          "y": 48,
          "width": 280,
          "height": 120
        },
        "fill": {
          "solid": "#3366CC"
        },
        "cornerRadius": {
          "dp": 12
        }
      }
    },
    {
      "name": "move",
      "arguments": {
        "target": {
          "alias": "hero"
        },
        "x": 32,
        "y": 56
      }
    }
  ]
}
```

Các khóa cấp gốc, `base` và từng loại `arguments` là tập khóa đóng. Trường không được định nghĩa phải bị từ chối.

### 4.2 Quy tắc chung

- `schema` phải đúng chuỗi `ceiling-canvas.scenario`.
- `version` phải là số nguyên `1`.
- `base` phải có đúng `contextId` và `documentFingerprint`.
- `operations` phải có từ 1 đến 100 phần tử.
- Mỗi phần tử có đúng `name` và `arguments`.
- Tên thao tác chỉ gồm `create`, `move`, `resize`, `paint`, `delete`.
- Không chấp nhận trường lạ, khóa trùng, sai kiểu, sai phiên bản hoặc dữ liệu thừa.
- Không tự sửa JSON sai, không bỏ qua thao tác lỗi, không chạy một phần.

### 4.3 NodeRef và alias

NodeRef có đúng một trong hai dạng:

```json
{"id": "n1"}
```

hoặc:

```json
{"alias": "hero"}
```

Quy tắc:

- `id` phải tồn tại trong Context gốc.
- Không nhận ID thật do AI tự chọn cho nút mới.
- Alias theo regex `^[a-z][a-z0-9_-]{0,31}$`.
- Alias phải duy nhất trong Scenario.
- Alias chỉ được dùng sau thao tác create đã khai báo nó.
- Không cho tham chiếu alias ở tương lai.
- Sau khi nút bị xóa, alias/ID đó không còn hợp lệ cho thao tác tiếp theo.
- Alias chỉ là tên tham chiếu trong Scenario, không phải NodeId của ứng dụng.

### 4.4 Create

Arguments chung:

- `alias`: bắt buộc.
- `type`: `frame`, `rect` hoặc `text`.
- `name`: chuỗi.
- `parent`: null hoặc NodeRef.
- `index`: số nguyên không âm, tùy chọn; bỏ trống nghĩa là thêm cuối danh sách anh em.
- `bounds`: gồm `x`, `y`, `width`, `height`.

Quy tắc cha/con:

- `parent: null` chỉ hợp lệ với Frame gốc.
- Frame con có thể nằm trong Frame.
- Rect và Text bắt buộc có Frame cha.
- `index` phải nằm trong phạm vi danh sách con hiện tại.
- Mỗi create chỉ tạo một nút, không nhúng cây con.
- Không nhận `id` trong arguments.

Trường riêng:

- Frame: `fill` bắt buộc, nhận null hoặc Paint.
- Rect: `fill` bắt buộc, nhận null hoặc Paint; `cornerRadius` bắt buộc là Dim.
- Text: `text`, `color`, `fontSize` bắt buộc; color không được null; fontSize là Dim.
- Không nhận `children` từ AI.

Bounds:

- x/y hữu hạn, trị tuyệt đối không quá 1.000.000 dp.
- width/height hữu hạn, trong khoảng 0..100.000 dp.

### 4.5 Move

Arguments đúng gồm `target`, `x`, `y`.

- x/y là tọa độ đích, không phải độ dịch.
- Với nút con, tọa độ thuộc hệ tọa độ của Frame cha.
- Với Frame gốc, tọa độ thuộc canvas.
- x/y hữu hạn, trị tuyệt đối không quá 1.000.000 dp.

### 4.6 Resize

Arguments đúng gồm `target`, `width`, `height`.

- width/height hữu hạn, trong khoảng 0..100.000 dp.
- Không nhận kích thước âm.

### 4.7 Paint

Arguments đúng gồm `target`, `paint`.

Paint là null hoặc đúng một trong hai dạng:

```json
{"solid": "#3366CC"}
```

```json
{"token": "color.primary"}
```

- Màu trực tiếp dùng định dạng `#RRGGBB` hoặc `#RRGGBBAA`.
- Token phải tồn tại và là token màu.
- null chỉ hợp lệ với Frame/Rect.
- Text bắt buộc có màu khác null.

### 4.8 Delete

Arguments đúng gồm `target`.

- Xóa nút cùng toàn bộ cây con theo semantics của DeleteNode.
- Các thao tác sau không được tham chiếu nút đã bị xóa.

### 4.9 Dim

Dim có đúng một trong hai dạng:

```json
{"dp": 12}
```

```json
{"token": "radius.medium"}
```

- dp hữu hạn, không âm.
- Token phải tồn tại, đúng loại dimension và giá trị resolve không âm.
- `cornerRadius` và `fontSize` giới hạn 0..1.000 dp.

## 5. Proposal trung gian A/B

Proposal là mô hình nội bộ có kiểu, không phải JSON đầu vào tùy ý:

- `ProposalV1`: base + danh sách thao tác đã chuẩn hóa.
- `NodeRef`: ExistingId hoặc ScenarioAlias.
- `CreateOperation`
- `MoveOperation`
- `ResizeOperation`
- `PaintOperation`
- `DeleteOperation`

B chuyển Scenario thành Proposal. A trong tương lai phải chuyển đầu ra AI thành cùng Proposal.

Không đường nào được gọi Command hoặc Storage trực tiếp trước Validator, Preview và xác nhận.

## 6. Parser và Validator: yêu cầu bắt buộc cho MC-1b

- Tuân thủ cú pháp JSON nghiêm ngặt; số theo grammar JSON, không chấp nhận NaN/Infinity.
- Từ chối khóa trùng. `DocumentJson` đã có kiểm tra này, nhưng không mặc định parser khác cũng có.
- Từ chối trường lạ tại mọi cấp.
- Từ chối thiếu trường bắt buộc, sai kiểu và sai phiên bản.
- Giới hạn kích thước byte trước khi parse.
- Kiểm tra cấu trúc, alias, thứ tự khai báo, ID, parent, token và trạng thái tài liệu sau từng thao tác.
- Kiểm tra Document.validate sau mô phỏng.
- Không tin kết quả kiểm tra từ AI.
- Không tái sử dụng CommandJson làm giao thức Scenario.
- Cách triển khai parser/thư viện sẽ được khảo sát và chốt riêng trong MC-1b; version catalog hiện có khóa `serialization` nhưng chưa có library alias tương ứng trong `[libraries]`.

## 7. Giới hạn v1

| Hạng mục | Giới hạn |
|---|---:|
| Scenario UTF-8 | 256 KiB |
| Context JSON UTF-8 | 1 MiB |
| Operations | 1..100 |
| Tổng số nút Context | 500 |
| Độ sâu Frame | 8 |
| Token | 256 |
| Text mới | 2.000 Unicode code points |
| |x|, |y| | ≤ 1.000.000 dp |
| width, height | 0..100.000 dp |
| cornerRadius, fontSize | 0..1.000 dp |
| ASCII | 96 ký tự mỗi dòng, tối đa 200 dòng |

Vượt giới hạn: từ chối toàn bộ và báo trường/giới hạn vi phạm. Không tự cắt, làm tròn hoặc bỏ thao tác.

## 8. ASCII Renderer v1

- ASCII là bản đồ hình dung, không phải dữ liệu tọa độ.
- Đầu ra lưới rộng 96 ký tự.
- Mỗi ô logic chiếm 2 ký tự ASCII; do đó lưới có 48 cột logic.
- Tỷ lệ ô thế giới: rộng 1, cao 2.
- Mỗi nút nhận nhãn hai ký tự base36 duy nhất (`00`..`ZZ`); tối đa 500 nút nằm trong khả năng biểu diễn.
- `..` là ô trống.
- Tính bounds thế giới bằng cách cộng dồn offset cha/con như DrawList.
- Bounds tổng là hợp của tất cả nút, kể cả nút con vượt biên Frame; source hiện không clipping.
- Quy đổi bounds thành các ô bị phủ; nếu nút quá nhỏ không phủ tâm ô nào, đặt nhãn tại ô gần tâm nút nhất.
- Duyệt theo thứ tự tài liệu: cha trước con, anh em theo thứ tự danh sách; nút duyệt sau ghi đè ô trước.
- Tất cả Frame/Rect/Text đều có nhãn cấu trúc, kể cả nút không có fill.
- Legend UTF-8 ánh xạ nhãn → ID, loại nút, tên và bounds tuyệt đối.
- Không vẽ nội dung Text vào lưới; nội dung thật nằm trong Context JSON.
- Tài liệu rỗng tạo bản đồ rỗng có thông báo.
- Nếu vượt 200 dòng, không cắt ngầm; báo ASCII không thể biểu diễn trong giới hạn, Context JSON vẫn giữ nguyên.

## 9. Preview, stale-state và áp dụng

### Tạo Preview

1. Kiểm tra Scenario base khớp Context hiện tại.
2. Parse và validate toàn bộ Scenario.
3. Chụp `projectId` và toàn bộ `EditorState` hiện tại.
4. Dựng trạng thái tạm từ bản chụp đó.
5. Với create: gọi `temp.newId()`, sau đó gọi CreateNode trên chính `temp`.
6. Chạy các thao tác theo thứ tự, cập nhật alias map sau create thành công.
7. Nếu bất kỳ thao tác nào lỗi, bỏ toàn bộ temp; state gốc không đổi.
8. Nếu tất cả thành công, tạo Preview bất biến chứa base state, projectId và final state.

### Xác nhận

Chỉ áp dụng nếu:

- projectId hiện tại bằng projectId đã chụp.
- EditorState hiện tại bằng toàn bộ EditorState đã chụp, gồm document, undoStack, redoStack và log.
- Preview chưa bị hủy hoặc dùng một lần trước đó.

Nếu khác: hủy Preview và yêu cầu dựng lại. Không cố hợp nhất tự động.

### Áp dụng và lịch sử

- Chỉ công bố final EditorState một lần sau khi toàn bộ thao tác thành công.
- Lỗi giữa chuỗi không làm lộ trạng thái dở dang.
- Mỗi command vẫn là một HistoryEntry theo kiến trúc hiện có. Undo lùi từng command; v1 không cam kết một lần undo cho cả Scenario.
- Không đổi CommandJson hoặc Room.
- Autosave vẫn là bất đồng bộ. UI phải phân biệt đã áp dụng trong bộ nhớ với đã lưu bền vững.
- Room append transaction bảo vệ nhóm event append, không biến cập nhật UI và lưu Room thành một giao dịch chung.

## 10. Bộ kiểm thử hợp đồng

### Hợp lệ

1. Tạo Rect trong Frame có sẵn, sau đó Move bằng alias.
2. Tạo Frame gốc với parent null.
3. Tạo Frame con trong Frame.
4. Tạo Text trong Frame, có color và fontSize hợp lệ.
5. Move nút bằng ID trong Context.
6. Resize với width/height bằng 0.
7. Paint Frame/Rect bằng màu trực tiếp.
8. Paint Text bằng token màu tồn tại.
9. Delete nút có cây con.
10. Create nhiều nút, alias khai báo trước và tham chiếu xuôi.
11. Dùng token dimension tồn tại và không âm.
12. Scenario có index hợp lệ để chèn đúng thứ tự.

### Không hợp lệ, phải từ chối toàn bộ

1. JSON lỗi, dữ liệu thừa hoặc khóa trùng.
2. Có trường lạ ở root, base, operation hoặc arguments.
3. Sai schema/version hoặc thiếu trường bắt buộc.
4. Operations rỗng hoặc vượt 100.
5. Scenario/Context vượt dung lượng.
6. Tên thao tác không thuộc năm lệnh v1.
7. Alias sai regex, trùng hoặc tham chiếu trước khi khai báo.
8. ID không có trong Context.
9. Tạo Rect/Text ở root hoặc parent không phải Frame.
10. Parent alias chưa tồn tại hoặc đã bị xóa.
11. Index âm hoặc vượt số phần tử anh em.
12. Bounds có NaN/Infinity, width/height âm hoặc vượt giới hạn.
13. Token thiếu, sai loại hoặc dimension resolve âm.
14. Paint null cho Text.
15. Delete rồi tiếp tục Move/Resize/Paint cùng nút đã xóa.
16. Document.validate thất bại sau mô phỏng.
17. Context fingerprint hoặc contextId không khớp.
18. Project hoặc EditorState thay đổi sau Preview.
19. Một thao tác giữa chuỗi lỗi: state gốc không đổi.
20. Người dùng hủy Preview: state gốc không đổi.

## 11. Tương thích và phiên bản

- Scenario v1 và Context v1 có tập trường đóng.
- Không tự bỏ qua trường lạ để giả vờ tương thích.
- Version không hỗ trợ phải bị từ chối rõ ràng.
- Thêm thao tác, đổi semantics, đổi cấu trúc hoặc nới lỏng quy tắc cần version mới.
- Không sửa ngược dữ liệu Scenario v1 khi đọc.
- Document schema 1 và CommandJson schema 1 giữ nguyên.
- A/B phải dùng chung Proposal, Validator, Preview, quyền, giới hạn, xác nhận và thực thi.

## 12. Ranh giới triển khai

- MC-1a: hoàn tất thiết kế, schema, ví dụ, giới hạn và test matrix.
- MC-1b: Parser + Validator.
- MC-1c: Preview + stale-state.
- MC-1d: xác nhận + áp dụng nhóm lệnh.
- MC-1e: Context Exporter + ASCII Renderer.
- MC-1f: UI và luồng B đầu cuối.

Không sửa source, không build, không đổi CommandJson/Room trong MC-1a.

## 13. Source Cloud đã đối chiếu

Các SHA dưới đây là blob SHA do GitHub API trả về ở ref `main`, dùng để truy nguyên source đã đọc; không phải SHA256 của file local.

| File | Blob SHA |
|---|---|
| `model/Document.kt` | `a64bb9ddc25fdfd980b56b4bae70eaea436ab28` |
| `model/Nodes.kt` | `b640861cdc6264cfd877e3914409300e612aa497` |
| `model/DocumentJson.kt` | `6981e1b4680096986d39ba607c6b9283de0075d7` |
| `model/Geometry.kt` | `e6cb7456c683a2bb62e7351bda402841a66b7885` |
| `model/Ids.kt` | `49b42537a60aa95e722b337eb1a08d0e9a11be4b` |
| `model/Tokens.kt` | `553ffba88cfa7bd22e561356a3909366b25e26b4` |
| `model/Color.kt` | `9de321fb6119f534559686a9c89de516d0fb3e9a` |
| `commands/Command.kt` | `d8653d353af2b3bc203d5c391b50cf020c8a7d20` |
| `commands/Commands.kt` | `ae4a96afc2d8600f48a15ef97ee51c5fab11ee0f` |
| `commands/EditorState.kt` | `a88d98d797d62f456380db4d5aad0b1bd3aa4d7b` |
| `commands/CommandJson.kt` | `f06ac979fb218e94578ccfdf027d025907a6f882` |
| `render/DrawList.kt` | `5bec4328762c467a3bfab6a33192a5b6a946f5f6` |
| `render/HitTest.kt` | `6fea8af30f1a029e1907cafc82bbbf1ba9caf708` |
| `render/Viewport.kt` | `503006ff18efc885a2f4c30b5ad8ca47289e5284` |
| `app/ProjectSession.kt` | `b0da0404cc07d24712fdbec1ea2b15f40f07e63e` |
| `storage/ProjectRepository.kt` | `3e47dd0ae8ec4ff2110dbb4273eac7b32240662b` |
| `storage/AutosaveCoordinator.kt` | `c467c4c8792f1868e035dd385751730fda148b24` |
| `storage/db/RoomProjectStore.kt` | `95f06d69fd5a4f526d4a81ea1fbda63bce26d627` |
| `storage/ProjectManager.kt` | `e54b861385655953307e93c855bb25e735278b1b` |
| `ai/LlmEngine.kt` | `ebc30bf65642e0fcbeb3a7333dfa14a44682014e` |
| `gradle/libs.versions.toml` | `d6084666dd32c704bd532a34a60ef0f72dec59b0` |

