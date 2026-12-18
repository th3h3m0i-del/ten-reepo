# Progress — Ceiling Canvas

> Sổ điều phối công việc. Chỉ ghi trạng thái hiện hành, mốc đã hoàn tất, bằng chứng quan trọng và bước kế tiếp. Quyết định kiến trúc nằm trong `Anchor.md`.

## 1. Trạng thái hiện hành

- Ngày cập nhật: 2026-12-18.
- Phiên cập nhật: `20261218T023217Z-notebook-sync-31376`.
- Repository: `~/ten-reepo`.
- Source root: `~/ten-reepo/ceiling-canvas`.
- Local branch đo tại runtime: `main`.
- Local HEAD đo tại runtime: `a807fa13c11a0573b7146fcb84d6de09f6d715f3`.
- Upstream đo tại runtime: `origin/main`.
- Remote đo từ Git config: `origin`.
- Merge ref đo từ Git config: `refs/heads/main`.
- Remote URL lấy từ Git config: `https://github.com/th3h3m0i-del/ten-reepo.git`.
- Cloud HEAD lấy bằng `git ls-remote` tại thời điểm GUARD: `a807fa13c11a0573b7146fcb84d6de09f6d715f3`.
- Local HEAD bằng Cloud HEAD tại GUARD.
- Số file tracked trong Source root đo tại runtime: 96.
- Source có 8 module; số file từng module được ghi trong Anchor mục 10.
- Người dùng xác nhận Cloud/Local đã đồng bộ và build thành công trước phiên này.
- Không có log build/test đính kèm trong phiên cập nhật sổ; không ghi số test hoặc kết luận test PASS từ lời xác nhận build.
- Git status trước EXECUTE và backup được lưu trong hồ sơ phiên.
- Bằng chứng HEAD lịch sử tại lần GUARD cập nhật sổ (notebook-update_20261217_091135_2hlsvU): `962e67ece516cee2515eddd04cf3df907a9d5929`; nhánh `main`; upstream `origin/main`.
- Bằng chứng GUARD lịch sử trước cập nhật MC-0 (mc0-close-fixed-20261217_100955-22764): nhánh `main`, HEAD `14e7096a426f4fa06731df837d1cda97a088d0d8`; SHA256 snapshot Git status baseline `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`. Đây là bằng chứng phiên hiện tại, không thay thế bản ghi lịch sử.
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

## 3. MC-0: khảo sát hợp đồng A/B

**Trạng thái: PASS**

MC-0 hoàn tất khảo sát source Cloud ở chế độ chỉ đọc. PASS xác nhận công việc khảo sát và phân loại hợp đồng, không có nghĩa các tính năng MC-1 đã tồn tại.

### Phạm vi đã khảo sát

- Hai đường đầu vào A/B và điểm hội tụ thành Proposal trung gian.
- Model, JSON tài liệu, ID, token, hình học và quan hệ cha/con.
- Command, codec lệnh, EditorState, undo/redo và khả năng dựng trạng thái tạm.
- Render, tọa độ thế giới, hit-test và cách xác định phạm vi nút.
- CanvasController, CanvasScreen, ProjectSession và ranh giới lưu trữ.
- LlmEngine, AiModule và ExportAnchorModule.

### Hợp đồng source đã xác minh

- Document schema hiện tại là 1; DocumentJson đọc/ghi Frame, Rect, Text và Token.
- NodeId chỉ chặn chuỗi rỗng; Document.validate kiểm tra ID trùng, ID dạng n<number> so với nextSeq và tham chiếu token.
- Command hiện có CreateNode, MoveNode, ResizeNode, SetPaint và DeleteNode.
- EditorState bất biến; execute trả trạng thái mới, giữ lệnh nghịch đảo và log. newId tăng nextSeq nhưng không tự ghi sự kiện.
- DrawList cộng dồn tọa độ cha/con sang tọa độ thế giới; hiện chưa cắt xén theo biên Frame.
- CanvasController và ProjectSession chưa cung cấp luồng nhập Scenario, Preview bất biến, xác nhận hoặc áp nhóm lệnh từ AI.
- LlmEngine hiện chỉ công khai load() và ask(prompt); chưa xác minh parser/lệnh gọi công cụ có cấu trúc.
- ProjectRepository lưu tài liệu gốc, event log và snapshot; fallback snapshot có thể làm mất lịch sử undo/redo.

### UNKNOWN được chuyển sang MC-1a

- Proposal trung gian dùng chung A/B.
- Context JSON và quy tắc chọn phạm vi ngữ cảnh.
- ASCII Renderer, quy tắc biểu diễn Frame/Rect/Text và chú giải.
- Scenario JSON có phiên bản, tên lệnh, arguments và bí danh ID.
- Giới hạn quyền, số lượng, kích thước và tham số.
- Quy tắc từ chối an toàn, lỗi giữa chuỗi lệnh và tính nguyên tử.
- Stale-state detection giữa Preview và lúc xác nhận.

Các UNKNOWN trên là phần chưa thiết kế hoặc chưa triển khai, không phải bằng chứng source đã có tính năng. MC-1a chỉ chốt hợp đồng, schema, ví dụ hợp lệ/không hợp lệ và quyết định tương thích; chưa sửa source.

MC-1b đến MC-1f chỉ bắt đầu theo thứ tự sau khi MC-1a được chốt và mốc trước PASS.

Không sửa source, không build, không đổi CommandJson hoặc Room trong MC-0.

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
- Hai notebook không lưu nhật ký phiên dài; bằng chứng chi tiết để trong `~/ten-reepo/ceiling-canvas/artifacts/` và dẫn đường dẫn từ đây khi cần.

## 7. Kết quả đọc source Cloud (read-only)

- Phiên đọc: `notebook-update_20261217_091135_2hlsvU`; repository `th3h3m0i-del/ten-reepo`, ref `main`.
- File đã đọc: `model/Document.kt`, `Nodes.kt`, `DocumentJson.kt`, `Ids.kt`, `Geometry.kt`, `Tokens.kt`; `commands/Command.kt`, `Commands.kt`, `EditorState.kt`, `CommandJson.kt`; `render/Viewport.kt`, `DrawList.kt`, `HitTest.kt`; `app/CanvasController.kt`, `CanvasScreen.kt`, `ProjectSession.kt`; `storage/ProjectRepository.kt`, `ProjectManager.kt`; `ai/LlmEngine.kt`, `AiModule.kt`; `export-anchor/ExportAnchorModule.kt`; `settings.gradle.kts`, `build.gradle.kts`, `gradle/libs.versions.toml`, `scripts/cc-build.sh`.
- Đã xác nhận các hợp đồng Document/Node/Token/Command/EditorState/Render/Storage được ghi trong Anchor.
- `Document` schema và `CommandJson` schema hiện đều là 1. Không đổi schema, codec lệnh hoặc Room trong phạm vi MC-TEXT-ASCII-v1.
- `cc-build.sh` có đường dẫn project mặc định lệch Source root; cần truyền `--project` rõ ràng khi build. Chưa chạy build/test trong phiên cập nhật sổ.
- Ghi chú lịch sử: lượt đọc source này chỉ đọc Cloud; quy tắc GUARD Cloud/Local hiện hành được định nghĩa tại Anchor.md.
- MC-0 đã hoàn tất khảo sát hợp đồng source ở mức đã xác minh; các điểm chưa triển khai/UNKNOWN được chuyển sang MC-1a, không xem là bằng chứng tính năng đã tồn tại.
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

- MC-1a: PASS. Hợp đồng `artifacts/MC-1a-contract.md` đã chốt.
- MC-1b.2: đã được duyệt phạm vi Proposal Model + Scenario Parser; chưa sửa source tại thời điểm cập nhật sổ.
- MC-1c: chưa bắt đầu.
- MC-1d: chưa bắt đầu.
- MC-1e: chưa bắt đầu.
- MC-1f: chưa bắt đầu.
- MC-0: PASS. Hoàn tất khảo sát hợp đồng source ở chế độ chỉ đọc; các điểm chưa triển khai/UNKNOWN được chuyển sang MC-1a, không xem là bằng chứng tính năng đã tồn tại.


<!-- SESSION-RULE-CLOUD-LOCAL-BOUNDARY-20261217 -->

## Quy tắc vận hành hiện hành

- Áp dụng hợp đồng Cloud/Local, GUARD Git động và quy trình SETUP → GUARD + GIT → EXECUTE → VERIFY + GIT → REPORT theo `Anchor.md`.
- Trước mọi công việc dự án, phải đọc mới nhất cả hai notebook trên Cloud qua GitHub API.
- Cloud chỉ đọc; Local là nơi thực thi. Người dùng chạy lệnh và cung cấp output.
- Local HEAD phải bằng Cloud HEAD lấy động từ remote/upstream hiện hành trước EXECUTE.
- Phân loại riêng staged, unstaged, untracked, ignored và conflict; đo baseline và backup trước khi ghi.
- FAIL dừng ngay; UNKNOWN không phải PASS. Không rollback hoặc tự chạy tiếp sau lỗi.
- Không tự đồng bộ, commit, push, fetch, pull, reset, clean, stash hoặc xóa dữ liệu.

<!-- END SESSION-RULE-CLOUD-LOCAL-BOUNDARY-20261217 -->


<!-- MC-1B2-PROGRESS-20261217 -->
## 9. Phiên kiểm kê ignored và chuẩn bị MC-1b.2

- Phiên kiểm kê Local: `20261217T082832Z-ignored-audit`.
- Kết quả runtime: SETUP PASS, GUARD + GIT PASS, INVENTORY COMPLETE.
- Local tại lần kiểm kê: nhánh `main`, HEAD `f1f893790418a86ffc421d9cffb2f567638e0d73`.
- Git status: 0 staged, 0 unstaged, 0 untracked, 0 conflict.
- Ignored: 2.350 file, 20.912.421 byte (19,94 MiB); 2.350/2.350 file đọc được metadata.
- Phân loại: 2.338 file trong các thư mục `build/`, 12 file trong `.gradle/`; không có nhóm ignored nằm ngoài hai nhóm này theo inventory.
- Không xóa, không dọn, không di chuyển và không sửa các file ignored.
- Kiểm thử nền trước đó: phiên `20261217T072455Z-548f0ace`, `BUILD SUCCESSFUL`, 126 test toàn dự án chạy, 0 lỗi. Đây không phải số test riêng của module `proposal`.
- Các task compile/test của `proposal` đã được gọi trong lượt build nền; không có báo cáo số test riêng của module.
- Cảnh báo build được ghi nhận tại `ai/src/debug/.../AiBench.kt` và `ToolSuite.kt`, liên quan giá trị trả về của `runCatching`; chưa thuộc phạm vi MC-1b.2.
- Source Cloud đã đọc: hợp đồng `artifacts/MC-1a-contract.md`; `proposal/StrictJson.kt`, `StrictJsonTest.kt`, `proposal/build.gradle.kts`; model và commands liên quan.
- Source ứng dụng chưa được sửa trong phiên kiểm kê.
- MC-1a: PASS. MC-1b.2: đã duyệt, chờ thực thi Local. MC-1b.3: chưa bắt đầu.
- Bước kế tiếp: tạo lệnh MC-1b.2 với SETUP → GUARD + backup → EXECUTE → VERIFY + GIT → REPORT. Chỉ thêm Proposal Model, Scenario Parser và test; không đụng Validator, Preview, UI, Storage hoặc Gradle.
- Quy tắc Cloud/Local hiện hành: xem Anchor.md; mọi lần thực thi phải GUARD HEAD Cloud/Local động.
<!-- MC-1B2-PROGRESS-20261217 -->


## 10. Trạng thái hiện hành sau đối chiếu source MC-1b.2

- Phiên cập nhật notebook: `20261218T023217Z-notebook-sync-31376`.
- Ngày UTC: 2026-12-18.
- Local branch: `main`; upstream: `origin/main`.
- Local HEAD và Cloud HEAD tại GUARD: `a807fa13c11a0573b7146fcb84d6de09f6d715f3`.
- Cloud ref: `refs/heads/main`.
- Source root có 8 module; số file tracked đo động: 96.
- Cloud/Local HEAD khớp tại GUARD; Source root không có thay đổi tracked hoặc untracked trước khi cập nhật hai notebook.
- Người dùng xác nhận source đã đồng bộ và build thành công.
- Phân loại bằng chứng build: xác nhận của người dùng; chưa có log build/test trong phiên này, do đó không ghi số test và không suy diễn test PASS.

### MC-1b.2 — Proposal Model + Scenario Parser

- Trạng thái source: đã có trên Cloud và được đối chiếu trực tiếp.
- File chính:
  - `proposal/src/main/kotlin/dev/bosz/ceilingcanvas/proposal/Proposal.kt`
  - `proposal/src/main/kotlin/dev/bosz/ceilingcanvas/proposal/StrictJson.kt`
  - `proposal/src/main/kotlin/dev/bosz/ceilingcanvas/proposal/ScenarioParser.kt`
- File test:
  - `proposal/src/test/kotlin/dev/bosz/ceilingcanvas/proposal/ProposalTest.kt`
  - `proposal/src/test/kotlin/dev/bosz/ceilingcanvas/proposal/ScenarioParserTest.kt`
  - `proposal/src/test/kotlin/dev/bosz/ceilingcanvas/proposal/StrictJsonTest.kt`
- Module `:proposal` đã được include trong `settings.gradle.kts`; phụ thuộc `:model`, `:commands`, JUnit.
- Build: thành công theo xác nhận của người dùng.
- Test riêng module: UNKNOWN do chưa có báo cáo số test trong phiên.
- Không sửa source trong phiên cập nhật notebook này.

### Phân chia MC-1b.2 / MC-1b.3

- MC-1b.2: Proposal Model + StrictJson + Scenario Parser + test source.
- Parser chỉ xử lý cú pháp, cấu trúc, trường đóng, kiểu và chuyển đổi số.
- MC-1b.3: Validator kiểm tra Context, ID, alias, thứ tự tham chiếu, parent, token và mô phỏng trạng thái tài liệu sau từng operation; kiểm tra `Document.validate()`.
- Không chuyển logic Validator vào Parser.
- Không thay đổi `CommandJson`, Room, Storage, UI hoặc Preview trong phạm vi MC-1b.2.

### Trạng thái và bước tiếp theo

| Mốc | Trạng thái |
|---|---|
| MC-0 | PASS theo hồ sơ |
| MC-1a | PASS theo hợp đồng đã chốt |
| MC-1b.2 | Source có; build thành công theo xác nhận người dùng; test count UNKNOWN |
| MC-1b.3 | Chưa xác nhận triển khai; bước tiếp theo |
| MC-1c | Chưa bắt đầu |
| MC-1d | Chưa bắt đầu |
| MC-1e | Chưa bắt đầu |
| MC-1f | Chưa bắt đầu |

- Tiếp theo: khảo sát đúng phạm vi Validator MC-1b.3 trên Cloud; không khảo sát lại Proposal/Parser đã có đủ bằng chứng.
- Chỉ triển khai sau khi xác định hợp đồng, dependency, test và phạm vi file.
- Không build lại MC-1b.2 chỉ để lặp thao tác đã thành công; chỉ chạy test bổ sung nếu cần bằng chứng còn thiếu.
- Bản ghi này supersedes trạng thái khởi động MC-1b.2 cũ trong các mục lịch sử bên trên.

<!-- MC-1B3-CLOSE-MC1C-STATE-20261218 -->
## 11. Trạng thái hiện hành — 2026-12-18

### MC-1b — Parser + Validator

- Trạng thái: **PASS theo phạm vi module `proposal`**.
- Local runtime test session: `validator-repair_20261218T041326Z_8gdfT3`.
- Lệnh test: `:proposal:testDebugUnitTest --rerun-tasks --no-daemon --console=plain`.
- Kết quả: `BUILD SUCCESSFUL`; 38 test chạy, 0 failed, 0 errored.
- Ba test giới hạn candidate được xác nhận có mặt: node limit, Frame depth limit, Context JSON byte limit.
- Source verification: `SOURCE_BLOCK=PASS`, `SOURCE_SNAPSHOT=PASS`, `VERIFY=PASS`, `RESULT=PASS`.
- File source thay đổi trong phiên sửa Validator: `proposal/src/main/kotlin/dev/bosz/ceilingcanvas/proposal/ProposalValidator.kt`. Test source không đổi trong phiên đó.
- Bằng chứng trên chỉ xác nhận module `proposal`; không suy rộng thành full Android app build hoặc UI test.

### GUARD đồng bộ và khảo sát Local cho MC-1c

- Session khảo sát: `20261218T052252Z-mc1c-survey-30773`.
- Local branch: `main`; upstream: `origin/refs/heads/main`.
- Local HEAD và remote HEAD tại GUARD: `faa28517d849a2419557cc9c920ce812485a1413`.
- Git status trước/sau khảo sát không đổi; working tree sạch tại thời điểm khảo sát.
- `SOURCE_MODIFIED_BY_SCRIPT=NO`; `VERIFY=PASS`, `RESULT=PASS`.
- Bằng chứng lưu tại `~/None/tmp/ceiling-canvas/20261218T052252Z-mc1c-survey-30773/`.
- Cloud source được đối chiếu tại commit `faa28517d849a2419557cc9c920ce812485a1413`; `ProjectSession` nằm trong `app/.../canvas/ProjectSession.kt`, nhưng MC-1c không cần phụ thuộc module `app`.

### MC-1c — Preview + stale-state

- Trạng thái: khảo sát Cloud/Local hoàn tất; thiết kế triển khai đang chờ chốt.
- Phạm vi dự kiến: module `proposal`; Preview payload bất biến; snapshot `projectId` + toàn bộ `EditorState`; freshness so sánh cấu trúc toàn state; lifecycle hủy/stale/tiêu thụ một lần; kiểm thử không làm đổi state gốc.
- Chưa sửa source MC-1c, chưa build MC-1c.
- Bước tiếp theo: chốt thiết kế defensive snapshot và lifecycle; sau đó mới tạo lệnh triển khai riêng khi được duyệt.
- MC-1d giữ trách nhiệm xác nhận và công bố candidate qua command; MC-1e giữ Context Exporter/ASCII Renderer; MC-1f giữ UI và luồng đầu cuối.

<!-- MC1C-CLOSE-MC1D-DESIGN-20261218 -->

## MC-1c — đóng mốc theo runtime và MC-1d tiếp theo

- Phiên cập nhật notebook Local: `20261218T093607Z-mc1d-preflight-26013`.
- Cloud ref tại GUARD: `refs/heads/main`; Cloud HEAD: `e15f7618e4f375e68967e19e306765f6a5ccd27a`.
- Local branch tại GUARD: `main`; Local HEAD đã khớp Cloud HEAD trước khi cập nhật.
- MC-1c payload session: `mc1c-payload_20261218T075829Z_18219`.
- Test module `proposal`: 47 chạy, 0 failed, 0 errors, 0 skipped; `BUILD SUCCESSFUL`.
- Ba file MC-1c đã được đồng bộ lên Cloud theo xác nhận và dữ liệu đối chiếu.
- MC-1c: PASS trong phạm vi module `proposal`; không suy rộng thành Android app/UI/device test.
- Anchor hiện lưu quyết định kiến trúc MC-1d.1 replay và MC-1d.2 atomic publish.
- Bước kế tiếp: khảo sát Local runtime/build environment đúng phạm vi MC-1d; chưa sửa source ứng dụng trong phiên này.
- Sau khảo sát: triển khai MC-1d.1 trong `proposal`, kiểm thử riêng; chỉ khi PASS mới triển khai MC-1d.2 trong `app`.
- Không commit/push/fetch/pull/reset/clean/stash/rollback hoặc xóa dữ liệu.

## 12. MC-1d — đóng mốc theo bằng chứng runtime

- Trạng thái: **PASS** trong phạm vi MC-1d.1 replay và MC-1d.2 atomic publish.
- MC-1d.1: `:proposal:testDebugUnitTest` — 52 test, 0 lỗi; replay từ baseState, cấp ID CreateNode, đối chiếu toàn bộ EditorState và từ chối lỗi/candidate mismatch.
- MC-1d.2: `:app:testDebugUnitTest --rerun-tasks --no-daemon --console=plain` — 25 test, 0 lỗi, 0 bỏ qua; BUILD SUCCESSFUL.
- Hai hồi quy đóng mốc: stale Preview sau khi EditorState đổi trong cùng project; race giữa chuyển project và publish Preview.
- Phiên kiểm thử cuối: `20261218T123442Z-mc1d-test-repair-20153`; VERIFY=PASS.
- Local branch tại GUARD: `main`; Local HEAD và Cloud HEAD: `db1ed79f8ad4ab02a1ad4b5136b55dad7c8681ea`.
- Source test sửa trong phiên cuối: `app/src/test/kotlin/dev/bosz/ceilingcanvas/canvas/ProjectSessionGateTest.kt`; thay đổi đầu vào test từ pan viewport sang addRect làm đổi EditorState.
- Không coi Applied là Persisted: submit tự lưu là bất đồng bộ, chưa có xác nhận lưu bền vững trong thao tác publish.
- Báo cáo chi tiết: `ceiling-canvas/artifacts/MC-1d-close-20261218T124200Z-mc1d-close-record-26271.md`.
- MC-1d không thay đổi CommandJson, Room, Scenario protocol hoặc semantics command.
- Bước tiếp theo: khảo sát và chốt phạm vi MC-1e (Context Exporter + ASCII Renderer); chưa sửa source MC-1e trong phiên này.


<!-- MC-1E-CLOSE-20261218 -->
## MC-1e — đóng mốc theo runtime và đồng bộ Cloud (2026-12-18)

### MC-1e.2a — ASCII Renderer

- Local runtime session: `mc1e2a-20261218T132706Z-18145`.
- Guard: Local HEAD bằng Cloud HEAD tại thời điểm chạy; build tool `ab-build.sh --check --profile max-latest` PASS.
- Tạo mới đúng hai file:
  - `export-anchor/src/main/kotlin/dev/bosz/ceilingcanvas/exportanchor/AsciiRenderer.kt`
  - `export-anchor/src/test/kotlin/dev/bosz/ceilingcanvas/exportanchor/AsciiRendererTest.kt`
- Test task: `:export-anchor:testDebugUnitTest --rerun-tasks --no-daemon --console=plain`.
- Kết quả: `BUILD SUCCESSFUL`; 23 test, 0 failures, 0 errors, 0 skipped.
- SHA-256 source: `AsciiRenderer.kt` = `a37811661a6bd3bde8eca4bea653b37819771587bc6d063f507c01d0a2e24dd9`; `AsciiRendererTest.kt` = `f23fca91aed2e5279e35ad98ac55110200100d6d775c233e97933c21229174b9`.
- `ContextExporter.kt` giữ SHA-256 `b1e338b5d1a79c3cd96f2709a4583b0193efb0f596397f235d611dcf29bb30e4`; `ContextExporterTest.kt` giữ SHA-256 `be886836669bd952027e0515c722781564f57ba24051d7614c85835f40cce003`.
- Git post guard: đúng hai file trên ở trạng thái untracked tại cuối phiên triển khai; không file hiện hữu nào bị sửa.
- Người dùng đã chạy GIIT push thành công; Cloud xác nhận commit đồng bộ là `5119446875ab7104a80656250cf24af49f77610c`.
- Kết luận: MC-1e.2a PASS ở phạm vi source + unit test + kiểm tra phạm vi module. Không suy rộng thành app build hoặc UI/device test.

### MC-1e — trạng thái tổng hợp

- MC-1e.1 Context Exporter: đã triển khai và test module thành công trong phiên trước.
- MC-1e.2a ASCII Renderer: PASS theo bằng chứng trên.
- Hai lõi xuất Context và ASCII đã có trên Cloud; chưa tích hợp thành thao tác UI.
- MC-1e PASS theo phạm vi module `export-anchor`.

### MC-1f — bước tiếp theo

- Trạng thái: chưa bắt đầu triển khai; chờ preflight.
- Cloud source đã đọc: `CanvasScreen.kt`, `CanvasController.kt`, `ProjectSession.kt`, `ProjectSessionGate.kt`, `ContextExporter.kt`, `AsciiRenderer.kt`, `ScenarioParser.kt`, `ProposalValidator.kt`, `Preview.kt`, `PreviewReplayEngine.kt`, module build files và hợp đồng `MC-1a-contract.md`.
- Kiến trúc hiện có đủ các lớp lõi Parser → Validator → Preview → Replay → Apply gate. `CanvasScreen.kt` chưa có UI xuất/nhập/preview/xác nhận.
- Preflight Local tiếp theo: xác minh repo/HEAD/Git status; build tooling và phiên bản Compose đang dùng; API clipboard/dialog/text input hiện có; trạng thái compile/test nền của `:app`; các file và API Local đúng với Cloud.
- Sau preflight, chốt UX và danh sách file MC-1f. Chỉ sửa source sau khi người dùng duyệt phạm vi triển khai.
- Không sửa `CommandJson`, Room hoặc Storage protocol; không tích hợp AI network; không coi `APPLIED` là `PERSISTED`.

<!-- END MC-1E-CLOSE-20261218 -->
