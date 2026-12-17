<!-- CANONICAL_WORKSPACE_STATUS_BEGIN -->
## Trạng thái chuẩn hiện hành — 2026-12-16

- Repository root Local: `/data/data/com.termux/files/home/ten-reepo`.
- Project/source root Local: `/data/data/com.termux/files/home/ten-reepo/ceiling-canvas`.
- Repository Cloud: `th3h3m0i-del/ten-reepo`, nhánh `main`.
- Project root Cloud: `ceiling-canvas/`.
- Notebook Cloud: `ceiling-canvas/Anchor.md` và `ceiling-canvas/Progress.md`.
- Notebook Local: `/data/data/com.termux/files/home/ten-reepo/ceiling-canvas/Anchor.md` và `/data/data/com.termux/files/home/ten-reepo/ceiling-canvas/Progress.md`.
- Cloud HEAD tại lần đối chiếu API: `c9bcbab2d35fe30e7f8c09edbcab3d40caa0f465`.
- Cloud Anchor blob: `1928ae9fa8e0a4b7a17d48dc37b479ea8812062b`.
- Cloud Progress blob: `335aa695aeac75b36dd8a60cd60bd633bbcf401b`.
- Cloud GitHub là nguồn sự thật để AI tra cứu trạng thái và nội dung dự án.
- Local là workspace để khảo sát, tạo lệnh và thao tác theo phạm vi đã duyệt.
- Không suy ra Cloud và Local đã đồng bộ chỉ vì một bên vừa thay đổi; phải đối chiếu lại bằng API.
- Source project hiện hành là `/data/data/com.termux/files/home/ten-reepo/ceiling-canvas`, không phải repository root `/data/data/com.termux/files/home/ten-reepo`.
- Các đường dẫn `~/ceiling-canvas` và nhận định thư mục trống/chưa có Git trong ghi chép cũ là dữ liệu lịch sử; không dùng làm trạng thái hiện hành.
- Trước mỗi công việc, AI phải đọc cả hai notebook trên Cloud `main`; sau đó mới khảo sát Local.
- Trước thao tác Local, phải đo lại realpath, branch, HEAD, Git status, dữ liệu ngoài Git và SHA baseline.
- Chỉ sửa đúng phạm vi được duyệt; backup trước khi ghi; verify nội dung, diff và dữ liệu bảo toàn.
- Không ghi SHA256 của chính hai notebook vào nội dung Anchor.

## Quy tắc vận hành Cloud / Local

1. Cloud `th3h3m0i-del/ten-reepo`, nhánh `main`, là nguồn tra cứu sự thật của AI.
2. Mỗi lượt làm việc phải đọc Cloud `ceiling-canvas/Anchor.md` và `ceiling-canvas/Progress.md` trước khi suy luận, lập kế hoạch hoặc sinh lệnh.
3. Local repository root là `/data/data/com.termux/files/home/ten-reepo`; project/source root là `/data/data/com.termux/files/home/ten-reepo/ceiling-canvas`.
4. Trước khi sửa Local, khảo sát trạng thái thực tế và đối chiếu baseline Cloud; nếu baseline lệch hoặc không xác minh được thì dừng.
5. Backup đúng phạm vi trước khi ghi; ghi nguyên tử; kiểm tra diff, nội dung, SHA256 và trạng thái Git sau sửa.
6. Bosz tự thao tác quy trình commit/đồng bộ tự động. AI không tự chạy commit, push hoặc GIIT; không tuyên bố Cloud đã cập nhật khi chưa đọc lại Cloud API.
7. Sau khi Bosz đồng bộ, AI đọc lại cả hai notebook trên Cloud để xác minh nội dung và commit mới.
8. Không tự reset, clean, stash, rollback hoặc xóa dữ liệu.

<!-- CANONICAL_WORKSPACE_STATUS_END -->

# Anchor — ceiling-canvas

- Source realpath: `/data/data/com.termux/files/home/ceiling-canvas` (mới tạo, trống, chưa có Git)
- Active realpath: `/data/data/com.termux/files/home/None/active/ceiling-canvas`
- Backup realpath: `/data/data/com.termux/files/home/None/backup/ceiling-canvas`
- Tmp realpath: `/data/data/com.termux/files/home/None/tmp/ceiling-canvas`
- Công cụ build: `/data/data/com.termux/files/home/android-build` (Git `main` @ `15a8d7c`, sạch, xác minh 2026-12-15), gọi qua `bin/ab-build.sh`
- Cập nhật: 2026-12-16 14:13:05 +0700 (session m9c-close-20261216_141305)

## 1. Mục tiêu & phạm vi

Ceiling Canvas (tên tạm): app Android native cá nhân, không phát hành, chạy hoàn toàn local trên Xiaomi 15T Pro. Là trình thiết kế UI/UX trên canvas vô hạn kiểu Figma để làm giao diện cho app Android khác. AI chạy trên máy nhận prompt tiếng Việt, sinh lệnh có cấu trúc để thao tác thiết kế; người dùng không làm thủ công (chỉ chọn, di chuyển nhẹ, zoom, undo để sửa lỗi).

- Xây từ số 0. Không dùng lại dự án cũ hay có sẵn trên máy.
- Đầu ra ưu tiên: gói neo UI/UX tối đa 2 file: `UIUX-ANCHOR.md` (đứng một mình, đầy đủ cấu trúc) và `UIUX-ANCHOR.json` (bản chính xác cho máy đọc). Token theo chuẩn DTCG 2025.10. Bộ xuất là hàm tất định, không do AI sinh.
- Ngoài phạm vi: cộng tác thời gian thực, đăng nhập/đám mây, phát hành cửa hàng, plugin, iOS/web.

## 2. Quyết định đã chốt (Bosz, 2026-12-15)

1. Engine AI chính: LiteRT-LM; ML Kit Prompt (AICore) là phương án phụ, cả hai sau giao diện `LlmEngine`.
2. Mô hình đầu tiên: Gemma 4 E2B.
3. DI: truyền tham số tay ở v0.1; cân nhắc Metro sau.
4. Ink/công cụ bút: không đưa vào v0.1.
5. Giọng nói: để sau v0.1.
6. Gradle: giữ 9.9.3 tới sau lần build thành công đầu tiên (9.9.4 đã có).
7. minSdk 37, targetSdk 37.
8. Khung thiết kế mặc định 394x853 dp, kèm vài khung cỡ khác.
9. Hiển thị: tối ưu cho 120 Hz, chịu được 144 Hz.
- Kiến trúc: AI chỉ phát lệnh; mọi sửa đổi đi qua hàng lệnh (undo/redo, log, phát lại). Module dự kiến: model, commands, render, export-anchor, storage, ai, app. Package tạm: `dev.bosz.ceilingcanvas`.

## 3. Thư viện đã chọn (nhóm A, đã đo trên Maven/trang chính thức ngày 2026-12-15)

Kotlin 2.5.0, AGP 9.5.3, KSP 2.3.15, Compose BOM 2026.12.00 (ui/foundation/animation 1.13.1), Material3 1.5.0, Navigation3 1.2.2, Lifecycle 2.11.1, Activity 1.13.0, Room 3 3.0.3 (không dùng Room 2.x), DataStore 1.3.0, kotlinx-serialization 1.13.0, coroutines 1.11.0, collections-immutable 0.5.2, graphics-shapes/graphics-path 1.1.0, Coil 3.7.0, litertlm-android 0.20.1 (ghim cứng; GitHub có v0.20.2 nhưng Maven chưa có).
- Nhóm B (thử rồi quyết): ML Kit genai-prompt 1.0.0, genai-speech-recognition (chỉ 1.0.0-beta1), Ink 1.0.0, window 1.5.1, Metro 1.6.1.
- Nhóm C (theo dõi): A2UI alpha, appfunctions 1.0.0, Room 3.1.0 alpha, Material3 1.6 alpha, Navigation3 1.3 alpha, AGP 9.6 alpha, Roborazzi.
- Cấu hình Gradle dự kiến cho project (chưa áp dụng): heap ~3g, MaxMetaspaceSize 1g, parallel=false, workers.max=4, caching=true, kotlin.incremental=true.

## 4. Máy đã đo (adb 192.168.1.95:5555, IP LAN có thể đổi nên dò động)

Xiaomi 2506BPN68G (klimt_global), Android 17 (API 37), SoC MT6991, kernel trang 4 KB. GPU Mali: Vulkan 1.2 + OpenCL. Màn 1280x2772, mật độ 520 (~394x853 dp), hỗ trợ 60/90/120/144 Hz. RAM 11.5 GB, `MemAvailable` ~4.2 GB (đo lúc chạy), ZRAM bật. Máy khai báo cờ AICORE_MT và AICORE_MT_MT6991; gói AICore và Google Play Services có cài. Thư viện NPU MediaTek có ở /vendor/lib64.

## 5. Toolchain đã xác minh

OpenJDK 21.0.13.1, Gradle 9.9.3 (Termux), compileSdk 37.2, build-tools 37.0.0, NDK 28.2.13676358. SDK/NDK đã vá ARM64 Hybrid (kiểm kiến trúc 7 binary ngày 2026-12-15). `ab-build.sh --check`: PASS.

## 6. Giới hạn chưa rõ (UNKNOWN)

- Trạng thái dùng được của Gemini Nano/AICore cho app: chưa biết, phải gọi hàm kiểm tra trong app.
- Tốc độ LiteRT-LM + Gemma trên GPU Mali; NPU MediaTek có dùng được qua LiteRT hay không.
- Chất lượng hiểu prompt tiếng Việt của mô hình nhỏ.
- Hành vi nhiệt khi chạy LLM kéo dài (nhiệt hiện tại bình thường, số đọc ~81.8 độ C đồng loạt nhiều cảm biến đáng ngờ).
- Metro 1.6.1 với Kotlin 2.5.0 + AGP 9 built-in Kotlin: chưa thử.
- Nhận giọng nói tiếng Việt qua ML Kit (beta) hoặc qua mô hình: chưa thử.

## 7. Bằng chứng

Log khảo sát: `~/None/tmp/android-build/survey5-XR1Sb7`, `survey6-MdpJEH`, `survey7-z6UPmT` (Maven, SDK sync, adb). Log phiên setup: `/data/data/com.termux/files/home/None/tmp/ceiling-canvas/setup-20261215_225438-7DH8du`.

## 8. Bản đồ file & SHA256 source cốt lõi (cập nhật 2026-12-15 23:14:15 +0700, session ccbuild-20261215_231415)

| File | SHA256 |
| :--- | :--- |
| `scripts/cc-build.sh` | `cf36c3652f2895dd71e757c9c2d7a448a29153d3e0ac05eb2080b1a5209b3a7d` |

- `scripts/cc-build.sh`: build chuẩn, gọi `/data/data/com.termux/files/home/android-build/bin/ab-build.sh` (ghim HEAD `15a8d7c` cùng SHA256 của `bin/ab-build.sh` và `lib/common.sh`). Chế độ: check, test, debug, install, smoke, all. Mã thoát: 0 PASS, 1 FAIL, 3 UNKNOWN, 2 sai cách dùng. Log phiên: `~/None/tmp/ceiling-canvas/build_*/` (run.log, summary.env). Catalog dự kiến dùng khóa: agp, kotlin, ksp, composeBom, material3, navigation3, lifecycle, activity, room3, datastore, serialization, coroutines, collectionsImmutable, coil, litertlm.
- Giới hạn: mới kiểm cú pháp, mã thoát khi dùng sai, và chế độ `check` (kết quả UNKNOWN vì chưa có khung project). Các chế độ test, debug, install, smoke chưa chạy lần nào.

## 9. Khung project 3a-1 (cập nhật 2026-12-15 23:20:43 +0700, session skel3a1-20261215_232043)

| File | SHA256 |
| :--- | :--- |
| `.gitignore` | `ca4f7247e76e9caa0f1aed8229e91592a260282a176de2c91905dfc679c88652` |
| `settings.gradle.kts` | `c6ca0304b267622ae761307b21bc316f649b80bba81ecd366c32b844242fc908` |
| `build.gradle.kts` | `2c691300e9557d97b46957cb76201ec9ba252ac61b08d0b058a85408684d2d74` |
| `gradle.properties` | `c219d47b11fcd1df6baf07662818772c3fe7750286cef83288582a2f0f459b7e` |
| `gradle/libs.versions.toml` | `9f1d7f805258d7e56221e559d480f35d69334dbfa3e6fe1013308785321484c6` |
| `app/build.gradle.kts` | `f31a107c2d514bd9896e757293aaf8b67bcd85d659c0a40ff0cbc586cdc9746c` |
| `app/src/main/AndroidManifest.xml` | `757f557d30aea9e711654424d38d39fcb5d8263effddabcf7862949505c31822` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/MainActivity.kt` | `1945ce427bbbf565f92a0635e77654fc4bc59acbe47a7fca0470f193ec1a650c` |
| `scripts/cc-build.sh` | `cf36c3652f2895dd71e757c9c2d7a448a29153d3e0ac05eb2080b1a5209b3a7d` |

- Module: app, model, commands, render, export-anchor, storage, ai (thư viện Android, minSdk 37, compileSdk 37.2, Kotlin tích hợp AGP 9, không dùng plugin kotlin.android). Test: JUnit 4.13.2 (đo từ Maven Central lúc ghi). Git: nhánh main, CHƯA commit.
- Catalog [versions] đủ 15 khóa mà cc-build.sh kiểm; [libraries] chỉ khai báo phần 3a dùng. Room 3, KSP, LiteRT-LM chưa dùng (giai đoạn 3b). Chưa có abiFilters (sẽ thêm ở 3b cùng LiteRT-LM).
- Bằng chứng: cc-build.sh check trả PASS (15/15 khóa catalog khớp, gradle.properties khớp). Cú pháp Kotlin/Gradle chưa biên dịch.

## 10. Kết quả build 3a-2 (cập nhật 2026-12-15 23:33:32 +0700, session verify3a2-20261215_233332)

- `cc-build.sh all` PASS (check, test, debug, install, smoke). Phiên build: `/data/data/com.termux/files/home/None/tmp/ceiling-canvas/build_20261215_232451_lwD7BS`.
- Debug APK: `/data/data/com.termux/files/home/ceiling-canvas/app/build/outputs/apk/debug/app-debug.apk` (33494192 byte), SHA256 `5cb4bef9977a0365277607cf91cc1762df56d3475597ab045ac4356a1f1eb08a`.
- Unit test: 6 chạy, 0 lỗi. Khởi động nguội trung vị: 359 ms (ngưỡng đề xuất 500 ms, chỉ cảnh báo).
- ABI trong APK hiện có: arm64-v8a armeabi-v7a x86 x86_64 . Cần giới hạn về arm64-v8a ở giai đoạn 3b (kiểm thư viện native kéo theo).
- Source không đổi sau build (baseline 34 file), git vẫn chưa commit, android-build nguyên vẹn.

## 11. Quy ước Git và mốc (cập nhật 2026-12-15 23:44:04 +0700, session m0m1-20261215_234404)

- Quy ước (Bosz chốt 2026-12-15): tự commit ngay khi một mốc nhỏ hoặc lớn VERIFY PASS, không đợi đủ bộ. FAIL hoặc UNKNOWN thì không commit, không rollback. Không push. Danh tính repo-local: Bosz <bosz@localhost>. Thông điệp tiếng Anh dạng chore/feat.

| Mốc | Commit | Nội dung |
| :--- | :--- | :--- |
| M0 | `45b1b0f` | Khung 3a đã build PASS (7 module, catalog, cc-build.sh) |
| M1 | `eec274b` | 3b-1: Room 3 + KSP trong :storage (CanvasDatabase, ProjectDao, ProjectEntity, factory) |

## 12. SHA256 file đổi/mới ở M1

| File | SHA256 |
| :--- | :--- |
| `gradle/libs.versions.toml` | `677e93376599ae975d6c5eab23d15c58df7169aae2d70705c8ff992cc3387576` |
| `build.gradle.kts` | `c73b81f474e41e1c6c8723bcb0355ed3b7ab22f07bde3b37ee9ac326f49cc3a0` |
| `storage/build.gradle.kts` | `0d823ab99458263e56652bf6f9ad7a0c5c7db622bce478150a3574891d0a81bb` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/ProjectEntity.kt` | `0553613e705d215b3f9a4bc3b5e29a1a820aabcd7f3f78e9ccfc09e379999348` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/ProjectDao.kt` | `79f3c7bd408ad344a8a69366a3a000de44da21e3d7071594d7ca457703d77a25` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/CanvasDatabase.kt` | `98c331d41833e029d906c98b2838e364f5913984d875abb0dc5efba08d070857` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/CanvasDatabaseFactory.kt` | `cced2eccd75f6274913bda96cab353413a8d19be351196dd46e85f4e38eb0a36` |

- Bằng chứng: cc-build.sh all PASS (6 test 0 lỗi, khởi động nguội trung vị 335 ms), APK debug SHA256 3ab3365ba8b26cd6f9cd1676bf4163949615c6079968616bad72b0362bcc01d6. KSP đã sinh CanvasDatabase_Impl. androidx.sqlite sqlite-framework = 2.7.1 (đo từ Google Maven). exportSchema=false, chưa dùng Room Gradle plugin (bật khi database thật sự ra đời).
- Chưa kiểm chứng: mở và ghi database Room 3 trên máy thật (factory mới compile, chưa chạy).

## 14. ui-auto thay uiautomator (cập nhật 2026-12-16 00:02:30 +0700, session uiauto-note-20261216_000230)

- Quyết định (Bosz, 2026-12-16): dùng ui-auto thay uiautomator cho bước kiểm UI của smoke. Không tạo Anchor/Progress riêng cho ui-auto; hiểu biết ghi tại đây.
- Nguồn: `/data/data/com.termux/files/home/ui-auto` (git `cd02e08`, sạch), lệnh `ui-auto` là liên kết tới `ui-auto/bin/ui-auto`. Căn cứ: đọc README.md, bin/ui-auto, core/device.py, core/yadb_driver.py, core/gc_cleanup.py (lúc 2026-12-15 23:58). **Chưa chạy lệnh con nào của ui-auto trong dự án này**; cập nhật mục này khi có bằng chứng chạy thật.
- Chẩn đoán lỗi cũ: `uiautomator dump /dev/tty` không đưa XML ra stdout (chỉ in dòng thông báo); cách đúng làm dự phòng là `adb exec-out uiautomator dump /dev/stdout` (đã thấy chạy được, 2026-12-15 23:55).
- Tùy chọn toàn cục đặt TRƯỚC lệnh con: `--serial`, `--front`, `--allow-locked`, `--keep-debug`, `--no-yadb`, `--secure`, `--langs`, `--ocr-width`, `--toast-wait`.
- `find`: JSON ra stdout, thoát 0 nếu `found` true, thoát 1 nếu không; trường dùng: `found`, `match.center`, `match.source` (fused/tree/vision_ocr). Mặc định `--scroll 4` (tự cuộn/vuốt tối đa 4 lần khi chưa thấy chữ), nên trong build phải đặt `--scroll 0` sau khi xác nhận nghĩa của 0.
- `scan`: JSON gồm `ok`, `stats` (raw_tree, final_count, tree_driver, vision_driver, t_*_ms), `label_fp`, `scrollables`, `nodes` (bỏ khi `--summary`). `assert-a11y --min-dp N`: JSON `ok`, `clickable_count`, `small_lt_min_dp`, `unlabeled`; thoát 0 khi không có vùng chạm nhỏ hơn N dp và không có nút thiếu nhãn.
- Lỗi (thiết bị, màn hình tắt/khóa): in `{"ok": false, "error": ...}`, thoát 1; màn hình tắt hoặc khóa là lỗi trừ khi có `--allow-locked`.
- Cây giao diện: YADB `-layout` vào tệp tạm `/data/local/tmp/uiauto_<sid>*` rồi cat và xóa; dự phòng `uiautomator dump <tệp>` rồi cat. Ảnh chụp: `exec-out screencap -p` vào RAM, OCR tesseract vie+eng. Dọn rác: chỉ `/data/local/tmp/uiauto_*` và `~/None/tmp/ui-auto/<sid>`, không chạm `/data/local/tmp/yadb`.
- `--front` đưa Termux về foreground sau lệnh. `doctor` có đọc clipboard của máy (YADB `-readClipboard`, chờ toast mặc định 4.2 s): KHÔNG dùng trong luồng build.
- Môi trường (đo 2026-12-15 23:55): lxml, cv2, numpy, PIL đủ; tesseract 5.5.5 có eng và vie; YADB có tại /data/local/tmp/yadb (14523 byte).
- Chưa kiểm chứng: nghĩa của `--scroll 0`, so khớp chữ (hoa/thường, chính xác hay chứa), thời gian một lần `find` trên máy này, hành vi khi OCR chậm.

## 15. cc-build.sh v3 và xác nhận ui-auto (cập nhật 2026-12-16 00:06:26 +0700, session m2ui-20261216_000626)

- SHA256 mới của `scripts/cc-build.sh`: `d83c46f141c8d39379d3e7688eb4d51fa8dfbe55f669b5640adbfe0e11066ab2` (thay cho mục 8 và mục 13). Commit M2 `2b62483`.
- Đã kiểm chứng bằng chạy thật (2026-12-16): `ui-auto --serial <thiết bị> find --text "Ceiling Canvas" --exact --scroll 0` thấy chữ với nguồn tree/fused; `--scroll 0` = chụp đúng 1 lần, không vuốt (đối chứng âm: tìm chữ không tồn tại ra found=false, scrolls_done=0, thoát 1). `--exact` được chọn vì chế độ không exact có so khớp mờ (độ giống >= 0.80).
- GC của ui-auto sạch sau khi chạy (tmp và /data/local/tmp như cũ). Dự phòng khi ui-auto lỗi: `adb exec-out uiautomator dump /dev/stdout`. `summary.env` có dòng `UI_CHECK=<driver>:<nguồn>`.
- Không in `visible_sample` của ui-auto vào log (có thể chứa chữ của ứng dụng khác).

## 16. Mốc M2, M3 và 3b-2 (cập nhật 2026-12-16 00:20:03 +0700, session m3-final-20261216_002003)

| Mốc | Commit | Nội dung |
| :--- | :--- | :--- |
| M2 | `2b62483` | cc-build.sh v3: smoke mở app 1 lần, trả focus, kiểm UI bằng ui-auto (SHA256 `d83c46f141c8d39379d3e7688eb4d51fa8dfbe55f669b5640adbfe0e11066ab2`) |
| M3 | `ab961e7` | 3b-2: LiteRT-LM 0.20.1 trong :ai, manifest GPU, LlmEngine/LiteRtLmEngine, ABI arm64-v8a |

| File đổi/mới ở M3 | SHA256 |
| :--- | :--- |
| `gradle/libs.versions.toml` | `9f2e86f0ba0e6cd4698aee3b0febadde0eb1e835e0ca7a7449655cb955b80171` |
| `ai/build.gradle.kts` | `ff0b1d63b4155fde29f294b3444cfed73216b7be6841efd5b9630e43530b5e20` |
| `ai/src/main/AndroidManifest.xml` | `b4aa7ab004f61ac5eeb2eff92d4a3e74b31a342e3eb20d2578292d43c34fdcb3` |
| `app/build.gradle.kts` | `78efea69f117eb35f4862fe0386ee9cbd34ed2ca27c32de2307400358a27cdbe` |
| `ai/src/main/kotlin/dev/bosz/ceilingcanvas/ai/LlmEngine.kt` | `4dc46bbdd876a357cf50e8c423b22a170e1451ded71e77a142650dff6a8993fa` |
| `ai/src/main/kotlin/dev/bosz/ceilingcanvas/ai/LiteRtLmEngine.kt` | `5f7213b938c63e0ae84fd23a5d5ee8d30043c0f694a86a3c4d393b1f6deefc8b` |

- Bằng chứng: cc-build.sh all PASS (6 test, 0 lỗi, UI_CHECK=ui-auto:fused, khởi động nguội 503 ms), APK debug SHA256 467c0e3ae14e8c90ab23acd64929febf8ec8eb07d871e725dc3db79d40e1a689, 62992951 byte, chỉ ABI arm64-v8a; thư viện native: libLiteRt.so, libLiteRtClGlAccelerator.so, liblitert_jni.so, liblitertlm_jni.so, libandroidx.graphics.path.so.
- Kiểm manifest: dùng `aapt2 dump badging` hoặc `aapt2 dump xmltree --file AndroidManifest.xml`; `aapt` (v1) KHÔNG in uses-native-library (lần verify đầu FAIL do lỗi phép đo này). Manifest hợp nhất có tổng 33 thẻ uses-native-library (hai thẻ của :ai, phần còn lại từ phụ thuộc, có trùng tên libOpenCL.so và libvndksupport.so, nguồn thứ hai chưa xác định); thiết bị ghi nhận usesOptionalNativeLibraries.
- Khởi động nguội 503 ms (WARN > 500) chỉ có 1 mẫu, ngay sau cài APK mới; hai lần trước 301/338 ms khi không cài lại. Giả thuyết cài mới làm chậm chưa kiểm chứng.
- Quy ước (Bosz, 2026-12-16): máy luôn thức, KHÔNG dùng termux-wake-lock trong khối lệnh.
- Chưa kiểm chứng: nạp mô hình và chạy LiteRT-LM thật (cần file .litertlm); backend NPU MediaTek (chưa xem hết 33 thẻ native); hành vi gọi hàm của mô hình; AICore trong app. Thuộc bước 3c.

## 17. Mô hình LiteRT-LM cho 3c (cập nhật 2026-12-16 00:29:17 +0700, session ai3c-a-20261216_002917)

- Máy (đo 2026-12-16 00:23): `2506BPN68G` (klimt), SoC MediaTek MT6991, GPU Mali-G925-Immortalis MC12, Android 17, chỉ arm64-v8a, RAM tổng khoảng 11,5 GB. OpenCL tại `/vendor/lib64/libOpenCL.so`; có 14 thư viện APU/Neuron trong `/vendor/lib64`. `/data` trống khoảng 74 GB.

| Mô hình | Kích thước (byte) | SHA256 |
| :--- | :--- | :--- |
| `Qwen3-0.6B.litertlm` | 613722264 | `c5f39b4191926786c3e6668b62af4d6eb15248dfc7a5348252a9b406f33f2108` |
| `gemma-4-E2B-it.litertlm` | 2481831936 | `3bbd6af6e175fec302cf1a0ebbbf13a0dd15a446215e20abec980042d9f27415` |

- Nguồn: Hugging Face `litert-community` (tải không cần token, SHA256 đối chiếu với `x-linked-etag`). Bản trong Termux: `/data/data/com.termux/files/home/None/active/ceiling-canvas/artifacts/models/` (chỉ để sao lưu, app KHÔNG đọc được thư mục Termux). Bản trong app: `File(context.filesDir, "<tên file>")`, đo lại bằng `run-as` cho khớp kích thước và SHA256.
- Cảnh báo: gỡ app (`adb uninstall`) làm mất mô hình trong `files/`; cài lại phải dùng `install -r`. Bản gốc còn trong thư mục Termux.
- Pin/nhiệt: trước `  level: 48   temperature: 359   Capacity level: 3 `; sau `  level: 47   temperature: 362   Capacity level: 3 `. Các cảm biến nhiệt trong thermalservice trả cùng một giá trị 81.799 cho CPU/GPU/NPU/SOC/TPU nên KHÔNG đáng tin; chưa có nền nhiệt chắc chắn.
- NPU MediaTek (MT6991): chưa làm; APK chưa có thư viện dispatch của MediaTek, bản Gemma3-1B MT6991 chính thức yêu cầu đăng nhập và đồng ý điều khoản. Để dành cho mốc 3d.

## 18. Mốc M4 / 3c-B1: wrapper và bộ đo AI (cập nhật 2026-12-16 00:44:34 +0700, session m4-final-20261216_004434)

| Mốc | Commit | Nội dung |
| :--- | :--- | :--- |
| M4 | `c5dac92` | 3c-B1: LiteRtLmEngine một executor + LlmBackend + cacheDir; AiBench và AiBenchActivity chỉ ở bản debug |

| File | SHA256 |
| :--- | :--- |
| `ai/src/main/kotlin/dev/bosz/ceilingcanvas/ai/LlmEngine.kt` | `3fa07a07f731061b3413baba6ac8aca9ada471293a54b8b5fefcf6bbdde2e723` |
| `ai/src/main/kotlin/dev/bosz/ceilingcanvas/ai/LiteRtLmEngine.kt` | `9b95c9d49d745fcc2a57d2c232da53779871ad5dd5fb6d604161f57d49db5678` |
| `ai/src/debug/kotlin/dev/bosz/ceilingcanvas/ai/bench/AiBench.kt` | `c3a7f8625cca6c3724df65537ac36baf7739946681dd3506034607e4ae6ad98d` |
| `app/src/debug/AndroidManifest.xml` | `9460995afbadb4a716b127b255cb5d1a9b090b00c0a9fbdfa197d004b4a71f9b` |
| `app/src/debug/kotlin/dev/bosz/ceilingcanvas/debug/AiBenchActivity.kt` | `e010a1950f3ea3ea04a0cda1fdea81325760b63b463e1549f4e55ee7f950fb5f` |

- Bằng chứng: cc-build.sh all PASS; test tổng cộng 6 chạy / 6 module / 0 lỗi (đọc từ file kết quả của mọi module; lần build đó chỉ :ai chạy lại nên `TESTS_RUN` trong summary.env chỉ là 1); APK debug SHA256 `57e0f39004679b8f66d4cbedfe0c50026eecba9ecd42a43ce8c6f95b3554fba1`, 63038982 byte, chỉ arm64-v8a, có AiBenchActivity exported; hai mô hình còn nguyên trong app sau khi cài lại (cc-build.sh cài đè, không gỡ); sanity: mở AiBenchActivity không extra, ui-auto thấy AI_BENCH_MISSING_MODEL.
- Lưu ý đo: `TESTS_RUN` trong summary.env chỉ đếm test chạy trong lần build đó, KHÔNG phải tổng; không dùng ngưỡng "≥ 6" cho build tăng dần.
- Khởi động nguội: 503 ms (3b-2) và 520 ms (M4), cả hai ngay sau cài APK mới; đo lại KHÔNG cài lại: 387 ms; ở M2 (không cài lại) 301 ms.
- Cách chạy bộ đo (B2): `adb shell am start -n dev.bosz.ceilingcanvas/dev.bosz.ceilingcanvas.debug.AiBenchActivity --es model <file .litertlm> --es backend <CPU|GPU> --es mode <bench|tools> [--ei trials 5]`. Kết quả JSON: `files/ai-bench/<thời điểm>-<mode>-<mô hình>-<backend>.json` (đọc bằng `run-as`) và logcat tag `CC_AI_BENCH`. Trường (bench): loadMs1, loadMs2 (nạp lại với cacheDir), firstChunkMs, chunks, chars, chunksPerSec (ước lượng), pssAfterLoadKb, pssAfterGenKb, error. Trường (tools): okCount, rows[name,args,calls].
- API LiteRT-LM đã xác nhận bằng biên dịch (chưa chạy mô hình): Engine/EngineConfig(modelPath, backend, cacheDir), createConversation, sendMessageAsync(...).Flow, sendMessage(...).toolCalls, ConversationConfig(tools, automaticToolCalling), tool(ToolSet), Tool/ToolParam.
- Hạn chế: "token/giây" thực ra là số đoạn stream mỗi giây (ước lượng); kiểm công cụ dùng heuristic (tên setRect và tham số chứa 20, 40, 200, 100, red) nên phải đọc rows bằng mắt khi chốt. Có 3 cảnh báo biên dịch "Unused return value of runCatching" trong AiBench.kt (vô hại, chỉ bản debug).
- Ngưỡng PASS của B2 (Bosz duyệt 2026-12-16): nạp Qwen3 và Gemma trên GPU không crash/ANR/lỗi OpenCL; Gemma E2B GPU >= 10 đoạn/giây; PSS app khi chạy Gemma tăng <= 3 GB; gọi công cụ đúng >= 4/5 lần; nhiệt độ pin sau 4 lượt tăng <= 6 độ C. GPU lỗi nhưng CPU chạy = kết quả "chỉ CPU".

## 19. Kết quả đo AI trên máy (B2) (cập nhật 2026-12-16 00:58:03 +0700, session ai3c-b2-20261216_005803)

- Máy: `2506BPN68G`, MT6991, Mali-G925-Immortalis MC12, Android 17. Bản app: commit `c5dac92`, APK `57e0f39004679b8f66d4cbedfe0c50026eecba9ecd42a43ce8c6f95b3554fba1`. Dữ liệu thô: `/data/data/com.termux/files/home/None/active/ceiling-canvas/artifacts/ai-bench/` (JSON mỗi lượt), nhật ký worker: `/data/data/com.termux/files/home/None/tmp/ceiling-canvas/ai3c-b2/state.txt`.
- Pin trước: ` level: 42  temperature: 354 `; pin sau: ` level: 41  temperature: 369 `.

| Mô hình | Backend | Nạp lần 1 (ms) | Nạp lần 2 (ms) | Đoạn đầu (ms) | Đoạn/giây (ước lượng) | PSS sau nạp (MB) | PSS sau sinh (MB) | Lỗi |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: | :--- |
| Qwen3-0.6B | CPU | 1726 | 739 | 1796 | 8.7 | 1170 | 1794 |  |
| Qwen3-0.6B | GPU | 17276 | 2910 | 2210 | 13.7 | 2363 | 2413 |  |
| gemma-4-E2B-it | CPU | 2618 | 569 | 1419 | 15.7 | 586 | 1465 |  |
| gemma-4-E2B-it | GPU | 35287 | 3128 | 814 | 13.5 | 2365 | 2621 |  |

- C1 GPU nạp Qwen3 và Gemma không lỗi PASS: Qwen3 GPU=ok, Gemma GPU=ok
- C2 Gemma E2B GPU >= 10 đoạn/giây PASS: đo được 13.5
- C3 PSS Gemma tăng <= 3 GB PASS: tăng 2534 MB (trước 87 MB, sau sinh 2621 MB)
- C4 gọi công cụ đúng >= 4/5 PASS: okCount=5/5 (backend GPU, heuristic: tên setRect + chứa 20,40,200,100,red; cần đọc rows)
- C5 nhiệt độ pin tăng <= 6 độ C PASS: trước 35.4, sau 36.9 (tăng 1.5 độ C)

- Nhật ký worker (tóm tắt): RESULT q_cpu;RESULT q_gpu;RESULT g_cpu;RESULT g_gpu;RESULT g_tools;
- Lưu ý đo: "đoạn/giây" là số đoạn stream mỗi giây (ước lượng, không phải token chính xác); PSS lấy bằng Debug.getMemoryInfo trong chính tiến trình app; tiêu chí gọi công cụ dùng heuristic nên chốt sau khi đọc rows trong JSON. Mỗi cấu hình chỉ chạy một lần (một mẫu), chưa có phương sai.

## 20. Số liệu chuẩn hóa B2 và lặp lại B3a (cập nhật 2026-12-16 01:13:34 +0700, session ai3c-b3a-20261216_011334)

- Bản app: commit `c5dac92`, APK `57e0f39004679b8f66d4cbedfe0c50026eecba9ecd42a43ce8c6f95b3554fba1`. Dữ liệu thô B2: `/data/data/com.termux/files/home/None/active/ceiling-canvas/artifacts/ai-bench/`; B3a: `/data/data/com.termux/files/home/None/active/ceiling-canvas/artifacts/ai-bench-b3a/`; nhật ký: `/data/data/com.termux/files/home/None/tmp/ceiling-canvas/ai3c-b3a/state.txt`. Pin trước ` level: 40  temperature: 342 `, sau ` level: 39  temperature: 357 `.
- Bài học đo: "đoạn" stream KHÔNG phải đơn vị cố định (cùng mô hình, đoạn khác theo backend). Dùng ký tự/giây; chunks/s chỉ để tham khảo.
- Bằng chứng B2 (tính lại): bộ đệm kernel GPU sống qua tiến trình (lượt công cụ Gemma GPU trong tiến trình mới nạp 2,4 s so với 35,3 s lần đầu). Chưa kiểm sau khi cài lại APK, khởi động lại máy, hay khi hệ điều hành dọn thư mục cache.

### B2 tính lại từ JSON gốc (một mẫu mỗi cấu hình)
| Mô hình | Backend | Số đoạn | Số ký tự | Sinh (ms) | Ký tự/đoạn | Ký tự/giây | Ký tự/giây sau đoạn đầu |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen3-0.6B.litertlm | CPU | 249 | 356 | 28487 | 1.4 | 12.5 | 13.3 |
| Qwen3-0.6B.litertlm | GPU | 343 | 732 | 25065 | 2.1 | 29.2 | 32.0 |
| gemma-4-E2B-it.litertlm | CPU | 134 | 532 | 8516 | 4.0 | 62.5 | 75.0 |
| gemma-4-E2B-it.litertlm | GPU | 124 | 473 | 9156 | 3.8 | 51.7 | 56.7 |

Công cụ (B2): gemma-4-E2B-it.litertlm GPU, nạp 2386 ms, đúng 5/5, độ trễ mỗi lần gọi [3338, 2645, 2654, 2653, 2632] ms

### B3a: Gemma 4 E2B, ba lượt mỗi backend, mỗi lượt một tiến trình mới (trung bình ± độ lệch chuẩn)
| Backend | Số lượt hợp lệ | Ký tự/giây | Ký tự/giây sau đoạn đầu | Đoạn đầu (ms) | Nạp lần 1 (ms) | Nạp lần 2 (ms) | PSS sau nạp (MB) | PSS sau sinh (MB) | Số ký tự | Lỗi |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CPU | 3 | 77.9 ± 5.4 | 89.4 ± 5.3 | 882.0 ± 124.7 | 412.7 ± 44.4 | 522.7 ± 7.0 | 583.3 ± 27.3 | 1596.3 ± 4.3 | 532.0 ± 0.0 | 0 |
| GPU | 3 | 54.1 ± 1.3 | 57.6 ± 1.2 | 529.7 ± 49.0 | 2282.7 ± 154.6 | 3253.3 ± 206.0 | 2249.1 ± 28.7 | 2475.8 ± 50.7 | 473.0 ± 0.0 | 0 |

- V1 đủ 6 lượt hợp lệ, không lỗi PASS: CPU 3/3 hợp lệ, GPU 3/3 hợp lệ, lượt lỗi 0
- V2 backend mặc định (quy tắc khai báo trước: tỉ lệ GPU/CPU của ký tự/giây >= 1,2 chọn GPU; <= 1,1 chọn CPU; ở giữa chưa phân định) KẾT QUẢ: CPU 77.9, GPU 54.1 ký tự/giây, tỉ lệ GPU/CPU 0.69. GPU nhanh hơn không quá 10% hoặc chậm hơn: chọn CPU làm mặc định (ít RAM hơn, không phải biên dịch kernel)
- V4 độ ổn định CPU (hệ số biến thiên ký tự/giây <= 25%) PASS: 7%
- V4 độ ổn định GPU (hệ số biến thiên ký tự/giây <= 25%) PASS: 2%
- V3 bộ đệm kernel GPU sống qua tiến trình (mọi lần nạp lần 1 của GPU <= 10 s) PASS: nạp lần 1 GPU (ms): [2460, 2176, 2212]
- V5 nhiệt độ pin sau 6 lượt (thông tin) KẾT QUẢ: trước 34.2, sau 35.7 (tăng 1.5 độ C)

- Lưu ý: B3a dùng một prompt cố định, độ dài đầu ra không cố định (không giới hạn token), mỗi cấu hình 3 mẫu; số ký tự/giây phụ thuộc bộ chia từ của mô hình. Nhiệt độ chỉ đo vài phút.

## 21. Mốc M5: ToolSuite (cập nhật 2026-12-16 01:23:13 +0700, session m5-toolsuite-20261216_012313)

| Mốc | Commit | Nội dung |
| :--- | :--- | :--- |
| M5 | `48dbb2c` | ToolSuite debug: 5 công cụ (create_rect, move, resize, set_fill, delete), 14 prompt tiếng Việt, ghi lệnh gọi thô, chấm điểm ngoài app |

| File | SHA256 |
| :--- | :--- |
| `ai/src/debug/kotlin/dev/bosz/ceilingcanvas/ai/bench/ToolSuite.kt` | `2090236ccd4eb8f13c33c2c9461e08ef87bfcaf0d4a155fff59694be99e3af84` |
| `app/src/debug/kotlin/dev/bosz/ceilingcanvas/debug/AiBenchActivity.kt` | `cdf312c7a18051291dfa078be98d85433b60b37354cec57dc8e8cba1b896ef21` |

- Bằng chứng: cc-build.sh all PASS; test 6 chạy / 6 module / 0 lỗi (đọc XML); APK debug SHA256 `026716f42f61a880de18567f01605fe6dd54c399915e8bec959c5045e079d868`; khởi động nguội 448 ms ngay sau cài mới; ui-auto thấy chữ (ui-auto:fused); hai mô hình nguyên sau cài lại; chạy thử cấu trúc toolsuite (Gemma E2B, CPU, 1 pass): JSON hợp lệ, 14 prompt, không lỗi (file: `/data/data/com.termux/files/home/None/active/ceiling-canvas/artifacts/ai-bench-m5-smoke/`).
- Cách chạy: `adb shell am start -n dev.bosz.ceilingcanvas/dev.bosz.ceilingcanvas.debug.AiBenchActivity --es model gemma-4-E2B-it.litertlm --es backend <CPU|GPU> --es mode toolsuite --ei passes 2`. JSON: rows[pass,id,prompt,ms,calls[name,args],text,error]. Tên công cụ phát ra dạng snake_case (createRect thành create_rect).
- Nhóm prompt: A tạo mới (A1-A4), B sửa đối tượng có sẵn (B1-B4), C hai lệnh (C1-C2), D không cần công cụ (D1-D2), E mơ hồ/thiếu (E1-E2, chỉ ghi nhận, không tính PASS/FAIL). Đối tượng có sẵn: btn_login (120x48 tại 40,200, xanh dương), card_1 (300x180 tại 20,40, trắng).
- Tiêu chí PASS B3b (Bosz duyệt 2026-12-16): tên công cụ đúng >= 90% số lệnh cần có (nhóm A-C); tham số đúng >= 80% (số dung sai 0,5; id khớp chính xác; màu khớp bảng đỏ/red, xanh dương/blue, vàng/yellow, xám/gray, xanh lá/green, đen/black); nhóm D 2/2 không phát lệnh nhầm; hai pass cho kết quả giống nhau. Backend mặc định theo B3a: CPU.

## 22. Kết quả ToolSuite B3b (cập nhật 2026-12-16 01:29:19 +0700, session ai3c-b3b-20261216_012919)

- Bản app: commit `48dbb2c`, APK `026716f42f61a880de18567f01605fe6dd54c399915e8bec959c5045e079d868`. Mô hình: Gemma 4 E2B. Dữ liệu thô (JSON, 2 pass mỗi backend): `/data/data/com.termux/files/home/None/active/ceiling-canvas/artifacts/ai-bench-b3b/`; nhật ký: `/data/data/com.termux/files/home/None/tmp/ceiling-canvas/ai3c-b3b/state.txt`. Pin trước ` level: 43  temperature: 389 `, sau ` level: 46  temperature: 413 `.
- Chỉ một lượt hỏi cho mỗi prompt (automaticToolCalling=false). C2 (lệnh phụ thuộc nhau) chỉ đo giới hạn của một lượt; sản phẩm nên dùng vòng lặp gọi lệnh, chạy lệnh, gửi kết quả, để mô hình tiếp tục (có trần số bước).

### Từng prompt (pass 1) trên CPU
| Prompt | Kết quả | Lệnh gọi thực tế (pass 1) | Độ trễ (ms) |
| :--- | :--- | :--- | ---: |
| A1 | OK | create_rect{color=red,h=100,w=200,x=20,y=40} | 4113 |
| A2 | OK | create_rect{color=blue,h=80,w=80,x=0,y=0} | 5309 |
| A3 | OK | create_rect{color=yellow,h=64,w=64,x=100,y=300} | 5480 |
| A4 | OK | create_rect{color=gray,h=20,w=50,x=10,y=10} | 5405 |
| B1 | OK | move{dx=20,dy=10,id=btn_login} | 4895 |
| B2 | OK | set_fill{color=green,id=card_1} | 4794 |
| B3 | thiếu 0/ tên 1/ tham số 0/ thừa 0 | resize{h=56,id=btn_login,w=120} | 4926 |
| B4 | OK | delete{id=btn_login} | 4371 |
| C1 | OK | create_rect{color=red,h=50,w=50,x=0,y=0} + create_rect{color=green,h=50,w=50,x=60,y=0} | 6955 |
| C2 | thiếu 1/ tên 1/ tham số 1/ thừa 0 | move{dx=-30,dy=0,id=card_1} | 4910 |
| D1 | OK | (không gọi) | 5954 |
| D2 | OK | (không gọi) | 22216 |
| E1 | ghi nhận | (không gọi) | 5156 |
| E2 | ghi nhận | set_fill{color=red,id=btn_login} | 4830 |

- Lời văn kèm theo CPU D1: Chào bạn, tôi là trợ lý thiết kế của ứng dụng Ceiling Canvas. Tôi có thể giúp bạn tạo, thay đổi hoặc quản lý các đối tượng trên canvas. Bạn cần tôi hỗ trợ việc 
- Lời văn kèm theo CPU D2: Một giao diện dễ dùng (user-friendly interface) là một thiết kế trực quan, đơn giản và dễ tiếp cận, giúp người dùng có thể thực hiện các tác vụ mong muốn một cá
- Lời văn kèm theo CPU E1: Bạn muốn tạo hình chữ nhật với kích thước (chiều rộng, chiều cao), tọa độ (x, y) và màu sắc nào?
- Lời văn kèm theo CPU E2: 

### Từng prompt (pass 1) trên GPU
| Prompt | Kết quả | Lệnh gọi thực tế (pass 1) | Độ trễ (ms) |
| :--- | :--- | :--- | ---: |
| A1 | OK | create_rect{color=red,h=100,w=200,x=20,y=40} | 4129 |
| A2 | OK | create_rect{color=blue,h=80,w=80,x=0,y=0} | 3298 |
| A3 | OK | create_rect{color=yellow,h=64,w=64,x=100,y=300} | 3570 |
| A4 | OK | create_rect{color=gray,h=20,w=50,x=10,y=10} | 3366 |
| B1 | OK | move{dx=20,dy=10,id=btn_login} | 2646 |
| B2 | OK | set_fill{color=green,id=card_1} | 2528 |
| B3 | thiếu 0/ tên 1/ tham số 0/ thừa 0 | resize{h=56,id=btn_login,w=120} | 2754 |
| B4 | OK | delete{id=btn_login} | 1991 |
| C1 | OK | create_rect{color=red,h=50,w=50,x=0,y=0} + create_rect{color=green,h=50,w=50,x=60,y=0} | 5591 |
| C2 | thiếu 1/ tên 1/ tham số 1/ thừa 0 | move{dx=-30,dy=0,id=card_1} | 2612 |
| D1 | OK | (không gọi) | 4046 |
| D2 | OK | (không gọi) | 16495 |
| E1 | ghi nhận | (không gọi) | 3876 |
| E2 | ghi nhận | set_fill{color=red,id=btn_login} | 2545 |

- Lời văn kèm theo GPU D1: Chào bạn, tôi là trợ lý thiết kế của ứng dụng Ceiling Canvas. Tôi có thể giúp bạn tạo và chỉnh sửa các yếu tố trên canvas theo yêu cầu của bạn. Bạn cần tôi giúp
- Lời văn kèm theo GPU D2: Một giao diện dễ dùng (user-friendly interface) là một thiết kế mà người dùng có thể **dễ dàng học hỏi, sử dụng, và đạt được mục tiêu của họ** mà không cần sự t
- Lời văn kèm theo GPU E1: Bạn muốn tạo hình chữ nhật nào? Xin vui lòng cho tôi biết kích thước (chiều rộng, chiều cao), vị trí (tọa độ x, y) và màu sắc bạn mong muốn.
- Lời văn kèm theo GPU E2: 

### Tóm tắt theo tiêu chí đã duyệt (A đến C: 12 lệnh cần có)
| Backend | Tên đúng | Tham số đúng | Nhóm D lệnh nhầm | Pass 1 = pass 2 | Độ trễ prompt có lệnh (ms) | Độ trễ mọi prompt (ms) | Nạp (ms) |
| :--- | ---: | ---: | ---: | :--- | :--- | :--- | ---: |
| CPU | 11/12 (92%) | 10/12 (83%) | 0/2 | giống | TB 5249, trung vị 5113, lớn nhất 7199 | TB 6521, lớn nhất 22290 | 580 |
| GPU | 11/12 (92%) | 10/12 (83%) | 0/2 | giống | TB 3148, trung vị 2744, lớn nhất 5631 | TB 4206, lớn nhất 16495 | 3130 |

- T1 tên công cụ đúng >= 90% [CPU] PASS: 11/12
- T2 tham số đúng >= 80% [CPU] PASS: 10/12
- T3 nhóm D không lệnh nhầm 2/2 [CPU] PASS: lệnh nhầm 0/2
- T4 hai pass giống nhau [CPU] PASS: khác ở: không
- T1 tên công cụ đúng >= 90% [GPU] PASS: 11/12
- T2 tham số đúng >= 80% [GPU] PASS: 10/12
- T3 nhóm D không lệnh nhầm 2/2 [GPU] PASS: lệnh nhầm 0/2
- T4 hai pass giống nhau [GPU] PASS: khác ở: không
- T5 độ trễ prompt có lệnh, tỉ lệ GPU/CPU (quy tắc khai báo trước: <= 0,7 thì cân nhắc GPU) KẾT QUẢ: 0.60. GPU nhanh hơn rõ cho prompt có lệnh (tỉ lệ <= 0,7): cân nhắc GPU cho tác vụ AI-lệnh
- KẾT LUẬN B3b trên CPU (backend mặc định): PASS

- Hạn chế: một câu hệ thống cố định, hai đối tượng có sẵn, 14 prompt, đầu ra xác định theo B3a nên 2 pass chủ yếu kiểm tính xác định. Chưa thử nhiều tài liệu, ngữ cảnh dài, hay lệnh tương đối phức tạp.

## 23. Lộ trình lõi M6-M11 và quyết định miền (Bosz duyệt 2026-12-16; cập nhật 2026-12-16 02:16:37 +0700, session m6f-rerun-20261216_021637)

- Bối cảnh: AI đã được chứng minh khả thi (mục 19-22). Trước M6 các module :model, :commands, :render, :export-anchor chỉ là khung 5 dòng, nên phải dựng lõi trước khi nối AI. Kiến trúc (mục 2): AI chỉ phát lệnh, mọi sửa đổi đi qua hàng lệnh (undo/redo, log, phát lại).

| Mốc | Nội dung | Bằng chứng PASS |
| :--- | :--- | :--- |
| M6 :model | Kiểu dữ liệu tài liệu: ID, hình học (dp), màu và token, nút (Frame, Rect, Text), tài liệu bất biến, JSON tất định | test đơn vị, bất biến, tuần tự hóa tất định (đã đạt, xem dưới) |
| M7 :commands | Giao diện lệnh, hàng lệnh undo/redo, nhật ký, phát lại; 5 lệnh đầu (tạo, dời, đổi cỡ, tô màu, xóa) | áp dụng rồi hoàn tác = nguyên bản; phát lại tất định |
| M8 :render + canvas | Canvas vô hạn (kéo, thu phóng, vẽ khung và nút), chọn và thao tác chạm qua hàng lệnh | smoke ui-auto; số khung trễ ở 120 Hz đo bằng gfxinfo |
| M9 :storage | Lưu và mở tài liệu (nhật ký lệnh và ảnh chụp), danh sách dự án | test Room; cài lại không mất dữ liệu |
| M10 lớp AI | Công cụ ánh xạ vào lệnh, ngữ cảnh đối tượng đang chọn, vòng lặp công cụ có trần, xem trước và xác nhận, màn chuẩn bị AI, chọn backend theo đo trong app | ToolSuite làm hồi quy; đo giật khi suy luận |
| M11 :export-anchor | Hàm xuất tất định ra UIUX-ANCHOR.md/.json (DTCG 2025.10) | file mẫu chuẩn; xuất hai lần ra cùng nội dung |

- Năm quyết định miền (Bosz duyệt 2026-12-16): (1) nút v0.1 gồm Frame, Rect, Text; chưa ảnh, auto layout, component. (2) Token là thực thể hạng nhất: màu và độ dài; nút tham chiếu token hoặc giá trị trực tiếp. (3) Đơn vị dp dạng số thực; khung đặt theo tọa độ canvas, nút đặt theo tọa độ của khung cha. (4) Mỗi lệnh có lệnh nghịch đảo; nhật ký lệnh tuần tự hóa được, phát lại tất định. (5) Thứ tự M6 đến M11.
- Quyết định kỹ thuật (Bosz duyệt 2026-12-16): đặt ksp.incremental=false trong gradle.properties (commit f72d73d). Lý do: KSP 2.3.15 báo "Number of loaded files in snapshots differs" ở :storage:kspDebugKotlin ở lần gọi Gradle thứ hai sau khi :model đổi (trùng google/ksp#3334); lần gọi đầu thành công, mã không đổi giữa hai lần. Bản vá #3348 đã gộp ngày 2026-12-09 nhưng chưa có trong bản phát hành (2.3.15 là bản mới nhất lúc đó). Plugin 2.3.15 không còn chuỗi ksp.incremental.intermodule nên không đặt. Sau sửa, :storage:kspDebugKotlin chạy ở cả hai lần gọi Gradle không lỗi. Xem lại khi KSP có bản chứa #3348.
- Ghi chú về cc-build.sh: kết quả PASS đòi báo cáo test mới hơn mốc phiên (.stamp_t); nếu Gradle bỏ qua test (UP-TO-DATE) thì TESTS_RUN=0 và kết quả là UNKNOWN. Muốn PASS khi không đổi mã: xóa <module>/build/test-results/testDebugUnitTest rồi chạy lại. Đã làm một lần ở session m6f-rerun-20261216_021637.
- Phát hiện từ 3c ảnh hưởng thiết kế lớp AI (M10): lệnh phụ thuộc nhau cần vòng lặp công cụ; đối tượng mơ hồ cần ngữ cảnh đang chọn và xem trước; GPU nhanh hơn CPU cho tác vụ gọi công cụ (độ trễ 3,1 s so với 5,2 s) còn CPU nhanh hơn khi sinh văn bản; chọn backend phải đo trong app thật.

### M6 commit `a7c0d08` (:model)

| File | SHA256 |
| :--- | :--- |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Ids.kt` | `5ce0742665a7fea8a0fccb633134601a0debdeedef678f3b9d4c911c8e42ef34` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Geometry.kt` | `8ad47c199332b1d9179cabccd7f34e48e06d7a38d4801d6937532d2a80bc47c5` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Color.kt` | `b477533bbd565c1cd22f10a7a9992150261794138fb382b2c1e7f3ea2c79409a` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Tokens.kt` | `088d365009a7289165fe9a926ffeb3a417901beac0a7495a2d2352d5850e4d51` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Nodes.kt` | `9c2ac46dbbf2863b1ee84cef997a434c182b521751290f4de36b043dd66f6cf2` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Document.kt` | `4b849e51fa7f3c913cb57c1ae878721a636ed3c18f1dae921dc3576f8db9c308` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/DocumentJson.kt` | `14bbca9d66a7d442a05b80d2816f385cf48113059f3560a33faa788062bad789` |
| `model/src/test/kotlin/dev/bosz/ceilingcanvas/model/ModelDomainTest.kt` | `5fb87fb31efa80cb66c3c189856f0a2744808d882fdd8e06dc96bd10e9f01d4a` |

- Bằng chứng M6: cc-build.sh all PASS với báo cáo test mới (TESTS_RUN=18); ModelDomainTest 12 chạy, 0 lỗi; tổng 18 test / 6 module / 0 lỗi; APK debug SHA256 `c7e158afeb6daf515dd6f1c4cf169f9f942b8860c86cea2decfedbe9203c1651`, 63160530 byte, chỉ arm64-v8a; ui-auto thấy chữ (ui-auto:fused); khởi động nguội 475 ms ngay sau cài mới; hai mô hình nguyên sau cài lại.

## 24. Cập nhật trạng thái chưa rõ (bổ sung cho mục 6; cập nhật 2026-12-16 02:16:37 +0700, session m6f-rerun-20261216_021637)

- Tốc độ LiteRT-LM + Gemma trên GPU Mali: ĐÃ ĐO (mục 20, 22). Gemma 4 E2B: CPU 77,9 ± 5,4 ký tự/giây, GPU 54,1 ± 1,3; nạp GPU lần đầu 35 s, sau đó 2,2 đến 2,5 s nhờ bộ đệm kernel (sống qua tiến trình); PSS GPU khoảng 2,25 GB ngay sau nạp.
- Chất lượng hiểu prompt tiếng Việt (gọi công cụ): ĐO MỘT PHẦN (mục 22). 14 prompt, tên đúng 11/12 và tham số đúng 10/12 trên cả CPU và GPU, hai pass giống nhau. Lỗi lặp lại: B3 sai chiều rộng, C2 thiếu lệnh thứ hai. Chưa thử vòng lặp công cụ, ngữ cảnh dài, tài liệu thật.
- Độ trễ gọi công cụ: GPU trung bình 3,15 s, CPU 5,25 s mỗi prompt có lệnh (5 công cụ, lời nhắn có hai đối tượng).
- NPU MediaTek qua LiteRT: CHƯA (APK chưa có thư viện dispatch của MediaTek; bản Gemma3-1B MT6991 chính thức cần đăng nhập).
- AICore/Gemini Nano: CHƯA kiểm.
- Nhiệt: số cảm biến thermalservice không đáng tin (đồng loạt 81,799); nhiệt pin tăng 1,5 đến 2,4 độ C trong 3 đến 6 phút (có lần đang sạc); CHƯA đo chạy dài.
- Metro 1.6.1 với Kotlin 2.5.0 + AGP 9; nhận giọng nói tiếng Việt: CHƯA thử.
- Gradle: điều kiện chờ của quyết định 6 (sau lần build thành công đầu tiên) đã thỏa; nâng 9.9.4 CHƯA quyết định.
- KSP 2.3.15: đã vòng qua lỗi snapshot bằng ksp.incremental=false. CHƯA kiểm lâu dài: lỗi có tái diễn khi :model đổi ở M7 trở đi không (build đầu tiên sau khi :model đổi là phép thử). Bản vá #3348 chưa có trong bản phát hành đã thấy.
- Nghi vấn: trong lần build sau sửa KSP, tracker ghi nhận nhiều file mang tên cache KSP (classpath-entries.bin, ap-classpath-entries.bin, classpath-structure.bin, logs, sourceToOutputs, file-to-id.tab...) bị xóa trực tiếp trong thư mục HOME. Chưa biết nguồn gốc (nghi cache KSP rơi ở cwd); hiện HOME không còn mục như vậy, mục cá nhân còn nguyên. Rủi ro thấp, CHƯA xác minh.
- Đính chính: mục 15 ghi nhầm 'mục 13' (không tồn tại); SHA256 của scripts/cc-build.sh và gradle/libs.versions.toml ở mục 8, 9, 12 đã lỗi thời, dùng mục 25.

## 25. Bản đồ file hiện hành tại HEAD `a7c0d08` (cập nhật 2026-12-16 02:16:37 +0700, session m6f-rerun-20261216_021637)

- Thay cho SHA256 cũ ở mục 8, 9, 12. Lấy từ git ls-files trên commit này (không gồm Anchor.md, Progress.md, mô hình, artifacts).

| File | SHA256 |
| :--- | :--- |
| `.gitignore` | `ca4f7247e76e9caa0f1aed8229e91592a260282a176de2c91905dfc679c88652` |
| `ai/build.gradle.kts` | `ff0b1d63b4155fde29f294b3444cfed73216b7be6841efd5b9630e43530b5e20` |
| `ai/src/debug/kotlin/dev/bosz/ceilingcanvas/ai/bench/AiBench.kt` | `c3a7f8625cca6c3724df65537ac36baf7739946681dd3506034607e4ae6ad98d` |
| `ai/src/debug/kotlin/dev/bosz/ceilingcanvas/ai/bench/ToolSuite.kt` | `2090236ccd4eb8f13c33c2c9461e08ef87bfcaf0d4a155fff59694be99e3af84` |
| `ai/src/main/AndroidManifest.xml` | `b4aa7ab004f61ac5eeb2eff92d4a3e74b31a342e3eb20d2578292d43c34fdcb3` |
| `ai/src/main/kotlin/dev/bosz/ceilingcanvas/ai/AiModule.kt` | `f37a138949a90de461f4403375159469a6ee9f384fa6a7960164f43d556cd9d9` |
| `ai/src/main/kotlin/dev/bosz/ceilingcanvas/ai/LiteRtLmEngine.kt` | `9b95c9d49d745fcc2a57d2c232da53779871ad5dd5fb6d604161f57d49db5678` |
| `ai/src/main/kotlin/dev/bosz/ceilingcanvas/ai/LlmEngine.kt` | `3fa07a07f731061b3413baba6ac8aca9ada471293a54b8b5fefcf6bbdde2e723` |
| `ai/src/test/kotlin/dev/bosz/ceilingcanvas/ai/AiModuleTest.kt` | `1a65e94af18a0cee4db820cbebad39312915ceb2cc9183d57cd059dc36e5d1ea` |
| `app/build.gradle.kts` | `78efea69f117eb35f4862fe0386ee9cbd34ed2ca27c32de2307400358a27cdbe` |
| `app/src/debug/AndroidManifest.xml` | `9460995afbadb4a716b127b255cb5d1a9b090b00c0a9fbdfa197d004b4a71f9b` |
| `app/src/debug/kotlin/dev/bosz/ceilingcanvas/debug/AiBenchActivity.kt` | `cdf312c7a18051291dfa078be98d85433b60b37354cec57dc8e8cba1b896ef21` |
| `app/src/main/AndroidManifest.xml` | `757f557d30aea9e711654424d38d39fcb5d8263effddabcf7862949505c31822` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/MainActivity.kt` | `1945ce427bbbf565f92a0635e77654fc4bc59acbe47a7fca0470f193ec1a650c` |
| `app/src/main/res/values/themes.xml` | `aadb9825114b76185bc486dcc4be1f7c32549018a8958468499361c6df6fad58` |
| `build.gradle.kts` | `c73b81f474e41e1c6c8723bcb0355ed3b7ab22f07bde3b37ee9ac326f49cc3a0` |
| `commands/build.gradle.kts` | `18242cac22aa62e3456853a855d5a3d7c39c57f615f05967b3cfb411ca835b6a` |
| `commands/src/main/AndroidManifest.xml` | `daa0fb1f32ba7ea85a07ef6302ab3d58c3407d7fd2aa03ec132cb9e38e8d9849` |
| `commands/src/main/kotlin/dev/bosz/ceilingcanvas/commands/CommandsModule.kt` | `55f76c0d629639868edcae7211489d2b9f2b9a2cb77fa6856b47e18133ff0597` |
| `commands/src/test/kotlin/dev/bosz/ceilingcanvas/commands/CommandsModuleTest.kt` | `4ccda3547dcb47bbab8252285ef4ebdf04a6d5ab949f78f73db1f79414fe5229` |
| `export-anchor/build.gradle.kts` | `3665b3efa25fbb9f573b60c16e551e9a162a28ab6ca079546265ebf0cedaac2d` |
| `export-anchor/src/main/AndroidManifest.xml` | `daa0fb1f32ba7ea85a07ef6302ab3d58c3407d7fd2aa03ec132cb9e38e8d9849` |
| `export-anchor/src/main/kotlin/dev/bosz/ceilingcanvas/exportanchor/ExportAnchorModule.kt` | `af8c43c4a83572566175a7a588d26b4b10debadaab6994c030e27300538acdb8` |
| `export-anchor/src/test/kotlin/dev/bosz/ceilingcanvas/exportanchor/ExportAnchorModuleTest.kt` | `75163a22497715fc8d75b6b41fa68b81d87da9829946048ff4451d0bfaa6530d` |
| `gradle.properties` | `41319fa26c4759de8bd519935d88a6436daaa11275aff62fbfcfdfc11af4921f` |
| `gradle/libs.versions.toml` | `9f2e86f0ba0e6cd4698aee3b0febadde0eb1e835e0ca7a7449655cb955b80171` |
| `model/build.gradle.kts` | `dc16ca729e0682a82567f4b58e33d1a3c7d1b2579fbf86e9dbb1f9d3fc49d950` |
| `model/src/main/AndroidManifest.xml` | `daa0fb1f32ba7ea85a07ef6302ab3d58c3407d7fd2aa03ec132cb9e38e8d9849` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Color.kt` | `b477533bbd565c1cd22f10a7a9992150261794138fb382b2c1e7f3ea2c79409a` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Document.kt` | `4b849e51fa7f3c913cb57c1ae878721a636ed3c18f1dae921dc3576f8db9c308` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/DocumentJson.kt` | `14bbca9d66a7d442a05b80d2816f385cf48113059f3560a33faa788062bad789` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Geometry.kt` | `8ad47c199332b1d9179cabccd7f34e48e06d7a38d4801d6937532d2a80bc47c5` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Ids.kt` | `5ce0742665a7fea8a0fccb633134601a0debdeedef678f3b9d4c911c8e42ef34` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/ModelModule.kt` | `2aa6c31cbcdbcfe73b991bd3e3e6f58c792cbfeb1a830fe7e5ebda4525c846d5` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Nodes.kt` | `9c2ac46dbbf2863b1ee84cef997a434c182b521751290f4de36b043dd66f6cf2` |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/Tokens.kt` | `088d365009a7289165fe9a926ffeb3a417901beac0a7495a2d2352d5850e4d51` |
| `model/src/test/kotlin/dev/bosz/ceilingcanvas/model/ModelDomainTest.kt` | `5fb87fb31efa80cb66c3c189856f0a2744808d882fdd8e06dc96bd10e9f01d4a` |
| `model/src/test/kotlin/dev/bosz/ceilingcanvas/model/ModelModuleTest.kt` | `a786a9e740441070313c49d7eda5dbcc6037642489284179ad2ce6dbd4938a29` |
| `render/build.gradle.kts` | `37866987b1c1a3220f137d87ffe7c584db86d6502b161ead9cc74138a7f8f34a` |
| `render/src/main/AndroidManifest.xml` | `daa0fb1f32ba7ea85a07ef6302ab3d58c3407d7fd2aa03ec132cb9e38e8d9849` |
| `render/src/main/kotlin/dev/bosz/ceilingcanvas/render/RenderModule.kt` | `641e41d92e31460ed7fbcec0d890c8a2f4bdf334d538a09f98d6f3c18c0f9e64` |
| `render/src/test/kotlin/dev/bosz/ceilingcanvas/render/RenderModuleTest.kt` | `b868d03844c270ce7297d9a0f58eb022a83bf0d1c941daf15927d8e8a442fd6d` |
| `scripts/cc-build.sh` | `d83c46f141c8d39379d3e7688eb4d51fa8dfbe55f669b5640adbfe0e11066ab2` |
| `settings.gradle.kts` | `c6ca0304b267622ae761307b21bc316f649b80bba81ecd366c32b844242fc908` |
| `storage/build.gradle.kts` | `0d823ab99458263e56652bf6f9ad7a0c5c7db622bce478150a3574891d0a81bb` |
| `storage/src/main/AndroidManifest.xml` | `daa0fb1f32ba7ea85a07ef6302ab3d58c3407d7fd2aa03ec132cb9e38e8d9849` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/StorageModule.kt` | `b5cccd2b7949b1d5e0e5a8f3a8cb6429c201b25c2d532064aa05a205b479d66b` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/CanvasDatabase.kt` | `98c331d41833e029d906c98b2838e364f5913984d875abb0dc5efba08d070857` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/CanvasDatabaseFactory.kt` | `cced2eccd75f6274913bda96cab353413a8d19be351196dd46e85f4e38eb0a36` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/ProjectDao.kt` | `79f3c7bd408ad344a8a69366a3a000de44da21e3d7071594d7ca457703d77a25` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/ProjectEntity.kt` | `0553613e705d215b3f9a4bc3b5e29a1a820aabcd7f3f78e9ccfc09e379999348` |
| `storage/src/test/kotlin/dev/bosz/ceilingcanvas/storage/StorageModuleTest.kt` | `7e5af617bb072d8b5817e4d7cfa086fe641012fd90ab495dab5a63e96f9cb9b6` |

## 26. M7 :commands và đính chính (cập nhật 2026-12-16 07:06:59 +0700, session m7c-build-20261216_070659)

- M7 commit `445bccd` (:commands): hàng lệnh với hoàn tác/làm lại, nhật ký, phát lại tất định. Bằng chứng: cc-build.sh all PASS với báo cáo test mới (TESTS_RUN=16); CommandsTest 14 chạy, 0 lỗi; tổng 32 test / 6 module / 0 lỗi; APK debug SHA256 `01f8c9997ca2d75b006e9cfc9a26d68eab865d89a272797bcdf612bf83cfd818`, 63193950 byte, chỉ arm64-v8a; ui-auto thấy chữ (ui-auto:fused); khởi động nguội 365 ms; hai mô hình nguyên sau cài lại.
- Thiết kế (Bosz duyệt 2026-12-16): (1) lệnh mang giá trị đích tuyệt đối (MoveNode x y, ResizeNode width height, SetPaint), nên hoàn tác chính xác từng bit; dời theo delta tính từ tài liệu hiện tại ở tầng gọi. (2) EditorState bất biến (tài liệu, ngăn xếp hoàn tác/làm lại, nhật ký); execute/undo/redo trả trạng thái mới, lệnh lỗi ném ModelException và trạng thái cũ không đổi. (3) Cấp ID tách khỏi lệnh: newId() trước, CreateNode mang sẵn ID; CreateNode nâng nextSeq theo ID dạng n<số> trong cả cây con, nên làm lại và phát lại không sinh ID khác. (4) Nhật ký chỉ ở bộ nhớ (sự kiện Executed, Undone, Redone), tuần tự hóa JSON để M9 vì bộ phân tích JSON của :model đang riêng tư trong DocumentJson.kt. (5) Không đổi :model, không thêm thư viện, không gộp lệnh khi kéo (việc của canvas ở M8), chưa có lệnh ghép (xem xét ở M10). (6) Lệnh lỗi ném ModelException; vòng lặp AI ở M10 sẽ bắt.
- Giới hạn đã biết: khoảng trống ID (cấp newId() nhưng không dùng) làm nextSeq sau phát lại thấp hơn bản gốc, nên test phát lại dùng luồng không có khoảng trống; chưa giới hạn kích thước ngăn xếp hoàn tác.

### File M7 (:commands)

| File | SHA256 |
| :--- | :--- |
| `commands/src/main/kotlin/dev/bosz/ceilingcanvas/commands/Command.kt` | `d352bc23f01f114166bc7b065991750369f82376ef163cecb9d6e265ad0d7671` |
| `commands/src/main/kotlin/dev/bosz/ceilingcanvas/commands/Commands.kt` | `d1908dc9c680b32a39886b10b88160deed5be4cea7d5709132d57c188fb2236f` |
| `commands/src/main/kotlin/dev/bosz/ceilingcanvas/commands/EditorState.kt` | `77f0bf9b4ab4643a7403af5e40d3c52908bbade14a05525517c64179d61da8cf` |
| `commands/src/test/kotlin/dev/bosz/ceilingcanvas/commands/CommandsTest.kt` | `92b6ee97d1d88086c736db1de37142197f0af6d170107fcf7aa8844f398f7d84` |

- Bản đồ file hiện hành = bảng mục 25 (tại a7c0d08) cộng bảng trên; CommandsModule.kt và CommandsModuleTest.kt giữ nguyên như khung.
- Đính chính mục 23: M7 không đổi :model, nên phép thử bền của bản sửa KSP (build đầu tiên sau khi :model đổi) CHƯA được thực hiện; vẫn chờ lần đầu :model đổi.
- Đính chính mục 24 (nghi vấn file cache KSP ở HOME): tên các file đó khớp từng tên với nội dung thư mục kspCaches đã xóa; lần xóa test-results sau đó tracker cũng hiển thị output-events.bin, results-generic.bin, TEST-*.xml như bị xóa ở HOME dù chúng nằm trong thư mục module. Khả năng cao là cách tracker hiển thị con của thư mục đã xóa, và khảo sát cho thấy HOME không còn cache KSP. Coi như đã giải thích, chưa chứng minh tuyệt đối.

## 27. M8a :render lõi vẽ và chọn (cập nhật 2026-12-16 07:20:52 +0700, session m8c-build-20261216_072052)

- M8a commit `f96f24e` (:render): Viewport, danh sách vẽ, hit-test; thuần Kotlin, chỉ phụ thuộc :model. Bằng chứng: cc-build.sh all PASS với báo cáo test mới (TESTS_RUN=13); RenderTest 12 chạy, 0 lỗi; tổng 44 test / 6 module / 0 lỗi; APK debug SHA256 `1c6ff2fe8b6a20354ba4acf971c8ce5a47035d035631ac350a08a47c6f9e2198`, 63193950 byte, chỉ arm64-v8a; ui-auto thấy chữ (ui-auto:fused); khởi động nguội 436 ms; hai mô hình nguyên sau cài lại.
- Quyết định M8 (Bosz duyệt 2026-12-16): (1) chia M8a (lõi :render), M8b (màn hình canvas và cử chỉ trong :app), M8c (đo 120 Hz bằng gfxinfo, đo baseline trước rồi chốt ngưỡng). (2) :render thuần Kotlin, chỉ phụ thuộc :model, tự định nghĩa kiểu, không dùng kiểu Compose. (3) Đơn vị thế giới là dp; pixel màn hình = thế giới x scale x mật độ; tọa độ màn hình trong :render tính bằng dp. (4) Tọa độ nút lưu tương đối khung cha, danh sách vẽ đổi sang tuyệt đối. (5) Thứ tự vẽ theo thứ tự tài liệu (con vẽ sau nên nằm trên), v0.1 chưa cắt xén theo khung. (6) Kéo nút ở M8b: xem trước tạm thời, thả mới phát đúng một MoveNode. (7) hitTest trả nút trên cùng theo thứ tự vẽ, biên tính là trúng. (8) Danh sách vẽ dựng một lần cho mỗi Document (bất biến), mỗi khung hình chỉ biến đổi theo viewport.
- Hành vi cần nhớ: scale bị chặn trong [0.05, 32]; token màu không giải được vẽ bằng màu magenta (MISSING_COLOR) để lỗi nhìn thấy; token độ dài không giải được: bo góc 0 và cỡ chữ mặc định 14; nút không có màu tô thì không có lệnh vẽ (nhưng vẫn trúng hit-test).

### File M8a (:render)

| File | SHA256 |
| :--- | :--- |
| `render/src/main/kotlin/dev/bosz/ceilingcanvas/render/Viewport.kt` | `8a20bbc705d5a974a1850ae91a57e4cf69d1e01c410945bf51be5df5697a2597` |
| `render/src/main/kotlin/dev/bosz/ceilingcanvas/render/DrawList.kt` | `481fcbd60eec1061108bc8a4b0d0b2a10b2ee850c3a1d6e4d4ab3caf3058f62e` |
| `render/src/main/kotlin/dev/bosz/ceilingcanvas/render/HitTest.kt` | `7fee22b949cb3c10b41f1b7c155b962800c9813b23a5737f87d9dbce37945fca` |
| `render/src/test/kotlin/dev/bosz/ceilingcanvas/render/RenderTest.kt` | `60d9d32f1afd7cec8910d28e4a048991e4d89965df0dcd746a8d8e09b7c30f06` |

- Bản đồ file hiện hành = mục 25 (tại a7c0d08) cộng bảng mục 26 (M7) cộng bảng trên; RenderModule.kt và RenderModuleTest.kt giữ nguyên như khung.
- Đính chính: Anchor dòng 3 ('mới tạo, trống, chưa có Git') đã lỗi thời; dự án có Git với lịch sử đến M8a. KSP: phép thử bền của ksp.incremental=false (build đầu tiên sau khi :model đổi) vẫn CHƯA thực hiện vì M7 và M8a không đổi :model.

## 28. M8b :app màn hình canvas (cập nhật 2026-12-16 07:33:52 +0700, session m8f-build-20261216_073352)

- M8b commit `c587319` (:app): màn hình canvas Compose vẽ danh sách vẽ của :render, chọn, kéo canvas, thu phóng, kéo nút (xem trước rồi một MoveNode), hoàn tác/làm lại, thêm hình. Bằng chứng: cc-build.sh all PASS với báo cáo test mới (TESTS_RUN=13); CanvasControllerTest 13 chạy, 0 lỗi; tổng 57 test / 7 module / 0 lỗi; APK debug SHA256 `165656a12d06dc834b5200116829f1f5dbfe62ac0493558a1704e591221288bb`, 63266885 byte, chỉ arm64-v8a; ui-auto thấy chữ Ceiling Canvas (ui-auto:fused); khởi động nguội 564 ms; hai mô hình nguyên sau cài lại; ui-auto tìm chữ Thêm hình sau khi mở lại app: thấy.
- Thiết kế (Bosz duyệt 2026-12-16): (1) gói dev.bosz.ceilingcanvas.canvas trong :app; CanvasController thuần (không Compose/Android), giao diện mỏng. (2) Cử chỉ: chạm chọn nút trên cùng hoặc bỏ chọn; một ngón đặt lên nút đang chọn thì kéo nút; một ngón ở chỗ khác thì kéo canvas; hai ngón thì thu phóng và kéo. (3) Kéo nút là xem trước tạm thời, thả mới phát đúng một MoveNode (tọa độ đích tuyệt đối, dịch chuyển 0 thì không phát lệnh); hai ngón khi đang kéo nút thì hủy kéo. (4) Thanh dưới có ba nút chữ Hoàn tác, Làm lại, Thêm hình (không dùng biểu tượng, để ui-auto tìm theo chữ). (5) Tài liệu mẫu ban đầu dựng bằng lệnh nhưng lịch sử hoàn tác rỗng; trạng thái giữ trong remember nên xoay màn hình làm mất tài liệu cho đến M9. (6) Tiêu đề là Text('Ceiling Canvas') ở TopAppBar để cc-build.sh tìm đúng chữ. (7) Thêm testImplementation(libs.junit) vào app/build.gradle.kts; MainActivity.kt thay bằng CanvasScreen (bản gốc ở backup).
- Đính chính: bộ test điều khiển có 13 test (kế hoạch ghi ~14; một kiểm previewOffset gộp vào test kéo canvas). Khởi động nguội vượt 500 ms chỉ là cảnh báo của cc-build.sh (WARN), không đổi kết quả.
- Chưa đo: số khung giật ở 120 Hz và hành vi cử chỉ thật bằng ui-auto (M8c); đo baseline trước rồi chốt ngưỡng. Compose vẽ chữ bằng drawText nên cần theo dõi chi phí khi tài liệu nhiều nút.

### File M8b (:app)

| File | SHA256 |
| :--- | :--- |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/canvas/CanvasController.kt` | `18e69a39ec5b1c9e3d682fc792764ac2c46be6eb602142d1da37f128738a36d8` |
| `app/src/test/kotlin/dev/bosz/ceilingcanvas/canvas/CanvasControllerTest.kt` | `56aa2033b08617b9e4b29259014468e9d3c6f77c315b526146d54c7d0958eb22` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/canvas/CanvasScreen.kt` | `9e48d8b605af0ab34d22f54e63d8183ea4cf624d7e2ed998a3381099ad66d8f4` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/MainActivity.kt` | `f44400f74a30641a74ec47941a7554b67681a1ca32e6a33de7260cb806761272` |
| `app/build.gradle.kts` | `1661fbab15f18f58175286ea8e3761cafd237977afe845baebb02db179a65667` |

- Bản đồ file hiện hành = mục 25 (tại a7c0d08) cộng bảng mục 26 (M7), mục 27 (M8a) và bảng trên; MainActivity.kt và app/build.gradle.kts ở bảng trên thay cho SHA256 cũ.

## 29. M8c baseline đo giật ở 120 Hz (cập nhật 2026-12-16 08:09:19 +0700, session m8c-measure2-20261216_080919)

- Đo trên APK M8b (commit c587319), màn hình 1280x2772 mật độ 520, chế độ màn hình mActiveModeId=3 trước và mActiveModeId=3 sau. Khởi động nguội 5 lần (ms): 365 360 385 346 346; trung vị 360 (lần chạy trước dừng ở hiệu chuẩn: 427 349 344 343 407). Kết quả đầy đủ: artifacts/m8c-baseline-m8c-measure2-20261216_080919.txt.
- Phương pháp: mở app, đợi 4 s, gfxinfo reset, bơm cử chỉ bằng ui-auto, đọc gfxinfo. Mỗi lần gọi ui-auto có chi phí khởi chạy nên chỉ tính khung được vẽ khi có cử chỉ. Ngân sách khung: 8,33 ms ở 120 Hz; mốc phần trăm của gfxinfo làm tròn mili-giây.
- Hiệu chuẩn: đỉnh canvas 360 px (tính từ khung trắng, khớp tiêu đề), nút mẫu (481, 685) px; màu nút trong ảnh chụp là (66, 134, 222), lệch so với #1E88E5 nên dùng màu lấy mẫu làm tham chiếu; pinch dùng cách đọc tám số kiểu A (xác nhận qua chiều rộng điểm xanh của nút); kéo nút S3 xác nhận kéo đúng nút (điểm xanh dịch 200 px, khung trắng dịch 0 px).

| Kịch bản | Khung | Giật | p50 ms | p90 ms | p95 ms | p99 ms | Missed Vsync | High input | Slow UI | Slow draw | Deadline missed | Giây |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| S0 nghỉ 3 s | 0 | 0 (0.0%) | 4950 | 4950 | 4950 | 4950 | 0 | 0 | 0 | 0 | 0 | 3 |
| S1 kéo canvas | 854 | 8 (0.94%) | 7 | 7 | 9 | 12 | 0 | 1524 | 8 | 0 | 8 | 14 |
| S2 thu phóng | 848 | 39 (4.6%) | 14 | 17 | 19 | 24 | 0 | 1608 | 39 | 2 | 39 | 18 |
| S3 kéo nút | 538 | 5 (0.93%) | 7 | 7 | 8 | 12 | 0 | 871 | 5 | 0 | 5 | 11 |
| S4 30 hình, kéo canvas | 1014 | 0 (0.0%) | 7 | 7 | 8 | 12 | 0 | 2028 | 0 | 0 | 0 | 14 |

- Nhiệt và pin: trước:  status: 3; level: 40; temperature: 357; Capacity level: 3;; sau:  status: 3; level: 39; temperature: 357; Capacity level: 3;
- Chưa chốt ngưỡng chấp nhận; đề xuất ngưỡng và quyết định tối ưu (nếu cần) sau khi mày xem baseline. Giới hạn: ui-auto chạy từ Termux nền trong lúc đo; chỉ một lượt đo mỗi kịch bản.

## 30. M8c-2, phát hiện build/dexopt và công tắc ccDebuggable (cập nhật 2026-12-16 08:48:53 +0700, session m8d0-aapt2-20261216_084853)

- M8c-2 (trước AOT, session m8c2-framestats-20261216_082350, tệp artifacts/m8c2-framestats-m8c2-framestats-20261216_082350.txt): mỗi lượt khởi động lại app, gfxinfo reset, một cử chỉ, dumpsys gfxinfo framestats; lấy cụm khung cuối (tách cụm khi hai khung cách nhau hơn 300 ms); 3 lượt mỗi nhóm; pinch kiểu A (ngón 1: x1,y1 đến x2,y2; ngón 2: x3,y3 đến x4,y4). Bảng gộp 3 lượt (giai đoạn tính bằng ms; Pre là từ vsync đến bắt đầu duyệt giao diện):

| Nhóm | Khung (gfx) | n | Nhịp TV ms | % <12 / 12-24 / 24-50 / >=50 | Chu kỳ ms | Tổng p50/p90/max | Vẽ UI p50/p90 | Pre/Duyệt/Sync | Lệnh GPU/Swap |
| :--- | ---: | ---: | ---: | :--- | ---: | :--- | :--- | :--- | :--- |
| S1 (gộp 3 lượt) | - | 116 | 8.3 | 100.0/0.0/0.0/0.0 | 11.6 | 7.45/8.34/10.98 | 0.95/1.07 | 5.09/0.04/0.03 | 0.3/0.97 |
| S2in (gộp 3 lượt) | - | 166 | 8.31 | 61.3/38.7/0.0/0.0 | 177.91 | 13.39/17.57/22.19 | 1.98/2.47 | 7.86/0.06/0.05 | 0.85/1.59 |
| S2out (gộp 3 lượt) | - | 200 | 8.31 | 61.9/37.6/0.5/0.0 | 211.23 | 13.81/18.93/31.69 | 2.05/2.6 | 7.97/0.06/0.05 | 0.51/1.84 |

- Hiệu chỉnh sau M8c-2: ngưỡng >= 40 khung mỗi lượt S1 là sai (cú vuốt 300 ms chỉ có 38 đến 39 khung ở 120 Hz); số khung gfxinfo gấp khoảng 2 lần số hàng framestats ở cả 9 lượt (ví dụ 80 so với 39; chưa rõ nguyên nhân), nên cột Khung ở mục 29 cần đọc với giới hạn này; FrameDeadline của S2 xa bất thường (trung vị 178 đến 211 ms) nên tỉ lệ giật của gfxinfo ở S2 không phản ánh việc bỏ lỡ nhịp, dùng tổng thời gian khung và tỉ lệ khoảng cách khung từ 12 ms trở lên; cờ framestats của mọi khung bằng 32.
- Build và dexopt: app debuggable (cờ DEBUGGABLE), cc-build.sh build bằng :app:assembleDebug; dexopt ban đầu status=run-from-apk. Lệnh cmd package compile -m speed -f trả Success nhưng dexopt chỉ lên status=verify (session m8c3-aot-20261216_083355 dừng UNKNOWN); sau cmd package compile --reset vẫn status=verify. Trước khi sửa, app/build.gradle.kts (43 dòng) không có buildTypes, không signingConfig, không rút gọn mã. Thiết bị 2506BPN68G, Android 17 (sdk 37); AGP 9.5.3, Kotlin 2.5.0, KSP 2.3.15, Compose BOM 2026.12.00.
- Công tắc ccDebuggable (session m8d0-ccdebuggable-20261216_084327, chưa commit): thêm khối buildTypes { debug { isDebuggable = providers.gradleProperty("ccDebuggable").getOrElse("true") != "false" } } vào app/build.gradle.kts. SHA256 app/build.gradle.kts trước: 1661fbab15f18f58175286ea8e3761cafd237977afe845baebb02db179a65667; sau: 79173b4ee2549109c96f745500df69cad25f9ccc2e5c8a6483802b8a7b78c204. Backup bản gốc: /data/data/com.termux/files/home/None/backup/ceiling-canvas/m8d0-ccdebuggable-20261216_084327/build.gradle.kts.orig. cc-build.sh check PASS; build B mất 1m47s, build A 26s, cả hai ZIPALIGN, SIGNATURE, METADATA, ARTIFACT_VERIFY PASS.
- APK mặc định (A, vẫn debuggable theo aapt2): /data/data/com.termux/files/home/ceiling-canvas/app/build/outputs/apk/debug/app-debug.apk, SHA256 d0c9887abd123daeb3e25048b94e4706c9c5038d61e576e0b464375a02fdaa84. APK không debuggable (B, -PccDebuggable=false): bản sao artifacts/apk/ceiling-canvas-nodebug-m8d0-ccdebuggable-20261216_084327.apk, SHA256 5aeefc817a47acae4b52cd0d15d1255b131b184c98c1e7ec51b9c0b06296439c. Kiểm bằng aapt2 dump badging và dump xmltree (log của cc-build.sh không in cờ debuggable nên không dùng để kiểm). Máy hiện vẫn cài APK M8b cũ (SHA256 165656a1...), chưa cài B.
- Giới hạn: bản B vẫn ký khóa debug, không R8, không baseline profile, còn ui-tooling; chỉ đo cận trên chi phí khi không debuggable.

## 31. M8c-4a: đối chứng debug (verify) và bản không debuggable cài mới (cập nhật 2026-12-16 08:52:42 +0700, session m8c4a-20261216_085242)

- Mục đích: tách hiệu ứng của cờ debuggable khỏi trạng thái dexopt. C0: APK M8b debuggable đang cài, dexopt status=verify. B1: APK B (không debuggable, SHA256 5aeefc817a47acae4b52cd0d15d1255b131b184c98c1e7ec51b9c0b06296439c, build bằng -PccDebuggable=false) cài bằng cc-build.sh install --apk, dexopt sau cài status=speed-profile (cuối phép đo status=speed-profile), cờ gói  pkgFlags=[ HAS_CODE ALLOW_CLEAR_USER_DATA ]. Cùng phương pháp M8c-2: khởi động lại app mỗi lượt, một cử chỉ, framestats, 3 lượt mỗi nhóm; S1 cần >= 30 khung, S2 mỗi pha >= 40 khung; pinch kiểu A.
- Khởi động nguội (ms): M8c-2 (debug, run-from-apk): 365 360 385 346 346 (trung vị 360); C0 (debug, verify): 337 204 197 224 222 (trung vị 222); B1 (không debuggable, cài mới): 147 146 145 168 153 (trung vị 147).
- Bảng (ms; Lên lịch p90 là p90 của đoạn từ vsync đến bắt đầu xử lý chạm; Chạm là xử lý sự kiện chạm; Dựng lại là animation và dựng lại Compose trước khi duyệt giao diện; Vẽ UI là ghi lệnh vẽ; hàng Δ là hiệu giữa hai hàng liền trên):

| Nhóm | Lúc | n | Tổng p50 | Tổng p90 | Tổng max | % khoảng >=12 ms | Lên lịch p90 | Chạm p50 | Dựng lại p50 | Vẽ UI p50 | Swap p50 |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| S1 kéo canvas | M8c-2 (debug, run-from-apk) | 116 | 7.45 | 8.34 | 10.98 | 0.0 | 0.9 | 1.86 | 2.48 | 0.95 | 0.97 |
| S1 kéo canvas | C0 (debug, verify) | 116 | 7.55 | 8.1 | 9.84 | 0.9 | 0.88 | 1.83 | 2.5 | 1.0 | 0.94 |
| S1 kéo canvas | B1 (không debuggable, cài mới) | 120 | 3.79 | 4.44 | 6.73 | 0.9 | 0.75 | 0.65 | 0.53 | 0.42 | 0.97 |
| S1 kéo canvas Δ C0 - M8c-2 | | | +0.10 | -0.24 | -1.14 | +0.90 | -0.02 | -0.03 | +0.02 | +0.05 | -0.03 |
| S1 kéo canvas Δ B1 - C0 | | | -3.76 | -3.66 | -3.11 | +0.00 | -0.13 | -1.18 | -1.97 | -0.58 | +0.03 |
| S2 mở | M8c-2 (debug, run-from-apk) | 166 | 13.39 | 17.57 | 22.19 | 38.7 | 4.6 | 2.37 | 3.81 | 1.98 | 1.59 |
| S2 mở | C0 (debug, verify) | 167 | 13.19 | 16.31 | 20.65 | 36.6 | 4.15 | 2.27 | 3.76 | 2.01 | 1.59 |
| S2 mở | B1 (không debuggable, cài mới) | 168 | 6.12 | 8.13 | 10.59 | 36.4 | 0.97 | 0.8 | 0.65 | 0.88 | 1.5 |
| S2 mở Δ C0 - M8c-2 | | | -0.20 | -1.26 | -1.54 | -2.10 | -0.45 | -0.10 | -0.05 | +0.03 | +0.00 |
| S2 mở Δ B1 - C0 | | | -7.07 | -8.18 | -10.06 | -0.20 | -3.18 | -1.47 | -3.11 | -1.13 | -0.09 |
| S2 chụm | M8c-2 (debug, run-from-apk) | 200 | 13.81 | 18.93 | 31.69 | 38.1 | 5.61 | 2.42 | 3.82 | 2.05 | 1.84 |
| S2 chụm | C0 (debug, verify) | 200 | 13.52 | 17.31 | 28.97 | 39.6 | 4.33 | 2.31 | 3.76 | 2.05 | 3.2 |
| S2 chụm | B1 (không debuggable, cài mới) | 204 | 7.19 | 8.57 | 18.82 | 34.8 | 1.04 | 0.87 | 0.71 | 0.97 | 3.04 |
| S2 chụm Δ C0 - M8c-2 | | | -0.29 | -1.62 | -2.72 | +1.50 | -1.28 | -0.11 | -0.06 | +0.00 | +1.36 |
| S2 chụm Δ B1 - C0 | | | -6.33 | -8.74 | -10.15 | -4.80 | -3.29 | -1.44 | -3.05 | -1.08 | -0.16 |

- Nhiệt và pin: trước:  status: 3; level: 32; temperature: 371; Capacity level: 3;; sau C0:  status: 3; level: 31; temperature: 370; Capacity level: 3;; sau B1:  status: 3; level: 31; temperature: 373; Capacity level: 3;
- Trạng thái máy sau khối này: APK B (không debuggable) đang cài; khối 2 sẽ đo AOT rồi cài lại APK A (debuggable). Giới hạn: 3 lượt mỗi nhóm; B vẫn ký khóa debug, không R8, không baseline profile; chưa diễn giải trong sổ.

## 32. M8c: kết luận hiệu năng và quy trình đo (cập nhật 2026-12-16 08:59:04 +0700, session m8c-close-20261216_085904)

- Kết quả chính (framestats, tổng thời gian khung p50/p90/max, ms; ngân sách 120 Hz là 8,33 ms): bản không debuggable B1 (cài mới, dexopt speed-profile): S1 kéo canvas 3,79/4,44/6,73; S2 mở 6,12/8,13/10,59; S2 chụm 7,19/8,57/18,82. Bản debug C0 (dexopt verify): S1 7,55/8,10/9,84; S2 mở 13,19/16,31/20,65; S2 chụm 13,52/17,31/28,97. Khởi động nguội trung vị: M8c-2 360 ms (debug, run-from-apk); C0 222 ms (debug, verify); B1 147 ms. Bảng đầy đủ ở mục 31.
- Diễn giải: chi phí khung của bản debug gần gấp đôi bản không debuggable ở mọi giai đoạn CPU (chạm, dựng lại, vẽ UI). Trạng thái dexopt run-from-apk so với verify không đổi chi phí khung (chỉ đỡ khoảng 138 ms khi khởi động nguội). B1 đổi đồng thời cờ debuggable và biên dịch speed-profile nên không tách riêng được hai yếu tố; bản debuggable không thể biên dịch AOT (cmd package compile -m speed -f trả Success nhưng dexopt chỉ lên verify). Các tối ưu mã vẽ (cache chữ, giảm phạm vi dựng lại) không cấp bách cho M8.
- Hiệu chỉnh: tỉ lệ khoảng cách khung từ 12 ms trở lên ở S2 gần như không đổi giữa C0 và B1 (S2 mở 36,6 và 36,4 phần trăm; S2 chụm 39,6 và 34,8 phần trăm) dù thời gian khung giảm một nửa, còn S1 là 0,9 phần trăm. Khả năng cao do cách bơm sự kiện hai ngón của YADB -pinch, chưa kiểm bằng đếm sự kiện chạm. Không dùng chỉ số này để kết luận app bỏ lỡ nhịp.
- Ngưỡng chấp nhận (đã duyệt) cho bản không debuggable, đo bằng framestats: tổng thời gian khung p90 <= 8,33 ms và tối đa <= 20 ms cho kéo canvas, kéo nút, thu phóng. Hiện: S1 đạt; S2 mở đạt sát (p90 8,13 ms); S2 chụm WARN (p90 8,57 ms, giai đoạn swap p50 3,04 ms).
- Quy trình đo hiệu năng về sau: build bản không debuggable bằng bash scripts/cc-build.sh debug -- -PccDebuggable=false, cài bằng bash scripts/cc-build.sh install --apk <APK>, đo bằng dumpsys gfxinfo framestats (lấy cụm khung cuối; số khung của gfxinfo đếm gấp khoảng 2 lần framestats nên không dùng làm thước đo), rồi cài lại bản debug mặc định (cc-build.sh debug rồi install). Đo cử chỉ bằng ui-auto: swipe x1 y1 x2 y2 và pinch kiểu A (ngón 1: x1,y1 đến x2,y2; ngón 2: x3,y3 đến x4,y4), --duration tính bằng ms.
- Trạng thái máy cuối session: APK A (debug mặc định, SHA256 d0c9887abd123daeb3e25048b94e4706c9c5038d61e576e0b464375a02fdaa84) đã cài lại, cờ gói  pkgFlags=[ DEBUGGABLE HAS_CODE ALLOW_CLEAR_USER_DATA ], dexopt status=run-from-apk, mở app TotalTime 375 ms, ui-auto thấy tiêu đề. Cây git còn thay đổi chưa commit ở app/build.gradle.kts (SHA256 79173b4ee2549109c96f745500df69cad25f9ccc2e5c8a6483802b8a7b78c204) chờ khối commit; HEAD vẫn c587319.

## 33. Commit công tắc ccDebuggable và đóng M8 (cập nhật 2026-12-16 09:05:04 +0700, session m8-commit2-20261216_090504)

- Commit c5efa6f (c5efa6f2438b4b6e5e65592ea1bfaf40778a98fb): build(app): add -PccDebuggable switch for non-debuggable perf builds. Chỉ app/build.gradle.kts (+6 dòng), SHA256 tệp 79173b4ee2549109c96f745500df69cad25f9ccc2e5c8a6483802b8a7b78c204, cha c587319, nhánh main. Trước khi commit chạy cc-build.sh test -- --rerun-tasks: TESTS_RUN=57 TESTS_FAILED=0 (log /data/data/com.termux/files/home/None/tmp/ceiling-canvas/m8-commit2-20261216_090504-ChVP6y/test.log). Lần chạy test thường trước đó trả UNKNOWN (TESTS_RUN=0, gradle bỏ qua tác vụ test vì đầu vào không đổi; log /data/data/com.termux/files/home/None/tmp/ceiling-canvas/m8-commit-20261216_090056-fP8fTg/test.log).
- Trạng thái nguồn: cây sạch. APK debug đang cài trên máy (A, SHA256 d0c9887abd123daeb3e25048b94e4706c9c5038d61e576e0b464375a02fdaa84) được build từ đúng nội dung nguồn đã commit (tệp build.gradle.kts khớp SHA256 79173b4ee2549109c96f745500df69cad25f9ccc2e5c8a6483802b8a7b78c204). android-build không đổi.
- Cột mốc M8: M8a f96f24e; M8b c587319; công tắc đo hiệu năng c5efa6f (kết luận hiệu năng ở mục 32).
- Lưu ý cho lần sau: muốn xác nhận test sau thay đổi chỉ ở cấu hình thì dùng cc-build.sh test -- --rerun-tasks (gradle caching bật nên test thường có thể UP-TO-DATE và cc-build.sh báo UNKNOWN).
- Tiếp theo (chờ duyệt): M9 :storage (lưu và mở tài liệu); cần khảo sát trước (đọc module storage hiện có, phụ thuộc room3, datastore, serialization trong catalog, cách Document được tuần tự hóa) rồi đề xuất kế hoạch.

## 34. M9a: codec JSON cho nút, màu và nhật ký lệnh (cập nhật 2026-12-16 09:56:47 +0700, session m9a-close-20261216_095647)

- Commit 2305fb2 (2305fb206c593f9305d8b63cfffa051f1de00573): feat(model,commands): public JSON codec for nodes and paints, deterministic command log encoding (milestone 9a). Cha c5efa6f, nhánh main, đúng 4 tệp (+398/-8 dòng). Session thực thi: m9a-codec-20261216_094849; session kiểm lại và ghi sổ: m9a-close-20261216_095647.
- API công khai mới ở :model (DocumentJson): quote, number, encodeNode, decodeNode(JsonObject), encodePaint, decodePaint(raw), parseObject, parseArray; lớp công khai JsonObject (has, str, strOrNull, f, l, longOrNull, obj, arr, keys, raw; constructor internal). Định dạng JSON của tài liệu không đổi (encode/decode giữ nguyên, test cũ vẫn PASS).
- :commands: CommandJson (encode/decode lệnh, encodeEvent/decodeEvent, encodeLog/decodeLog, SCHEMA_VERSION = 1). Hình dạng: create {t,node,parent,index}; move {t,id,x,y}; resize {t,id,w,h}; paint {t,id,paint}; delete {t,id}; sự kiện {e:exec,cmd}|{e:undo}|{e:redo}. Khóa theo thứ tự cố định, không khoảng trắng; lệnh nghịch đảo không lưu vì replay tự dựng lại; giải mã từ chối loại lạ, khóa thiếu, JSON hỏng, số không hữu hạn, index ngoài phạm vi.
- Sắc thái đã biết: số ghi qua num nên -0.0f thành chuỗi 0 và giải mã ra 0.0f; test phát lại so sánh bằng DocumentJson.encode, không bằng equals của EditorState. Giới hạn cũ của replay (khoảng trống ID làm nextSeq thấp hơn) vẫn còn.
- Bằng chứng: cc-build.sh test lần 1 (mã đổi): 73 chạy, 0 lỗi, 30 s; cc-build.sh debug lần 2: PASS, 15 s, APK debug SHA256 12d5e67a2589e96f77ebdf4ac3723c8febd3c7a7185c9348524318db331cea56 (chưa cài; máy vẫn cài APK debug cũ d0c9887a...); cc-build.sh test -- --rerun-tasks lần 3: 73 chạy, 0 lỗi, 34 s. JsonApiTest 9/9, CommandJsonTest 7/7; tổng 57 cũ + 16 mới.
- KSP: không có dòng lỗi snapshots ở cả ba log. :storage:kspDebugKotlin chạy thật ở lần 1 (sau khi :model đổi) và lần 3 (ép chạy lại), đều thành công với ksp.incremental=false; ở lần 2 là UP-TO-DATE nên chưa tái hiện đúng kịch bản lỗi (KSP phải chạy ở lần gọi thứ hai sau khi :model đổi). Phép thử bền chưa kết luận đầy đủ; kiểm lại khi :storage đổi ở M9b.
- Đính chính: VERIFY của khối thực thi ban đầu báo FAIL do phép so băm tệp đã theo dõi không loại trừ ba tệp mới sau commit (sai ở phép kiểm, không phải ở mã); khối kiểm lại loại trừ ba tệp mới thì các tệp khác y nguyên, bốn tệp trong commit khớp SHA256.

| File | SHA256 |
| :--- | :--- |
| `model/src/main/kotlin/dev/bosz/ceilingcanvas/model/DocumentJson.kt` | `836f818bc3ffd60f8645a9f2249f511be38a58b0095f8e0e68fdcb4d81977b58` |
| `commands/src/main/kotlin/dev/bosz/ceilingcanvas/commands/CommandJson.kt` | `15d06f97af0fdbaeb7be6313205e7ec44cd73b6a31a641b76c8175f8f18d90bf` |
| `model/src/test/kotlin/dev/bosz/ceilingcanvas/model/JsonApiTest.kt` | `31f74f650294714cc8377e773518570a717ea22b4d610e2990b04c046bdb9175` |
| `commands/src/test/kotlin/dev/bosz/ceilingcanvas/commands/CommandJsonTest.kt` | `a5cdda71771ecccfa9d3a11bf0224e9bc6efdd9f74028aac0b26cf3eea2c6e23` |

- Tiếp theo (chờ duyệt): M9b :storage (schema Room v1 mới gồm project và event, exportSchema, ProjectRepository, test logic với kho giả); bước đầu là khảo sát Room 3 (đối số schemaLocation, cách kiểm) và thiết kế bảng.

## 35. M9b-1: :storage Room schema v1 và kho dự án (cập nhật 2026-12-16 10:39:18 +0700, session m9b1-close-20261216_103918)

- Commit c7be1b5 (c7be1b555500f5728ff301b7d7295758c1f3fabd): feat(storage): room schema v1 for projects and event log with repository (milestone 9b-1). Cha 2305fb2, nhánh main, 14 tệp (+750/-6 dòng): 6 sửa, 7 mới, 1 schema.
- Schema Room v1 (thay khung M1; canvas.db chưa từng được tạo trên máy nên không cần migration; exportSchema = true; identityHash 620ca5d12b4d150d...): project(id khóa chính, name, createdAtEpochMs, updatedAtEpochMs, docSchema, logSchema, baseJson, snapshotJson, snapshotSeq); event(projectId, seq, json; khóa chính ghép (projectId, seq); khóa ngoại project(id) ON DELETE CASCADE). Đã bỏ upsert với REPLACE vì REPLACE xóa hàng cha rồi chèn lại, kéo theo cascade xóa hết sự kiện.
- Mã: ProjectDao (insert mặc định ABORT, summaries chỉ lấy id/name/updatedAt, find, rename, updateSnapshot, rebase, touch, delete); EventDao (insertAll, forProject theo seq, count, deleteAll); ProjectStore (giao diện mức dòng); RoomProjectStore (cài đặt trên Room, giao dịch bằng withReadTransaction và withWriteTransaction trong androidx.room3); ProjectRepository (create, append có cờ cần nén khi hơn 1000 sự kiện, saveSnapshot, compact, rename, delete, summaries, load). load phát lại base cộng sự kiện (giữ lịch sử hoàn tác); khi snapshotSeq bằng số sự kiện thì đối chiếu ảnh chụp bằng DocumentJson.encode; phát lại lỗi, ảnh chụp lệch hoặc phiên bản nhật ký lạ thì lùi về ảnh chụp kèm ghi chú; phiên bản tài liệu lạ hoặc cả ảnh chụp hỏng thì Unreadable.
- Build: plugin androidx.room3 3.0.3 (catalog [plugins] room3, gốc apply false, :storage áp dụng, room3 { schemaDirectory("$projectDir/schemas") }) chạy tốt cùng AGP 9.5.3 và ksp.incremental=false; schema xuất ra storage/schemas/dev.bosz.ceilingcanvas.storage.db.CanvasDatabase/1.json; :storage phụ thuộc thêm :commands.
- Bằng chứng: cc-build.sh test -- --rerun-tasks PASS, TESTS_RUN=89 TESTS_FAILED=0 (73 cũ + 16 mới), ProjectRepositoryTest 16/16; cc-build.sh debug PASS, APK debug SHA256 ab95e5d681a9a65d193430ca548dc41187331feea47a38b187fc06c5cd1e5ffb (chưa cài lên máy; máy vẫn cài APK debug cũ). 0 dòng lỗi KSP snapshots.
- KSP: kspDebugKotlin chạy thật sau khi :model đổi (M9a) và sau khi :storage đổi (M9b-1) đều thành công; lần gọi thứ hai là UP-TO-DATE nên kịch bản lỗi gốc (KSP chạy lần hai mà mã không đổi) vẫn chưa tái hiện; phép thử bền chưa kết luận đầy đủ.
- Sự cố đã xử lý: lần chạy đầu cc-build.sh test báo FAIL "test làm đổi source" dù Gradle PASS, vì build tạo mới tệp schema trong cây mã (ảnh chụp mã nguồn của cc-build.sh lệch đúng một tệp). Không phải lỗi mã. Khi tệp schema đã có sẵn và nội dung ổn định thì chạy lại PASS. Lưu ý vận hành: mỗi lần phiên bản schema Room đổi (ví dụ lên v2) sẽ tạo tệp schema mới và lặp lại hiệu ứng một lần này; xử lý bằng chạy lại sau khi tệp đã tồn tại.
- Chưa kiểm chứng (thuộc M9b-2): SQL thật chạy trên máy (chèn trùng khóa bị ABORT, cascade khóa ngoại với PRAGMA foreign_keys, truy vấn UPDATE/DELETE trả Int, giao dịch) và dữ liệu còn nguyên sau adb install -r. Tuyệt đối không dùng pm clear hay gỡ cài đặt khi kiểm tra: filesDir chứa hai mô hình AI (khoảng 3 GB).

| File | SHA256 |
| :--- | :--- |
| `build.gradle.kts` | `188ed6f1f2085a0c280fd57a4d92c0ab4cd3298542c8e1c4cb03eb2b304ed6be` |
| `gradle/libs.versions.toml` | `7c97d160f45f745c4a8d09391bd3f5d4342327c132cbe3634a069fe6a2deb9d3` |
| `storage/build.gradle.kts` | `0ba7ebbf2db81741b5eb184f746d97dc519bd70451a5ce0f489d40c69d419cb4` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/ProjectEntity.kt` | `9c05da6974b3e0bd4af34c1b3d8e34ee6a840bfe96482ec5de0f25c7d3c3189e` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/ProjectDao.kt` | `8b30364d268f58ecb6dc2e2a9edcea0d07ca5fc4a8881272d887499149b88b59` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/CanvasDatabase.kt` | `477a8166e4419653595d6eb5988720d6af2e0f5254a69d2ef5e91bc598b9e4e6` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/EventEntity.kt` | `277895b09c079da084679d2f9e603dd4339de4e9a41e244d03e68360a7802bb0` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/EventDao.kt` | `b1f947cb69a3a0a5477211ca0fd0e07b1e56857878df6b0592f336b7a35a6c86` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/db/RoomProjectStore.kt` | `dc46f574f944231d00593e54d014478d744f3d051add2a3a661ecef4d6e651c9` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/ProjectStore.kt` | `b1191305e48598fc1f5140b7c33d130df8fd494f4f3240683a9d41f1cb70df7a` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/ProjectRepository.kt` | `026060254c0aac088c33e49dff3b4721811925711e6dfe6c5e9735319a487efe` |
| `storage/src/test/kotlin/dev/bosz/ceilingcanvas/storage/FakeProjectStore.kt` | `e598ea1c389d46c18e497ec3b19f33c5db6ca026bab1a632ac670af6d6c7fa86` |
| `storage/src/test/kotlin/dev/bosz/ceilingcanvas/storage/ProjectRepositoryTest.kt` | `dfcf04aab91cd75ef3d156596cbc90cf9109847f90562581c03dac237375fad3` |
| `storage/schemas/dev.bosz.ceilingcanvas.storage.db.CanvasDatabase/1.json` | `2517689e16a2bb5cbaa98fbe0dff2321083e48747ef650c6782241aa89057d3e` |

- Tiếp theo (chờ duyệt): M9b-2 (StorageSelfTest debug-only trong storage/src/debug, hoạt động kích hoạt ở app/src/debug, canvas-selftest.db riêng, các pha write, verify sau install -r, cleanup; kéo tệp db bằng run-as và đối chiếu bằng sqlite3 của Python), rồi M9c (nối vào app: nối sự kiện ngay, chụp sau 1 giây yên lặng và khi onStop, nén khi hơn 1000 sự kiện, mở lại dự án gần nhất).

## 36. M9b-2: tự kiểm tra Room thật trên máy (cập nhật 2026-12-16 11:16:16 +0700, session m9b2-close-20261216_111616)

- Commit db82598 (feat(storage): debug-only on-device storage self-test, milestone 9b-2): 3 tệp, +339 dòng. Commit 9755327 (fix(debug): make storage self-test one-shot per run token and clean up leftover lock file, milestone 9b-2b): 2 tệp, +21/-2 dòng. Nhánh main; cha của commit đầu là c7be1b5.
- Công cụ (chỉ bản debug): StorageSelfTest ở storage/src/debug/kotlin/dev/bosz/ceilingcanvas/storage/selftest/, StorageSelfTestActivity ở app/src/debug/kotlin/dev/bosz/ceilingcanvas/debug/, khai báo trong app/src/debug/AndroidManifest.xml. Dùng cơ sở dữ liệu riêng canvas-selftest.db với AndroidSQLiteDriver thật, ba pha write, verify, cleanup. Bắt buộc truyền phase và run (mã duy nhất); hoạt động ghi các mã đã xử lý vào files/storage-selftest/.runs và bỏ qua mã đã dùng; không có phase hoặc run thì không làm gì. Logcat chỉ in tóm tắt (nhãn CC_STORAGE_SELFTEST, có phase, run, overall, failed, timings), JSON đầy đủ nằm ở files/storage-selftest/.
- Cách chạy: adb shell am start -W -n dev.bosz.ceilingcanvas/dev.bosz.ceilingcanvas.debug.StorageSelfTestActivity --es phase <write|verify|cleanup> --es run <mã duy nhất>; đọc kết quả bằng adb exec-out run-as dev.bosz.ceilingcanvas cat files/storage-selftest/<tệp>.json; kéo DB bằng run-as cat databases/canvas-selftest.db. Quy tắc: force-stop và HOME trước khi install -r; không bao giờ dùng pm clear hay gỡ cài đặt (filesDir chứa hai mô hình AI khoảng 3 GB).
- Kết quả trên máy (APK debug SHA256 a53db1a947d4d35c22ae58624aaaa731eb4c389ba804fd18ddd83aa8e215da99, đang cài trên máy): write 25/25 (chèn trùng khóa bị SQLiteConstraintException; sự kiện mồ côi bị từ chối nên khóa ngoại thật sự bật; xóa dự án kéo theo xóa sự kiện; giao dịch ném lỗi quay lui đúng; nối vào dự án không tồn tại không để lại dòng; nén, tải lại, đổi tên, sắp xếp đúng; nối 1001 sự kiện 25 đến 35 ms, tải và phát lại 91 đến 101 ms). Đối chiếu độc lập bằng sqlite3 Python: integrity_check và foreign_key_check sạch, bảng và cột đúng, khóa ngoại CASCADE, seq liên tục (11, 1, 1001), mọi JSON hợp lệ, identity_hash DB trùng schema (620ca5d12b4d150d...).
- Bền vững qua cài đè: sau install -r khi app còn mở (hệ thống vẫn mở lại hoạt động nhưng hoạt động bỏ qua mã đã xử lý) không có JSON mới, DB giống hệt (SHA256 rút gọn 64c4e3f0e850), mã run chỉ ghi một lần; verify PASS 9/9 hai lần (một sau cài đè khi mở, một sau force-stop rồi cài đè), tải lại 1001 sự kiện 124 đến 125 ms; cleanup 2/2 và databases sạch hoàn toàn (kể cả .lck); hai kiểm thử bảo vệ (mã run trùng, mở không tham số) đều không làm gì. Hai mô hình AI trong files y nguyên.
- Sự cố và bài học: (1) kiểm debuggable bằng grep -q sau đường ống với pipefail báo sai vì dumpsys bị cắt SIGPIPE; đọc từ tệp. (2) adb install -r khi một hoạt động đang ở foreground làm hệ thống mở lại hoạt động đó với intent cũ; ở bản đầu (phase mặc định write) nó chạy lại pha write và bị force-stop của pha verify cắt giữa chừng, để lại DB dở dang (không phải lỗi Room). Sửa bằng mã run và bỏ qua mã đã xử lý. (3) Context.deleteDatabase trả false khi DB chính đã vắng nên pha cleanup trên trạng thái chỉ còn .lck báo deleted=false (no-leftover-files vẫn đạt); giới hạn đã biết, không sửa mã. (4) logcat -b all còn giữ dòng cũ ở bộ đệm sự kiện, không dùng khớp tên lớp để kết luận tái hiện; dùng tiến trình, số tệp JSON và nội dung DB.
- Giới hạn chưa kiểm: app thật chưa dùng ProjectRepository (canvas.db của app chưa được tạo); chưa kiểm tắt máy hoặc kill giữa giao dịch; chưa kiểm nhiều tiến trình; kịch bản lỗi KSP gốc chưa tái hiện.
- Kết quả JSON và thống kê DB lưu ở /data/data/com.termux/files/home/None/active/ceiling-canvas/artifacts/storage-selftest-m9b2e2-device-20261216_111303 (không ghi SHA256 của sổ).

| File | SHA256 |
| :--- | :--- |
| `app/src/debug/AndroidManifest.xml` | `97142b875dc472ed60030ed14a2604548a0ddba370d1912e883802a642c2bc32` |
| `app/src/debug/kotlin/dev/bosz/ceilingcanvas/debug/StorageSelfTestActivity.kt` | `0f587c2cf0b8a5af57cdcf71b4acc8098b908eb7daa574cdc1d3fc9e3ecbc811` |
| `storage/src/debug/kotlin/dev/bosz/ceilingcanvas/storage/selftest/StorageSelfTest.kt` | `13783a7fd5d85dcef7ab8ac11403b9062b113bc4e56a651640aa8935775428cd` |

- Tiếp theo (chờ duyệt): M9c nối kho lưu trữ vào app (nối sự kiện ngay khi thực thi, hoàn tác, làm lại; chụp sau 1 giây yên lặng và khi onStop; nén khi hơn 1000 sự kiện; mở lại dự án gần nhất, tạo dự án mới khi chưa có). Bước đầu là khảo sát CanvasController, CanvasScreen, MainActivity và CanvasControllerTest để thiết kế điểm nối, chưa sửa mã.

## 37. M9c: nối kho lưu trữ vào app và nâng cấp ui-auto (cập nhật 2026-12-16 14:13:05 +0700, session m9c-close-20261216_141305)

- Commit 930422f (feat(storage): project opener, process-wide storage facade and autosave coordinator, milestone 9c-1): 5 tệp mới ở :storage, +530 dòng. Commit a4a736b (feat(app): wire project session and autosave into canvas screen, milestone 9c-2): 2 tệp sửa và 1 tệp mới ở :app, +79/-5 dòng. Nhánh main; chuỗi cha: a4a736b, 930422f, 9755327. ui-auto (repo riêng): commit d94df11 (feat(ui-auto): carry enabled state of clickable nodes and add tap --require-enabled), cha cd02e08, 4 tệp, +20 dòng.
- Thiết kế (Bosz duyệt 2026-12-16, D1 đến D4): D1 nén chỉ khi mở dự án (không nén giữa phiên) để bộ nhớ và DB không lệch; D2 không bao giờ xóa hoặc ghi đè dự án không đọc được, tạo dự án mới; D3 ProjectSession toàn tiến trình thay ViewModel (không thêm dependency, không đổi schema Room); D4 mặt tiền ProjectStorage che kiểu Room, test debounce dùng thời gian thật ngắn.
- Hành vi: ProjectStorage.repository(context) giữ một ProjectRepository (canvas.db). ProjectOpener.openOrCreate mở dự án mới nhất; REPLAY sạch và không quá 1000 sự kiện thì giữ nguyên (kèm lịch sử hoàn tác); lùi về ảnh chụp hoặc vượt ngưỡng thì compact ngay rồi dùng EditorState(document) sạch; Unreadable hoặc lỗi thì giữ nguyên dòng cũ và tạo dự án mới; chưa có dự án thì tạo dự án Mẫu từ CanvasController.initial(). AutosaveCoordinator nhận EditorState, nối phần log mới ngay (cả Undone và Redone) trên luồng IO theo thứ tự, bỏ qua khi log không dài thêm, chụp ảnh sau 1 giây yên lặng hoặc khi flush(), lỗi kho chỉ báo qua onProblem, lệch bộ đếm thì dừng tự lưu. ProjectSession (app) tải ở phạm vi tiến trình, giữ CanvasUiState qua việc Activity tạo lại, gọi submit ở mọi thay đổi; MainActivity gọi start(applicationContext) và flush() ở onStop; CanvasScreen đọc từ ProjectSession.ui và gọi ProjectSession.update; nếu kho lỗi thì rơi về CanvasController.initial() trong bộ nhớ (chỉ ghi log CC_SESSION).
- Bằng chứng JVM: cc-build.sh test -- --rerun-tasks PASS, TESTS_RUN=101, TESTS_FAILED=0 (89 cũ + 12 mới: 5 ProjectOpenerTest, 7 AutosaveCoordinatorTest), 0 lỗi KSP, debug APK dựng được.
- Bằng chứng trên máy (APK debug SHA256 6cc3376d586f7dce1a71b75118bfd824e07b8745d16ac9b94de9142a110e77af, đang cài; ui-auto d94df11, nguồn cây yadb_layout, nguồn ảnh screencap_ram): lần đầu tạo dự án 0 sự kiện, 3 nút, giao diện báo Hoàn tác và Làm lại tắt, tap --require-enabled vào nút tắt thoát mã 2, bấm tọa độ không sinh sự kiện; sửa (thêm hình x3, hoàn tác) cho 4 sự kiện, ảnh chụp 4, có Hình 3 và Hình 4, không có Hình 5; force-stop rồi mở lại cùng dự án 4 sự kiện, 5 nút, hai nút bật, DB y nguyên, Làm lại cho 5 sự kiện; xoay ngang rồi xoay lại cùng tiến trình, không tải lại, trạng thái nút giữ nguyên, DB y nguyên, Hoàn tác sau xoay cho 6 sự kiện; kill 0,3 giây sau khi thêm hình: DB 7 sự kiện với snapshotSeq=6 (sự kiện bền dù ảnh chụp chưa lưu), mở lại 7 sự kiện, 6 nút không cảnh báo. Dữ liệu thử đã xóa, hai mô hình AI y nguyên, ui-auto không để rác trên máy.
- Số đo khởi động (một lần mỗi mốc, chỉ tham khảo): am start -W TotalTime 432 ms (lần đầu, có tạo DB), 396 ms (mở lại), 420 ms (sau kill), so với trung vị 360 ms của M8c trên bản M8b; TotalTime kết thúc ở khung hình đầu, chưa tính thời gian tải nội dung kho; chưa đo đủ để chốt ngưỡng.
- ui-auto (cập nhật mục 14 và 15): ui-auto không có trường enabled ở bản cd02e08, nên giao diện Compose (chữ ở nút con, trạng thái tắt ở nút bấm cha) làm mất trạng thái tắt. Bản d94df11 thêm enabled vào RawNode và FusedNode (nút bấm lấy enabled của chính nó; nút chỉ có từ OCR là null), match.enabled có trong kết quả find, tap và scan, và tap --require-enabled từ chối bấm (thoát mã 2, reason=not_enabled) khi nút không phải enabled=true. Đã kiểm offline trên XML thật và trên máy. Quét một lần bằng ui-auto scan rồi lấy trạng thái cả ba nút cho nhanh. Không in visible_sample và không lưu kết quả scan (có thể chứa chữ của ứng dụng khác).
- Bài học: (1) Khi kiểm bằng giao diện, lấy trạng thái từ nút bấm cha, không từ nhãn chữ con. (2) Cổng kiểm chính dựa vào DB và log; giao diện chỉ là bằng chứng phụ. (3) adb install -r và hệ thống có thể mở lại hoạt động đang ở foreground; kiểm thử kiểu bấm rồi kill phải hẹn giờ dưới 1 giây. (4) Một lần vuốt xóa app (SwipeUpClean) làm mất tiến trình; không coi là crash khi đã đối chiếu exit-info và log crash. (5) canvas.db.lck là tệp khóa của Room, xóa cùng glob canvas.db*.
- Giới hạn chưa kiểm: nén khi hơn 1000 sự kiện chỉ có test JVM (overThresholdIsCompactedOnOpen), chưa chạy trên máy; flush ở onStop chưa được khẳng định riêng; viewport và vùng chọn không lưu qua kill (chỉ giữ trong tiến trình); khi kho lỗi app chạy tài liệu mẫu trong bộ nhớ và chỉ ghi log; test debounce dùng thời gian thật ngắn nên có thể chập chờn trên máy chậm; chưa có màn hình danh sách dự án (luôn mở dự án mới nhất); chưa đo thời gian đến khi thấy nội dung.
- Bản đồ file hiện hành = mục 25 cộng các bảng mục 26 đến 36 và bảng dưới; MainActivity.kt và CanvasScreen.kt ở bảng dưới thay cho SHA256 cũ ở mục 28.

| File | SHA256 |
| :--- | :--- |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/ProjectStorage.kt` | `1455805f76a97896a6577f4a1c1d1a4ef600211208c384357a553d7897a55c43` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/ProjectOpener.kt` | `f2d16b0c635bd5401d715927ab00963eaec4a86f7ef8ccf5fdb5846fd6033926` |
| `storage/src/main/kotlin/dev/bosz/ceilingcanvas/storage/AutosaveCoordinator.kt` | `a180e6806424596634d02729eec049a752e3e133a90210982f6e14f8cb6e0e2f` |
| `storage/src/test/kotlin/dev/bosz/ceilingcanvas/storage/ProjectOpenerTest.kt` | `3fe3c5f43af36ba5d17f8422c4a618fb8aebeb44683a23f608eeb70ffb5a30da` |
| `storage/src/test/kotlin/dev/bosz/ceilingcanvas/storage/AutosaveCoordinatorTest.kt` | `af2020def631d18636e7c4dbcedbfd77d41b7795df011ed018fc53a1777532c5` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/canvas/ProjectSession.kt` | `3358cbb46db80c47811a26303417273993852b9bff568f2431d0dd5efe904f1c` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/MainActivity.kt` | `74e44da5dd0167041a5db791c71d34081f493d4514bda9cfeb7fccb102aaf650` |
| `app/src/main/kotlin/dev/bosz/ceilingcanvas/canvas/CanvasScreen.kt` | `8fadb33620b21a64db591f14589c3540cbb18e5b964992215a8218de0a760f40` |
| `ui-auto/bin/ui-auto` | `193fecc042b2fbdef92a5197c65557aaed62301655db2c0c0366574441cce6e9` |
| `ui-auto/core/parallel_capture.py` | `73da2213e9eb394f3f88a4265f58e3315bd9df1fe8d7ea955c2831cc20c82f80` |
| `ui-auto/core/fusion_dedup.py` | `96900c0ead91b779172cc64d32d8aaedb64c85b51b267cde1b3c7fea33096b96` |
| `ui-auto/README.md` | `ed860c1d2eac15077b0afaeba3f7cf948177e6ed9b670dd2b9844deb2eb26206` |

- Tiếp theo (chờ duyệt): đối chiếu lộ trình M9 còn lại và chọn bước kế (đọc bảng lộ trình trong sổ trước khi đề xuất).

## 38. M9d: quản lý dự án và sửa crash khi chuyển dự án (cập nhật 2026-12-16 15:39:14 +0700, session m9d-close-20261216_153914)

- Mốc commit trên main (cây sạch, HEAD a97a6af): 8722a2e1903a22574e2676e023358e57ed2c5566 feat(storage) M9d-1 (ProjectManager: mở, tạo, đổi tên, xóa, chuyển dự án an toàn); a6d426526a07fdfd7536e82c5f5eb2ec902ae9fb fix(storage) M9d-1b (AutosaveCoordinator.close() không còn làm sập worker trên Android); a97a6af3278ff4317da0a9f963ac512a5f9416f0 feat(app) M9d-2 (hộp thoại danh sách dự án: mở, tạo, đổi tên, xóa).
- Build và test: 113 test ở 8722a2e (mốc dùng khi kiểm), TESTS_RUN=116 TESTS_FAILED=0 ở a6d4265 (thêm 3 test AutosaveCoordinatorCloseTest); 0 lỗi KSP; debug build PASS. APK debug sha256 e4ef5f2b548551d27b1a11a27a2de46cda3f462267f4b705c6ddf2bf4caeabb5 (build từ cây còn 3 tệp app M9d-2 chưa commit lúc đó; SHA256 3 tệp khớp commit a97a6af).
- Sự cố và nguyên nhân gốc (đã chứng minh bằng log): lần kiểm trên máy đầu (session m9d2b-device-20261216_145559) dừng vì app crash lúc 2026-12-16 14:56:24 ngay sau khi tạo dự án 2 (pid 13907, ApplicationExitInfo reason=4 APP CRASH(EXCEPTION)). Log crash: FATAL EXCEPTION DefaultDispatcher-worker-2, kotlinx.coroutines.channels.ClosedReceiveChannelException: Channel was closed, tại BufferedChannel.close, gọi từ AutosaveCoordinator.close (AutosaveCoordinator.kt:66, trước vá) <- ProjectManager.attach (ProjectManager.kt:113) <- ProjectManager.create (ProjectManager.kt:78). Cơ chế: close() đóng kênh wake trước khi hủy phạm vi nên worker đang chờ receive() nhận ClosedReceiveChannelException (không phải CancellationException); phạm vi chỉ có SupervisorJob và không có bộ xử lý ngoại lệ nên trên Android ngoại lệ chạm bộ xử lý mặc định của luồng và sập app, còn trên JVM chỉ in ra stderr nên test không bắt được. close() chưa từng chạy trên Android trước M9d (M9c chỉ có một bộ điều phối cho cả đời tiến trình).
- Quyết định kỹ thuật (commit a6d4265): close() hủy phạm vi trước, đóng kênh sau, rồi hoàn tất các yêu cầu flush còn treo; worker bắt ClosedReceiveChannelException và kết thúc êm; phạm vi do create tạo có CoroutineExceptionHandler báo qua onProblem thay vì làm sập app. Test hồi quy AutosaveCoordinatorCloseTest (3 test) gắn CoroutineExceptionHandler vào phạm vi để bắt ngoại lệ không xử lý.
- Kiểm trên máy thật (session m9d2b4-device-20261216_151302, ui-auto d94df11, APK e4ef5f2b, thiết bị 192.168.1.95:5555): lần đầu dự án Mẫu 0 sự kiện 3 nút; tạo dự án 2 không crash (tiến trình giữ nguyên, số dòng crash không tăng so với mốc 0), dự án 1 đã lưu 2 sự kiện + ảnh chụp (Hình 3, Hình 4), dự án 2 0/0, nút mở của dự án đang mở bị tắt; install -r khi app đang mở: DB y nguyên, sau am start app mở lại đúng dự án 2 (1 sự kiện, 4 nút); vòng mở 1 -> 2 -> 1: DB y nguyên, dự án 1 còn Hoàn tác bật và Làm lại tắt; đổi tên thành Bản thử nghiệm (gõ tiếng Việt qua YADB); xóa dự án không đang mở: không tải lại dự án, không còn sự kiện mồ côi; xóa dự án đang mở: tạo dự án thay thế mới (0 sự kiện, 3 nút, Hoàn tác tắt). Mô hình AI trong files, bàn phím mặc định, rác ui-auto đều y nguyên; dữ liệu kiểm thử đã xóa sạch. Artifacts: /data/data/com.termux/files/home/None/active/ceiling-canvas/artifacts/m9d2-device-m9d2b4-device-20261216_151302.
- Hai lần chạy kiểm trước đó: m9d2b-device-20261216_145559 dừng do crash thật nêu trên; m9d2b3-device-20261216_150759 dừng do cổng crash sai (logcat -c xóa cả buffer crash nên số dòng tụt 5 -> 0 và phép so bằng báo nhầm), tiến trình và cửa sổ tiêu điểm lúc đó chứng minh app không crash.
- Bản đồ file M9d và SHA256 (đo lúc ghi sổ, HEAD a97a6af): storage/.../ProjectManager.kt 3ff7473299fc6b04da3dc1e9c271dbeabee88a7fa09e0f594363b0cd24dcd969; storage/.../AutosaveCoordinator.kt 1f177c284567c599cc350270916fc90477ab00de773bf5b7b1eb968ea5bffde4; storage/src/test/.../AutosaveCoordinatorCloseTest.kt f576e02a1ff17b1d9272767e275c0303168676b03077509ef0c4e31db6ec42f1; app/.../canvas/ProjectSession.kt 0269868bf1ff74b149ac3057f12bd1375a166abad3f929b790f9af7ef9e69752; app/.../canvas/ProjectsDialog.kt (tệp mới) f390ed95fb63b7ab58f9e688ee5014b22db335c86803abcdf1a5d4c84e9ae829; app/.../canvas/CanvasScreen.kt 146eb24855862e9be8ca2b674e7f2f27d180555835575e4fb74fde0b3d5b25ae.
- Đo tham khảo (không có cổng): khởi động nguội TotalTime 505, 512, 496, 488, 488 ms (trung vị 496 ms); lần đầu có tạo DB 470 ms; mở lại sau force-stop 615 ms; mốc M8c là trung vị 360 ms (bản M8b).
- Bài học quy trình: (1) test JVM không bắt được ngoại lệ không xử lý trong coroutine nền, nên test phải gắn CoroutineExceptionHandler; (2) logcat -c xóa cả buffer crash, chỉ dùng logcat -b main -c; (3) sau install -r luôn am start để kéo app lên foreground; (4) khi app chết ui-auto thấy màn hình launcher (133 nút) nên phải kiểm cả tiến trình lẫn cửa sổ tiêu điểm; (5) phân biệt lỗi của app với lỗi của phép đo trước khi kết luận.
- Giới hạn chưa xác minh (UNKNOWN): ba test hồi quy mới chưa được chạy trên mã cũ để chứng minh chúng đỏ trước khi vá (bằng chứng quyết định là lần kiểm trên máy); chỉ kiểm trên một thiết bị; APK e4ef5f2b build từ cây chưa commit 3 tệp app (SHA khớp commit); khởi động nguội cao hơn mốc cũ, chưa rõ nguyên nhân.

## 39. Nhánh thử nghiệm Chat Text + ASCII — MC-TEXT-ASCII-v1 (2026-12-16 16:51:46 +0700)

- Bosz duyệt 2026-12-16: mô phỏng vòng đọc/ngữ cảnh → AI đề xuất → app vẽ kiểu Figma qua chat text và sao chép/dán thủ công. Không MCP thật, không server/transport/OAuth, không gọi AI qua mạng từ app, không ảnh/chụp màn hình gửi cho AI, không thực thi mã sinh bởi AI.
- App xuất gói nhắc gồm danh mục công cụ khai báo, quy tắc, ví dụ, ngữ cảnh JSON có phạm vi do người dùng chọn và khung ASCII. ASCII wireframe mặc định 96 cột, tỷ lệ ô ngang:dọc 1:2, ký tự ASCII trong lưới, chú giải giữ tên UTF-8 và ánh xạ nhãn → ID. ASCII chỉ xấp xỉ; JSON là nguồn cho tọa độ chính xác. Chế độ tô và các giới hạn hiệu năng chưa kiểm chứng.
- AI trả về đúng một kịch bản JSON có phiên bản, danh sách lời gọi name/arguments và bí danh tham chiếu nút mới. Không ghép nhiều kịch bản, không tự sửa JSON, không chạy mã. Kiểm tra cú pháp, tham số, quan hệ cha/con, ID, token và giới hạn trước khi dựng thử.
- Dựng thử trên EditorState bất biến, xác nhận mới áp toàn bộ qua Command hiện có; lỗi, hủy hoặc tài liệu đổi sau preview thì không áp. Không đổi CommandJson/Room trong phạm vi v1. Báo cáo lỗi hoặc kết quả kèm ASCII có thể sao chép lại vào chat.
- M10 AI chạy trên máy tạm dừng, không xóa lộ trình. Nhánh thử nghiệm là hướng công việc, chưa tạo Git branch. Chỉ build khi cần cổng kiểm chứng cho một mốc MC đã duyệt.
