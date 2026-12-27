# CtrlUi — Progress

<!-- CTRLUI-PROJECT-INIT-20261227 -->
## Khởi tạo dự án CtrlUi

### Mục tiêu
- Tạo Source root local tại `~/ten-reepo/ctrlui/`.
- Sổ tiến độ là `ctrlui/Progress.md`.
- Giai đoạn khởi tạo này chỉ tạo thư mục dự án và sổ tiến độ; không tạo cây kiến trúc, source code, cấu hình build hoặc thư mục con.

### Baseline
- Repository cloud: `th3h3m0i-del/ten-reepo`, branch `main`.
- Tại thời điểm khởi tạo, repository cloud chưa có nội dung CtrlUi; `ctrlui/Progress.md` và Sổ neo trên cloud chưa tồn tại.
- Sổ neo đặc tả hiện được cung cấp riêng trong Project Files; chưa đồng bộ lên cloud.

### Trình tự dự án đã chốt — UI/UX-driven

1. **Khởi tạo dự án:** tạo `ctrlui/` và `Progress.md`.
2. **Kiến trúc nền và cấu hình tương thích:** duy trì các quyết định kiến trúc đã duyệt và compatibility baseline đã kiểm chứng. Isolated build PASS không đồng nghĩa ứng dụng CtrlUi đã build/runtime PASS.
3. **Thiết kế UI/UX trước Source chi tiết:** thiết kế và duyệt tuần tự từng màn hình; mỗi màn hình thể hiện mục đích, bố cục, thành phần, hành động, trạng thái và điều hướng.
4. **Đặc tả hợp đồng màn hình:** sau khi duyệt, xác định dữ liệu đầu vào/đầu ra, state, event, validation, lỗi, quyền và điều hướng.
5. **Suy ra kiến trúc Source theo màn hình:** từ hợp đồng đã chốt mới xác định Model, Use Case, Repository, Provider, Orchestrator, Presentation và ranh giới module/API liên quan.
6. **Triển khai theo phạm vi đã duyệt:** chỉ triển khai Source tương ứng với màn hình và hợp đồng đã duyệt; kiểm tra tích hợp và regression với màn hình đã hoàn thành.
7. **Hoàn thiện luồng toàn ứng dụng:** đối chiếu điều hướng, dữ liệu, trạng thái và hành vi xuyên suốt giữa các màn hình.

UI/UX dẫn dắt thiết kế tương tác và Presentation; luật nghiệp vụ, canonical data và bất biến dữ liệu vẫn độc lập với UI.

### Quy tắc
- Sổ neo đặc tả giữ quyết định sản phẩm/kiến trúc bền vững; Progress.md giữ trạng thái, kế hoạch tạm thời, việc xong/đang làm/tiếp theo và file chạm/backup.
- Không tự suy diễn stack, package, module, dependency hoặc quyền Android khi chưa phân tích và chốt.
- Không tạo cây thư mục hoặc file cấu hình trước khi kiến trúc tương ứng được duyệt.
- Mỗi tính năng phải đồng thời đạt: thông minh, chính xác, mượt, nhanh, chất lượng.
- CTRL-11: lưu từng khối lệnh riêng tại `ctrlui/artifacts/command-history/`; GitHub cloud là nơi tra cứu chuẩn. Không dùng Library.

### Trạng thái
- Project root `ctrlui/`: initialized and synchronized to origin/main.
- Progress.md: initialized; architecture decision recorded below.
- Kiến trúc logic: Approved; cấu hình kỹ thuật/build: Pending next session.
- UI/UX: APPROVED TO START — thiết kế từng màn hình trước Source chi tiết; mỗi màn hình phải được duyệt trước khi suy ra hợp đồng và Source tương ứng.
- Source code/build config: Not started; no scaffold authorized.

### Phiên hiện tại
- Session: `CTRLUI-20261227-PROJECT-INIT-03`.
- Phạm vi file: chỉ `ctrlui/Progress.md`.
- Bước UI/UX tiếp theo: thiết kế App Shell / Navigation; duyệt màn hình này trước khi chuyển sang Build. Không tạo Source scaffold trong bước thiết kế.
<!-- CTRLUI-ARCH-APPROVED-20261227 -->
## Kiến trúc logic đã duyệt

### Trạng thái và phạm vi
- Bosz đã duyệt kiến trúc Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Core bất biến về hợp đồng, mô hình dữ liệu, luật nghiệp vụ, use case, capability contract và error contract; công nghệ thực thi nằm ngoài Core.
- Cây kiến trúc được duyệt ở mức trách nhiệm logic, chưa phải cây thư mục vật lý và chưa quyết định số lượng Gradle module.
- Không tạo source code, cây thư mục kiến trúc, module, build config hoặc dependency trong phiên cập nhật này.

### Ranh giới kiến trúc
1. **Foundation/Core:** contracts, domain models/rules, application use cases, capability contracts, provider API và serialization/schema versioning. Core không phụ thuộc Android SDK, Termux, ADB, Accessibility, thư viện phân tích hay dịch vụ mạng.
2. **Features:** Build, Flow, Template, Simulator và Live Session; gọi nghiệp vụ qua application/use-case contracts.
3. **Providers/Adapters:** các triển khai thay thế được cho Analysis (Dump Tree, Vision, OCR, Pixel Analysis, Hybrid), Storage local và Execution (Android Accessibility, ADB shell, Shizuku). Provider phụ thuộc hợp đồng Core, không được kéo dependency ngược vào Core.
4. **Platform:** adapter Android cho Accessibility, Overlay, MediaProjection, Foreground Service và Permission; Termux bridge chỉ là tích hợp tùy chọn, không phải điều kiện để Core hoạt động.
5. **Orchestration:** Provider Registry, Capability Resolver, Execution Planner, Fallback Policy và Dependency Assembly. Chỉ chọn provider khi capability, quyền, dữ liệu, tài nguyên và điều kiện thực thi đáp ứng.
6. **Data:** repositories, local persistence, migrations, import/export và backup/recovery; Domain/use case không phụ thuộc trực tiếp database cụ thể.
7. **Presentation:** navigation, design system, components và screens; UI không chứa luật nghiệp vụ.
8. **Quality:** unit, contract, integration, provider và regression tests.

### Bất biến nghiệp vụ và dữ liệu
- Canonical models tối thiểu: Screen, Node, Flow, Transition, Action, Template và Simulation Result.
- Node giữ bounds, properties, provenance, confidence khi có; kết quả Dump/Vision cùng đại diện một thành phần phải hợp nhất thành một Node và giữ nguồn gốc; không nhân bản hoặc gộp nhầm.
- Flow Previous không tạo màn hình/transition mới, không đổi thứ tự; chỉnh sửa cập nhật màn hình hiện có.
- Pause/Resume/Re-analysis tuân thủ đặc tả sản phẩm; Re-analysis không tự tạo thêm màn hình Flow và không xóa lịch sử cũ.
- Simulator Offline không mở app đích, không dùng Accessibility/ADB, không tác động thiết bị ngoài và không sửa Template gốc; thiếu dữ liệu/capability phải báo đúng trạng thái, không giả thành công.
- Schema có version; thay provider/storage không được âm thầm làm sai dữ liệu đã lưu.
- Provider phải qua contract validation và regression tests; timeout/cancellation/lỗi được chuẩn hóa; provider không được tự ý ghi đè luật nghiệp vụ.

### Quy tắc lắp ráp và thay thế
- Dependency direction: Presentation/Features/Providers/Platform phụ thuộc vào hợp đồng phù hợp; Core không phụ thuộc các lớp ngoài.
- Provider được tích hợp có kiểm soát; không tải và thực thi mã plugin tùy ý/dynamic code.
- Provider Registry chỉ công bố provider đã đăng ký và qua kiểm tra hợp đồng.
- Capability Resolver kiểm tra quyền, input, tài nguyên, tương thích và điều kiện runtime trước khi chạy.
- Fallback chỉ theo policy tường minh; không che giấu lỗi hoặc báo thành công giả.

### Online — Coming Soon / Out of Scope hiện tại
- Online là hướng tương lai, chưa thiết kế và chưa triển khai trong giai đoạn hiện tại.
- Không khảo sát, chọn, tích hợp hoặc thêm dependency cho Remote Engine, Online Provider, Networking, Cloud Storage, Sync hay dịch vụ Internet.
- Không tạo abstraction/API chỉ để phục vụ Online ở thời điểm này. Chỉ giữ nguyên tắc không khóa Core vào một provider cụ thể; xem xét Online trong một quyết định kiến trúc tương lai riêng.
- Hiện tại tập trung Local-first và Offline; không có truyền dữ liệu ra ngoài.

### Trình tự tiếp theo đã chốt
1. Phiên kế tiếp: khảo sát lại môi trường Android/Termux và toolchain thực tế; kiểm tra SDK/JDK/Gradle/AGP/Kotlin, build tools, thiết bị và khả năng build Android. Kết quả survey trước chỉ là dữ liệu tham khảo, không thay thế khảo sát mới.
2. Từ kết quả survey, đề xuất và chốt cấu hình kỹ thuật: module boundaries vật lý, package, min/target SDK, Gradle/AGP/JDK/Kotlin, dependency local cần thiết, quyền/Manifest, lưu trữ và chiến lược test.
3. Chỉ sau khi cấu hình kỹ thuật được duyệt mới chuyển sang thiết kế UI/UX theo trình tự đã chốt.
4. Chưa tạo cây thư mục, source, Gradle files hoặc build config trước các phê duyệt tương ứng.

### Phiên cập nhật
- Session: `CTRLUI-20261227-ARCH-APPROVED-01`.
- Chạm duy nhất: `ctrlui/Progress.md`.
- Backup trước cập nhật: `~/None/backup/ctrlui/CTRLUI-20261227-ARCH-APPROVED-01/Progress.md.before`.

<!-- CTRLUI-TECH-PLAN-TEMP-20261227 -->
## Plan tạm — cấu hình kỹ thuật và Build Toolchain

### Mục đích và ranh giới
- Ghi nhận kết quả khảo sát Local FM và nghiên cứu phiên bản tại thời điểm 2026-12-27 để làm đầu vào cho bước kiểm chứng cấu hình.
- Đây là **plan tạm**, không thay thế Sổ neo đặc tả và không tự động biến các ứng viên dependency thành quyết định kiến trúc đã duyệt.
- Chưa tạo source code, cây thư mục vật lý, Gradle files, Manifest, module hoặc cài/nâng cấp công cụ.
- Cloud GitHub chỉ được đọc; thay đổi mục này thực hiện trên Local `ctrlui/Progress.md`, Bosz tự đồng bộ sau.
- Giữ nguyên phạm vi Local-first/Offline; Online, Cloud, Sync và Networking vẫn ngoài phạm vi hiện tại theo kiến trúc đã duyệt.

### Baseline Local FM và môi trường đã khảo sát
- Giữ script Local FM hiện có làm baseline chức năng; không giản lược hoặc loại bỏ các năng lực đã chạy thành công.
- Các năng lực baseline cần bảo toàn: mode `debug`, `release`, `bundle`, `all`; `--check`; `--install`; truyền thêm Gradle args; resolve project/SDK/JDK/Gradle/Build Tools/platform; kiểm tra Android tool ELF ARM64; cấu hình Android environment và AAPT2 Maven override; build APK/AAB; log/heartbeat; kiểm tra ZIP, zipalign, chữ ký, permission, badging, SHA-256; kiểm tra AAB entries/classes.dex/jarsigner; tùy chọn cài và mở app qua ADB, kiểm tra PID/version/crash, xuất report.
- Recon gần nhất ghi nhận: Android 17 / API 37, ABI `arm64-v8a`; JDK 21.0.13.1; Gradle 9.9.3; Kotlin CLI 2.4.21; SDK Platforms android-37.1 và 37.2; Build Tools 36.0.0 và 37.0.0; NDK 28.2.13676358; CMake chưa có.
- Cache Local: AGP đến 9.5.3; KSP 2.3.15; Compose BOM 2026.12.00; Room 3.0.3; Lifecycle 2.11.1; Navigation3 1.2.2; Activity 1.13.0; Core 1.19.1; DataStore 1.3.0; WorkManager 2.12.0. Cache chỉ chứng minh artifact từng được tải, không chứng minh dependency đã được chọn hoặc build hoạt động.
- Kotlin CLI báo lỗi nạp Jansi native do thiếu `libc.so.6` nhưng vẫn trả mã 0 và in version; chưa được coi là bằng chứng Gradle/Kotlin compilation thất bại.
- Thiết bị báo page size 4096 byte; host page size và khả năng tương thích 16 KB của toàn bộ native `.so` vẫn cần khảo sát riêng.
- ADB hiện trạng trước đó: `127.0.0.1:5555`, shell UID 2000. Không ghép đôi, kết nối, ngắt kết nối hoặc đổi trạng thái/port trong bước plan/build thử nghiệm nếu chưa có chấp thuận riêng.

### Ứng viên phiên bản từ nghiên cứu bên ngoài
- Build: AGP 9.6.0 (hỗ trợ API 37; yêu cầu Gradle tối thiểu 9.9.3; Build Tools 37.0.0; JDK 17); Gradle 9.9.4; Kotlin 2.5.0 theo cơ chế Kotlin tích hợp của AGP 9.6.
- Cần kiểm chứng riêng điểm tương thích: ma trận KGP 2.5.0 công bố hỗ trợ đầy đủ đến Gradle 9.8.1 và AGP 9.4.1; AGP 9.6 có Kotlin tích hợp mặc định nhưng không được suy diễn rằng mọi cách áp dụng plugin Kotlin/Compose đều tương thích. Không áp dụng thêm Kotlin Android plugin độc lập một cách máy móc.
- Compose: BOM 2026.12.00; dùng BOM quản lý phiên bản Compose, không pin rời từng artifact. Xác minh cấu hình Compose Compiler/plugin phù hợp với Kotlin tích hợp của AGP 9.6 trong project thử nghiệm.
- Room: 3.0.3, namespace `androidx.room3`; runtime và compiler phải cùng dòng Room3, không trộn Room2/Room3.
- KSP: 2.3.16 là bản phát hành mới hơn bản 2.3.15 trong cache; kiểm chứng tương thích với AGP built-in Kotlin và Room3 processor trước khi khóa.
- AndroidX ứng viên: Lifecycle 2.11.1; Navigation3 1.2.2; Activity 1.13.0; Core 1.19.1; DataStore 1.3.0; WorkManager 2.12.0.
- Kotlin libraries ứng viên: Coroutines 1.11.0; kotlinx Serialization runtime 1.13.0. Compiler/plugin phải kiểm tra tương thích với Kotlin 2.5.0, không suy ra từ version runtime.
- Chỉ thêm theo nhu cầu sản phẩm: Biometric 1.4.0 nếu có nghiệp vụ xác thực; WorkManager nếu có công việc nền cần lịch bền vững; Coil 3.6.3 nếu cần tải/hiển thị ảnh. Không thêm dependency chỉ vì có bản mới.
- OpenCV 5.1.0 và OCR/ML Kit bundled là ứng viên provider thay thế, chưa phải dependency mặc định. Nếu chọn OpenCV, kiểm tra ELF alignment 16 KB và toàn bộ native `.so`, đặc biệt `libc++_shared.so`; nếu chọn OCR offline, cân nhắc kích thước APK và tập ngôn ngữ/script thực sự cần.
- Không đưa Remote/Cloud/Sync/Networking dependency vào cấu hình hiện tại.

### Kế hoạch kiểm chứng trước khi khóa cấu hình
1. Đối chiếu lại toolchain Local bằng runtime thực tế; phân biệt version executable, artifact cache và plugin thực sự được Gradle resolve.
2. Tạo **project thử nghiệm tách biệt ngoài Source root** để kiểm tra cấu hình AGP 9.6.0 + Gradle 9.9.4 + Kotlin tích hợp 2.5.0 + Compose + Room3/KSP; không dùng project thử nghiệm để âm thầm tạo scaffold CtrlUi.
3. Kiểm tra tuần tự dependency resolution, compile Debug, build Release APK, build Release AAB, R8/minification, chữ ký, zipalign, manifest/permissions và runtime smoke test.
4. Kiểm tra Compose Compiler/plugin, Room3 compiler, KSP và Serialization compiler/plugin bằng compile task thực tế; lỗi tương thích phải được ghi nhận trước khi chọn phương án thay thế.
5. Đánh giá module boundaries vật lý, package, min/target SDK, Manifest/quyền, local storage/migration và test strategy dựa trên Sổ neo; chưa tự đặt giá trị khi chưa có phân tích.
6. Bảo toàn toàn bộ hành vi của Local FM baseline; mọi cải tiến build phải bổ sung hoặc nâng chất lượng kiểm tra, không xóa kiểm tra đang có. Bổ sung kiểm chứng R8 rõ ràng vì baseline được báo cáo đã build R8 thành công nhưng script cần được audit để xác định chính xác bằng chứng R8.
7. Sau khi project thử nghiệm đạt kết quả, lập cấu hình kỹ thuật hoàn chỉnh để Bosz duyệt. Chỉ sau phê duyệt mới tạo cấu trúc/source/build config CtrlUi; UI/UX vẫn chờ cấu hình kỹ thuật được duyệt.

### Trạng thái
- Kiến trúc logic Stable Core – Replaceable Providers/Adapters – Independent Orchestration: Approved theo sổ tiến độ hiện tại.
- Local FM baseline và Recon Local: đã có kết quả khảo sát được ghi nhận; cần khảo sát lại runtime ở phiên thực thi cấu hình vì kết quả cũ không thay thế trạng thái mới.
- Danh sách phiên bản ở trên: Candidate / Research snapshot; chưa được coi là dependency đã resolve hoặc build PASS.
- Cấu hình kỹ thuật/build: Pending compatibility project và quyết định duyệt cuối.
- UI/UX, scaffold, source code và Gradle config CtrlUi: Blocked cho đến khi cấu hình kỹ thuật được duyệt.

### File và bước tiếp theo
- File dự kiến chạm trong cập nhật này: `ctrlui/Progress.md` chỉ.
- Không sửa Sổ neo đặc tả; không sửa script Local FM baseline; không tạo project thử nghiệm trong bước cập nhật plan.
- Bước tiếp theo: thực hiện compatibility project tách biệt, thu output từng task và đối chiếu với các tiêu chí ở mục “Kế hoạch kiểm chứng trước khi khóa cấu hình”.
<!-- /CTRLUI-TECH-PLAN-TEMP-20261227 -->

## Cập nhật phiên — Neo Cloud tạm thời và audit Local FM build

- Session: `CTRLUI-20261227-TEMP-CLOUD-ANCHOR-01`.
- Cloud baseline tại thời điểm khảo sát: `4b797c11b305caee2ec867bb985b3c449c7258f2` trên `main`.
- Neo tạm: dùng bản mới nhất của `ctrlui/Sổ neo đặc tả.md` trên Cloud trong thời gian Library hết quota; Project File cũ không được ghi đè nội dung Cloud mới hơn.
- Khi Library hồi phục: hợp nhất Sổ neo Cloud với Bộ 3 File Kiến Thức trong Project Files, đọc lại file nguồn và xác nhận lại tiến độ.
- Quyền Cloud: AI chỉ đọc/GraphQL; Bosz chạy lệnh Local và tự đồng bộ.
- Lịch sử lệnh: tiếp tục dùng `ctrlui/artifacts/command-history/`, không dùng Library.

### Audit script Local FM

- Source được khảo sát: `ctrlui/build.sh` — Local FM Standalone Build Orchestrator.
- Đã đọc source 369 dòng; đây là static source audit, không phải bằng chứng runtime build.
- Logic có thể kế thừa: debug/release/bundle/all, `--check`, `--install`, resolve SDK/JDK/Gradle/Build Tools, kiểm tra một số ELF ARM64, AAPT2 Maven override, Gradle log/heartbeat, APK/AAB hậu kiểm, SHA-256 và ADB smoke test.
- AAPT2 override sử dụng `android.aapt2FromMavenOverride` trỏ tới AAPT2 trong Android SDK Build Tools.
- Script hiện tại không chứa `patchelf`, ELF interpreter/RPATH patch, `LD_PRELOAD` cleanup hoặc AAPT2 overdrive; không được suy diễn những cơ chế này từ source.
- Script không xác nhận `minifyEnabled`, không kiểm tra task `minifyReleaseWithR8`, không kiểm tra `mapping.txt`; vì vậy chưa đủ căn cứ ghi nhận R8 PASS.
- `all` hiện chạy Release APK và Release AAB; Debug là mode riêng, không phải chuỗi Debug → Release → R8 trong một lần chạy.
- Project source/config Local FM đi kèm chưa có trên Cloud để đối chiếu cấu hình Release và bằng chứng R8.
- Không sửa `ctrlui/build.sh` trong phiên này.

### Trạng thái kỹ thuật hiện hành

- Kiến trúc logic Stable Core – Replaceable Providers/Adapters – Independent Orchestration: Approved.
- Compatibility project AGP 9.6: dependency resolution, Room3 KSP và Debug Kotlin/Compose compile đã đạt theo output phiên trước.
- AAPT2 resource tasks vẫn bị chặn bởi lỗi loader/preload (`__errno` và các symbol glibc/Bionic liên quan); chưa được coi là build PASS.
- Local FM build script cung cấp hướng tham khảo AAPT2 Maven override, nhưng chưa chứng minh cơ chế ELF patch/overdrive hoặc R8.
- Cấu hình kỹ thuật CtrlUi: Pending; chưa được duyệt.
- UI/UX, scaffold, source code và Gradle config CtrlUi: Blocked cho đến khi cấu hình kỹ thuật được duyệt.

### Bước tiếp theo

1. Đối chiếu Local FM project/config thực tế và xác định chính xác cách R8 được bật, chạy và hậu kiểm.
2. Khảo sát AAPT2 SDK binary, ELF interpreter, dependency và môi trường preload để xử lý lỗi loader hiện tại.
3. Chỉ sau khi có output build thực tế mới cập nhật trạng thái PASS/FAIL cho từng nhánh.
4. Hoàn thiện đề xuất cấu hình kỹ thuật để Bosz duyệt; chưa tạo scaffold CtrlUi.

## Compatibility run — 20261227-105539-COMPAT-01

- Status: GENERATED; runtime output pending.
- Temporary project: `~/None/tmp/ctrlui/20261227-105539-COMPAT-01/src/`.
- Command history: `ctrlui/artifacts/command-history/20261227-105539-COMPAT-01.md` and `20261227-105539-COMPAT-01.sh`.
- Product technical configuration remains Pending; this run does not approve or lock it.

## Compatibility repair — 20261227-105904-COMPAT-REPAIR-01

- Continues: `20261227-105539-COMPAT-01`; previous build-script invocations failed with exit 126.
- Repair command: `ctrlui/artifacts/command-history/20261227-105904-COMPAT-REPAIR-01.sh`.
- Runtime logs: `~/None/tmp/ctrlui/20261227-105904-COMPAT-REPAIR-01/logs/`.
- R8 cause remains undetermined until stacktrace output is reviewed.
- Product technical configuration remains Pending.

## Google Maven AGP 9.6.x recon — 20261227-052850-AGP96-RECON-01

- Continues: `20261227-105904-COMPAT-REPAIR-01`.
- Runtime repair result: toolchain-check PASS; Debug, Release APK/AAB and explicit R8 stopped at unresolved AGP plugin marker `com.android.application:9.6.0`.
- Recon command: `ctrlui/artifacts/command-history/20261227-052850-AGP96-RECON-01.sh`.
- Recon report: `~/None/tmp/ctrlui/20261227-052850-AGP96-RECON-01/logs/google-agp-9.6x-recon.txt`.
- Next: inspect official Google Maven 9.6.x metadata, AGP POM/module and plugin marker availability before selecting any version.
- Product technical configuration remains Pending.

## AGP 9.6.0-rc01 compatibility test — 20261227-053545-AGP96-RC01-01

- Continues Google Maven recon `20261227-052850-AGP96-RECON-01`; Bosz approved RC01 for isolated testing.
- Test project: `~/None/tmp/ctrlui/20261227-105539-COMPAT-01/src/`.
- Only the temporary project's root `build.gradle.kts` AGP version changes from `9.6.0` to `9.6.0-rc01`.
- Command history: `ctrlui/artifacts/command-history/20261227-053545-AGP96-RC01-01.md` and `20261227-053545-AGP96-RC01-01.sh`.
- Runtime logs: `~/None/tmp/ctrlui/20261227-053545-AGP96-RC01-01/logs/`.
- Test stages: toolchain-check, Debug, Release APK/AAB and explicit R8.
- Product technical configuration remains Pending; no CtrlUi product source/config is changed.
- Runtime result pending Bosz output.

## AGP 9.6.0-rc01 log diagnosis — 20261227-061135-AGP96-LOGS-01

- Continues: `20261227-053545-AGP96-RC01-01`.
- Runtime evidence: toolchain-check PASS; Debug, Release APK/AAB and explicit R8 exit 1.
- APK/AAB and R8 mapping were not created in the reported run.
- Root cause remains UNKNOWN pending inspection of the three Gradle logs.
- Log directory: `/data/data/com.termux/files/home/None/tmp/ctrlui/20261227-053545-AGP96-RC01-01/logs/`.
- Command history: `/data/data/com.termux/files/home/ten-reepo/ctrlui/artifacts/command-history/20261227-061135-AGP96-LOGS-01.md` and `/data/data/com.termux/files/home/ten-reepo/ctrlui/artifacts/command-history/20261227-061135-AGP96-LOGS-01.sh`.
- Product technical configuration remains Pending; no product source/config mutation.

## Room3 coordinate correction — 20261227-061707-ROOM3-COORD-01

- Continues: `20261227-105539-COMPAT-01`; corrects the two Room3 artifact IDs.
- Temporary project: `~/None/tmp/ctrlui/20261227-105539-COMPAT-01/src/`.
- Changed file: `app/build.gradle.kts` in the temporary project only.
- Command history: `ctrlui/artifacts/command-history/20261227-061707-ROOM3-COORD-01.md` and `20261227-061707-ROOM3-COORD-01.sh`.
- Runtime logs: `~/None/tmp/ctrlui/20261227-061707-ROOM3-COORD-01/logs/`.
- Test stages: toolchain-check, Debug, Release APK/AAB and explicit R8.
- Runtime result: awaiting Bosz output review.
- Product technical configuration remains Pending.

## Room3 log diagnosis — 20261227-062100-ROOM3-LOG-DIAG-01

- Continues: `20261227-061707-ROOM3-COORD-01`.
- Runtime: toolchain-check PASS; Debug, Release APK/AAB and explicit R8 FAIL (exit 1).
- Room3 artifact coordinates were corrected; build root cause remains UNKNOWN pending log inspection.
- No APK, AAB or mapping.txt was produced in the reported run.
- Stage logs: `~/None/tmp/ctrlui/20261227-061707-ROOM3-COORD-01/logs/`.
- Full Gradle logs: `~/None/tmp/ctrlui/20261227-105539-COMPAT-01/home/None/tmp/local-fm/`.
- Command history: `ctrlui/artifacts/command-history/20261227-062100-ROOM3-LOG-DIAG-01.md` and `20261227-062100-ROOM3-LOG-DIAG-01.sh`.
- Product technical configuration remains Pending.\n

## Compatibility compileSdkMinor test — 20261227-113000-COMPILESDKMINOR-01

- Continues: `20261227-062100-ROOM3-LOG-DIAG-01`; compileSdk AAR metadata failure diagnosed.
- Temporary project: `~/None/tmp/ctrlui/20261227-105539-COMPAT-01/src/`.
- Approved change: `compileSdkMinor = 1` alongside `compileSdk = 37`.
- Runtime stages: toolchain-check, Debug, Release APK/AAB, explicit R8.
- Command history: `ctrlui/artifacts/command-history/20261227-113000-COMPILESDKMINOR-01.md` and `20261227-113000-COMPILESDKMINOR-01.sh`.
- Runtime status: GENERATED; awaiting Bosz output.
- Product technical configuration remains Pending.

## Compatibility post-build diagnosis — 20261227-120000-COMPAT-POSTDIAG-01

- Continues: `20261227-113000-COMPILESDKMINOR-01`; AAR metadata issue cleared by `compileSdkMinor = 1`.
- Diagnostic scope: Debug post-build exit 2 and Release signing failure.
- Compatibility project: `~/None/tmp/ctrlui/20261227-105539-COMPAT-01/src/`.
- Logs: `~/None/tmp/ctrlui/20261227-113000-COMPILESDKMINOR-01/logs/` and Gradle full logs under compatibility TEMP_HOME.
- Keystore: inspect-only; no recreation, overwrite or deletion.
- Command history: `ctrlui/artifacts/command-history/20261227-120000-COMPAT-POSTDIAG-01.md` and `20261227-120000-COMPAT-POSTDIAG-01.sh`.
- Runtime verdict: diagnostic pending; R8 UP-TO-DATE is not a fresh execution proof.
- Product technical configuration remains Pending.

## Compatibility signing and manifest repair — 20261227-123000-COMPAT-FIX-01

- Continues isolated compatibility project `20261227-105539-COMPAT-01`.
- Scope: Manifest Merger diagnosis, conditional unused WorkManager removal, PKCS12 signing correction and fresh build/R8.
- Command history: `ctrlui/artifacts/command-history/20261227-123000-COMPAT-FIX-01.md` and `20261227-123000-COMPAT-FIX-01.sh`.
- Logs: `~/None/tmp/ctrlui/20261227-123000-COMPAT-FIX-01/logs/`.
- Backup: `~/None/backup/ctrlui/20261227-123000-COMPAT-FIX-01/`.
- Runtime status: GENERATED; awaiting Bosz output review.
- Product technical configuration remains Pending.

## Compatibility build verdict — 20261227-134200-COMPAT-VERDICT-01

- Continues: `20261227-123000-COMPAT-FIX-01`.
- Runtime verdict: PASS — isolated compatibility build pipeline.
- Six stages exit 0: manifest-dependency-diagnosis, manifest-after-decision, toolchain-check, debug-build, release-apk-aab, explicit-r8.
- Outputs: Debug APK 14 MB; Release APK 833 KB; Release AAB 1.8 MB; R8 mapping.txt 15 MB.
- R8: fresh `:app:minifyReleaseWithR8` execution; `BUILD SUCCESSFUL`, 27 actionable tasks executed.
- Manifest: targeted `ACCESS_NETWORK_STATE` permission absent after WorkManager removal; this is not a full permission inventory.
- WorkManager: no source API usage found; removed only from isolated compatibility project after dependency/manifest diagnosis.
- Signing: existing PKCS12 keystore unchanged; SHA-256 `823aeee6f131838196a2fb40f5e0ed9e4717b00e76d3413309fd06491322eabb`.
- Caveat: manifest provenance lines were not emitted in the final report; diagnosis output recorded `WORK_MANAGER_MANIFEST_ORIGIN=True`.
- Scope limitation: no on-device runtime smoke test; this PASS does not approve the product technical configuration.
- Previous history remains unchanged: `ctrlui/artifacts/command-history/20261227-123000-COMPAT-FIX-01.md`.
- Follow-up history: `ctrlui/artifacts/command-history/20261227-134200-COMPAT-VERDICT-01.md` and `20261227-134200-COMPAT-VERDICT-01.sh`.
- Backup: `~/None/backup/ctrlui/20261227-134200-COMPAT-VERDICT-01/`.
- Logs from tested build: `~/None/tmp/ctrlui/20261227-123000-COMPAT-FIX-01/logs/`.
- Product technical configuration: Pending; UI/UX and scaffold remain blocked.
- Next: prepare technical configuration proposal, including RC stability assessment and outstanding device smoke test.


## Quyết định kiến trúc vật lý — 20261227-141500-ARCH-TREE-01

- Trạng thái: APPROVED — cây thư mục và trách nhiệm.
- Architecture document: `ctrlui/architecture/Architecture.md`.
- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Compatibility baseline đã chọn theo kết quả thử nghiệm: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0 built-in, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Giới hạn bằng chứng: isolated build PASS; chưa có on-device smoke test; permission audit chưa phải inventory toàn bộ.
- Không tạo source scaffold hoặc Gradle configuration trong phiên này.
- Không sửa `ctrlui/build.sh`.
- Tiếp theo: thiết kế dependency graph Gradle, package/API boundaries, canonical models, provider contracts, orchestration lifecycle, persistence/migration và test architecture.
- History: `ctrlui/artifacts/command-history/20261227-141500-ARCH-TREE-01.md` và `20261227-141500-ARCH-TREE-01.sh`.
- Backup: `~/None/backup/ctrlui/20261227-141500-ARCH-TREE-01/`.


## Quy trình UI/UX-driven đã duyệt — 20261227-171500-UIUX-FLOW-REPAIR-01

- Trạng thái: APPROVED.
- Quyết định: thiết kế UI/UX trước Source chi tiết; duyệt từng màn hình rồi mới suy ra kiến trúc và Source tương ứng.
- Chu trình: thiết kế UI/UX → duyệt/khóa → đặc tả screen contract → suy ra Source boundary → triển khai khi phạm vi tương ứng được duyệt.
- Screen contract mô tả dữ liệu, state, event, hành động, validation, lỗi, quyền và điều hướng.
- Không thiết kế toàn bộ module/API/model trong khoảng trống trước khi hiểu màn hình và luồng sử dụng.
- Luật nghiệp vụ và bất biến dữ liệu vẫn độc lập với UI; UI không chứa luật nghiệp vụ.
- Thứ tự khởi đầu: App Shell / Navigation → Build → Flow → Template → Simulator → Live + Overlay.
- Bước tiếp theo: thiết kế App Shell / Navigation; sau khi duyệt mới chuyển sang Build.
- Compatibility build PASS chỉ áp dụng cho project thử nghiệm cô lập; chưa có on-device smoke test và chưa chứng minh ứng dụng CtrlUi đã build.
- `ctrlui/build.sh` là Local FM Standalone Build Orchestrator; không đổi tên nhầm thành script build CtrlUi.
- Việc đổi tên script để chờ xác định đúng artifact và phương án bảo toàn đường dẫn tương thích.
- Không sửa Source, Gradle config hoặc `ctrlui/build.sh` trong phiên này.
- Phiên trước `20261227-164500-UIUX-FLOW-01` thất bại do Python heredoc thiếu delimiter `PY` và chuỗi f-string chưa đóng; chỉ artifact `.sh` được đồng bộ, Progress chưa thay đổi.
- Backup: `~/None/backup/ctrlui/20261227-171500-UIUX-FLOW-REPAIR-01/Progress.md.before`.
- Command history: `ctrlui/artifacts/command-history/20261227-171500-UIUX-FLOW-REPAIR-01.md` và `20261227-171500-UIUX-FLOW-REPAIR-01.sh`.

## App Shell / Navigation — 20261227-180500-APP-SHELL-ANCHOR-01

- Trạng thái: APPROVED cho màn hình, screen contract và bản đồ Source.
- Mẫu giao diện: Command Center, Cosmic Black; nội dung hiển thị thuần tiếng Việt.
- App Shell gồm nhận diện CtrlUi, menu, cài đặt, hành động chính Xây dựng, các lối vào Luồng/Mẫu/Mô phỏng và Mở Live.
- Live phải xác định loại phiên Build Live hoặc Flow Live trước khi đi tiếp.
- App Shell chỉ điều hướng; không chứa luật nghiệp vụ, không đọc Template, không gọi Accessibility và không tự thực thi tính năng.
- Bản đồ Source đã duyệt: App là composition root; AppGraph lắp ráp thành phần; navigation quản lý điều hướng; Design System cung cấp giao diện dùng chung; mỗi Feature quản lý nghiệp vụ và state riêng.
- Navigation không gọi trực tiếp database hoặc concrete provider. Feature gọi nghiệp vụ qua application/use-case contract phù hợp.
- Core không phụ thuộc Android/UI; Simulator luôn Offline và không gọi adapter thực thi thiết bị.
- Không yêu cầu quyền Android chỉ để mở App Shell; quyền chỉ được yêu cầu tại tính năng thực sự cần.
- Navigation State chỉ sở hữu trạng thái điều hướng; state nghiệp vụ thuộc Feature tương ứng.
- Back Stack phải giữ luồng quay lại giữa các màn hình mà không tự xóa dữ liệu Feature.
- Quy tắc chi tiết về Back Stack, Activity lifecycle, process death và phục hồi Live Session chưa được chốt; tiếp tục thiết kế riêng, không suy diễn thành Source/API.
- Không tạo Source scaffold, Gradle module, package hoặc build config trong bước này.
- Bước tiếp theo: thiết kế và chốt Navigation State, Back Stack, Activity lifecycle, process recreation và quy tắc phục hồi Live Session.
- Cloud baseline lúc sinh lệnh: `main` `6bd24204db5e2a2e1dbbd3167d0bb7fc17785aef`.
- Local HEAD lúc sinh lệnh: `6bd24204db5e2a2e1dbbd3167d0bb7fc17785aef`.
- Backup: `~/None/backup/ctrlui/20261227-180500-APP-SHELL-ANCHOR-01/Progress.md.before`.
- Command history: `ctrlui/artifacts/command-history/20261227-180500-APP-SHELL-ANCHOR-01.md` và `20261227-180500-APP-SHELL-ANCHOR-01.sh`.


## Navigation State và phục hồi Live — 20261227-142500-NAV-PRINCIPLES-01

- Trạng thái: APPROVED — 5 nguyên tắc nền tảng đã được Bosz duyệt.
- Đã ghi quyết định bền vững vào `ctrlui/Sổ neo đặc tả.md`.
- Phạm vi: tách Navigation State/Feature State; Back Stack không tự xóa Feature State; Activity recreation không tạo lại Live Session; Process Death không tự phát lại hành động; Live Session phải xác minh runtime trước khi phục hồi.
- Chưa chốt schema/API, route representation, Saved State payload, Live Session state machine hoặc persistence schema.
- Chưa sửa Source, Gradle, Manifest hoặc tạo scaffold.
- Session: `20261227-142500-NAV-PRINCIPLES-01`.
- Backup: `~/None/backup/ctrlui/20261227-142500-NAV-PRINCIPLES-01/`.
- Command history: `ctrlui/artifacts/command-history/20261227-142500-NAV-PRINCIPLES-01.md` và `20261227-142500-NAV-PRINCIPLES-01.sh`.
- Bước tiếp theo: tiếp tục thiết kế chi tiết Navigation State và Back Stack trên nền 5 nguyên tắc đã duyệt; chưa triển khai Source.

## Source đợt 01 — App Shell + Navigation — 20261227-CTRLUI-SHELL-NAV-01

- Trạng thái: DEBUG_BUILD_PASS_TEST_FAIL.
- Phạm vi: App Shell Command Center, điều hướng, Back Stack, giữ instance và chọn loại Live.
- Bốn quyết định Navigation đã được ghi vào Sổ neo đặc tả.
- Cổng nghiệm thu từng Feature vẫn là đủ năm tiêu chí tại mục 2.2; Source được tạo không đồng nghĩa Feature đã PASS.
- Gradle module: `:app` tạm thời cho lát cắt đầu; ranh giới package được giữ để có thể tách module sau khi dependency graph được xác định.
- Unit test `:app:testDebugUnitTest`: exit 1.
- Local FM Debug build: exit 0.
- Debug APK: `/data/data/com.termux/files/home/ten-reepo/ctrlui/app/build/outputs/apk/debug/app-debug.apk`.
- Kích thước APK: `13M`.
- Toolchain sẵn sàng: `1`.
- Log: `~/None/tmp/ctrlui/20261227-CTRLUI-SHELL-NAV-01/logs/`.
- Backup: `~/None/backup/ctrlui/20261227-CTRLUI-SHELL-NAV-01/`.
- Command history: `ctrlui/artifacts/command-history/20261227-CTRLUI-SHELL-NAV-01.md` và `20261227-CTRLUI-SHELL-NAV-01.sh`.
- Không sửa `ctrlui/build.sh`; không cài APK lên thiết bị.
- Không triển khai nghiệp vụ Build/Flow/Template/Simulator/Live trong lát cắt này.
- Bước tiếp theo: Bosz kiểm tra APK và giao diện thực tế; xử lý lỗi build/runtime nếu có, sau đó thiết kế screen contract của Build.

