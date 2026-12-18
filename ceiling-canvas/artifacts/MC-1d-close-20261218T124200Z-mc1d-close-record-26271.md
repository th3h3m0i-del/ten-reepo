# MC-1d — bằng chứng đóng mốc

## Kết quả

- MC-1d.1 — Preview replay: PASS.
- MC-1d.2 — đồng bộ gate và công bố Preview: PASS.
- MC-1d-Close: PASS theo phạm vi hợp đồng và kiểm thử đã chạy.
- Cloud ref: refs/heads/main
- Local/Cloud HEAD tại GUARD: db1ed79f8ad4ab02a1ad4b5136b55dad7c8681ea
- Nhánh: main

## Bằng chứng kiểm thử

- `:proposal:testDebugUnitTest`: 52 test, 0 lỗi — kết quả runtime đã ghi nhận ở phiên MC-1d.1.
- `:app:testDebugUnitTest --rerun-tasks --no-daemon --console=plain`: 25 test, 0 lỗi, 0 bỏ qua.
- Build: BUILD SUCCESSFUL.
- Kiểm tra cuối phiên sửa test: VERIFY=PASS.
- Hai hồi quy MC-1d-Close:
  - Preview cũ bị từ chối khi EditorState đổi trong cùng project.
  - Race giữa chuyển project và publish Preview được tuần tự hóa.

## Source đối chiếu

- ProjectSessionGate.kt SHA256: 15c265b949bec666f3b1d8d9cd42dc6248d6b9bdc29ef269155777abc09a6e22
- ProjectSession.kt SHA256: 3b5c5ce90b996c25f42fba7421d8863506cf2b897f82a6b182bd896b236db8cc
- PreviewReplayEngine.kt SHA256: 42555c6185f85254ea92fb84a59af35f41e53129569ae571dadb728e907851f6
- PreviewReplayEngineTest.kt SHA256: eac5496d0d4bc4c3cb3ff0f73b61fec128dc834791c7dc7be28a7316583780f6
- ProjectSessionGateTest.kt SHA256: 1403a976a58506a4b5bfcd5293ef283b893dc8f2abc5b0f86a38cfa25fced25a
- Backup test trước sửa SHA256: cd1a30b8a190dd10fc84390e6fc5535fe7c4a5d8c7cafaa58859e4c246a9ea7b

## Bản chất lưu trữ

ProjectSession gọi ProjectManager.submit() theo kiểu không chặn. AutosaveCoordinator tiếp nhận trạng thái và ghi log/snapshot bất đồng bộ. Vì vậy trạng thái được công bố là Applied; không được xem là Persisted nếu chưa có xác nhận flush/lưu bền vững.

## Đường dẫn bằng chứng runtime

- Session log: /data/data/com.termux/files/home/None/tmp/ceiling-canvas/20261218T123442Z-mc1d-test-repair-20153/session.log
- App test log: /data/data/com.termux/files/home/None/tmp/ceiling-canvas/20261218T123442Z-mc1d-test-repair-20153/app-test.log
- Build log: /data/data/com.termux/files/home/None/tmp/android-build/build_20261218_193444_20284/build.log
- Backup test trước sửa: /data/data/com.termux/files/home/None/backup/ceiling-canvas/20261218T123442Z-mc1d-test-repair-20153/ProjectSessionGateTest.kt.pre

## Phạm vi

Không thay đổi CommandJson, Room, Scenario protocol hoặc semantics command.
Không sửa source production trong phiên sửa test cuối.
Không commit/push trong phiên ghi nhận này.
