# TICKET: Tạm dừng màn hình, xây dựng logic thật (Logic-first)

> Giao cho: một agent developer. Người giao: chủ dự án. Ngày lập: 15/12/2026.
> Đọc theo thứ tự: `CLAUDE.md` → `docs/GIT-FLOW.md` → `docs/AGENT-PLAYBOOK.md` → `docs/REALITY-CHECK.md` (phần nào thật/giả, mốc R0–R7) → `docs/ARCHITECTURE.md` §4, §6, §7 → `docs/features/firebase-config/README.md`.

## 1. Mục tiêu

Giao diện đã đủ. App hiện là ứng dụng một máy, không tài khoản; mọi thứ cần máy chủ đều là bản giả (`app/lib/data/fake/`). Mục tiêu của ticket: **làm cho app dùng thật được**, theo thứ tự R0 → R1 → R2 của `docs/REALITY-CHECK.md`:

- Mở được bản release và đi hết hành trình cơ bản.
- Đăng nhập thật bằng Firebase (Email/Password trước, Google sau).
- Một người dùng, nhiều máy: ghi chú, thư mục, lịch, việc đồng bộ qua Firestore, dùng được khi ngoại tuyến.

Một mốc chỉ xong khi hành trình chạy thật từ đầu đến cuối (xem mục 5), không phải khi thêm màn hình hay bản giả.

## 2. Quy tắc ưu tiên (ghi đè thứ tự trong `docs/BACKLOG.md` trong thời gian ticket này còn hiệu lực)

- **Tạm dừng** mọi task thuần giao diện: Q117, Q142, Q143, Q144 và các gói `WP-*` chỉ có màn hình. PR giao diện đang mở thì chỉ sửa theo review, không mở thêm.
- Làm theo các lát ở mục 4, từ trên xuống. Q148 và Q154 trong BACKLOG là hai lát trong ticket này (L2, L3a), không làm hai lần.
- Chỉ Tech Lead sửa `docs/BACKLOG.md`. Bạn không sửa file đó; ghi tiến độ vào mô tả PR. Nếu Tech Lead chưa xếp lại hàng đợi, ticket này thắng về thứ tự.
- Vẫn giữ nguyên: nhánh `feat/<tên>` cắt từ `origin/staging`, PR vào `staging`, không merge, không đụng `main`; test đỏ trước rồi code; theme token; `feat/*` sửa `app/lib` phải có `docs/features/<tên>/README.md` và ảnh; tối đa 2 PR mở cùng lúc.

### Phạm vi thư mục

| Được sửa | Không sửa |
|---|---|
| `app/lib/data/**`, `app/lib/core/**` (khi cần), `app/test/**`, `firebase/**`, `functions/**`, `docs/**` | `design/prototype/**`; giao diện `app/lib/features/**` chỉ sửa tối thiểu để nối logic (đổi nguồn dữ liệu, hiện lỗi/trạng thái thật), không thiết kế lại màn |

## 3. Môi trường đã có (không cần hỏi lại)

- Firebase project **`teamnotes-dev`** (dùng chung cho flavor dev và staging), Firestore `(default)` vùng **asia-east1 (Đài Loan)**, gói **Spark** (miễn phí). Email/Password và Google đã bật; Apple chưa.
- Đã khởi tạo trong app ở PR #427: `app/lib/data/firebase/firebase_init.dart` (`initFirebase`), `firebase_options_dev.dart`, `firebase_options_staging.dart`. Flavor `prod` chưa có project, giữ `null`.
- Chưa có: Blaze (Cloud Functions chưa deploy được), project prod, Firestore rules đã triển khai lên `teamnotes-dev`, `firebase/.firebaserc` còn trỏ `bestnote-*`.
- Kho mã **công khai**: không bao giờ commit khóa bí mật, tệp dịch vụ (`google-services.json`, `GoogleService-Info.plist`, service account), mật khẩu hay token. Khóa client `AIza...` trong `firebase_options_*.dart` là công khai theo thiết kế, nhưng đừng thêm khóa mới ngoài tệp sinh bởi `flutterfire`.

### Việc ngoài quyền của agent

Các việc sau tác động lên dịch vụ thật hoặc tiền: **chỉ đề xuất lệnh/bước trong PR hoặc báo cáo, chủ dự án tự chạy hoặc cho phép bằng lời**:

- `firebase deploy` bất kỳ thứ gì lên `teamnotes-dev`, bao gồm rules.
- Nâng Blaze, bật API trả phí, tạo project mới.
- Đổi cấu hình trên Console (providers, hạn chế khóa API).
- Đăng ký tài khoản thật trên dịch vụ Auth bằng email của chủ dự án.

Mọi việc còn lại làm trên **Firebase Emulator** (`firebase/firebase.json` đã khai báo auth 9099, firestore 8080, storage 9199) và bản giả có test. Không viết test gọi mạng tới `teamnotes-dev`.

## 4. Các lát công việc (làm từ trên xuống, mỗi lát một PR nhỏ)

### L0. Nền (một PR, không đổi hành vi)
- Cập nhật `firebase/.firebaserc`: `default` và `dev`, `staging` trỏ `teamnotes-dev`; `prod` để trống hoặc ghi chú chưa có.
- Chạy được bộ test Rules bằng Emulator (`firebase/rules-tests`) và ghi lệnh chạy vào `firebase/README.md` (tạo nếu chưa có). CI có job này thì tốt, chưa có thì ghi vào mục chủ dự án cần quyết.
- **Nghiệm thu:** `cd firebase/rules-tests && npm test` xanh với Emulator; README có đủ lệnh để người khác chạy lại.

### L1. R0 – Bản release mở được và dùng được một máy
- Quét `kReleaseMode`, `releaseModeProvider`, `UnimplementedError`, và các provider trả `null` ở release (xem bảng ở `docs/REALITY-CHECK.md` mục 2, ví dụ `filePickerProvider`, `noteFileSinkProvider`, `reminderSchedulerProvider`, `appLockServiceProvider`). Mỗi chỗ phải là một trong hai: bản thật, hoặc cổng "chưa khả dụng" rõ ràng cho người dùng; **không** ném lỗi làm hỏng màn, không dùng bản giả âm thầm.
- Làm thật những gì không cần máy chủ: chọn ảnh/tệp đính kèm, lưu/chia sẻ tệp xuất, nhắc hẹn cục bộ (quyền thông báo OS). Mã native cho widget màn hình chính và ghi âm giọng nói **chưa làm** (cần chủ dự án cho phép).
- Hồ sơ (`quan@example.com` cứng, nút Lưu `() {}`) lưu cục bộ được hoặc ghi rõ phụ thuộc L2.
- **Nghiệm thu:** dựng release (`flutter build ios --release --flavor staging` hoặc chạy `--release` trên Simulator), mở app, đi hết hành trình 1, 5–8 ở mục 5 trên máy thật hoặc Simulator, kèm ảnh. Test mỗi provider ở release không ném và không trả bản giả. Danh sách còn lại chưa làm ghi vào README của chức năng.

### L2. R1 – Tài khoản thật (đúng Q148)
- Thực hiện theo mô tả Q148 trong `docs/BACKLOG.md`: `FirebaseAuthRepository` (Email/Password: đăng ký, đăng nhập, đăng xuất, thư đặt lại mật khẩu, khôi phục phiên), chọn theo flavor khi `initFirebase` thành công, ánh xạ lỗi sang `ErrCode` có ARB vi/en/ja, không lưu mật khẩu, không ghi email vào nhật ký lỗi hay analytics.
- Thêm trong lát này hoặc lát liền sau: `currentUserIdProvider` lấy `uid` từ Firebase Auth thay `'local'`; vai trò hiện tại đọc từ dữ liệu thật khi đã có `members/{uid}`; hồ sơ đọc/ghi `users/{uid}` (Rules đã cho phép chủ sở hữu).
- Google Sign-In làm lát riêng sau khi Email/Password xong. Apple hoãn.
- **Nghiệm thu:** test bằng cổng giả của `FirebaseAuth` (không mạng) và, nơi có thể, bằng Auth Emulator; chủ dự án đăng nhập được bằng tài khoản thật trên staging (bước thử tay do chủ dự án làm, agent đưa sẵn các bước và ảnh).

### L3. R2 – Một người, nhiều máy
- **L3a (tài liệu trước, đúng Q154):** `docs/SYNC-DESIGN.md` đủ năm mục theo Q154. Bắt buộc nêu hai phương án khởi tạo không gian cá nhân (nâng Blaze + `createWorkspace`, hoặc nới Rules cho đúng một không gian cá nhân của chính mình) kèm khuyến nghị. Hiện chủ dự án **không muốn nạp trước**, đang ở Spark, nên phương án B (không cần Functions) phải được phân tích kỹ, đặc biệt về leo quyền.
- Mục "Cần chủ dự án quyết" của tài liệu này là điểm dừng: **chờ chủ dự án trả lời trước khi viết mã L3b.**
- **L3b trở đi (sau khi chủ dự án chọn):** các lát nhỏ theo danh sách trong `SYNC-DESIGN.md`, dự kiến: (1) `FirestoreRemoteGateway` đẩy thư mục; (2) ghi chú; (3) lịch và việc; (4) kéo dữ liệu về máy mới; (5) xung đột theo `baseRevision` và `three_way_merge.dart`; (6) trạng thái đồng bộ thật trên giao diện; (7) dọn outbox sau khi đẩy; (8) Rules hoàn chỉnh theo `firebase/permissions.json` với test ma trận quyền.
- Cổng `RemoteGateway` (`app/lib/data/sync/remote_gateway.dart`) đã có hợp đồng: `push` **idempotent theo `opId`**, so sánh-và-đặt theo `baseRevision`. Bản Firestore phải chạy **chung bộ test hợp đồng** với `FakeRemoteGateway`.
- **Nghiệm thu từng lát:** test hợp đồng gateway xanh cho cả bản giả và bản Firestore trên Emulator; test Rules; ca ngoại tuyến → trực tuyến; ca hai máy sửa cùng bản ghi (xung đột); không lộ dữ liệu của không gian khác trong test Rules.

### Chưa làm trong ticket này (chờ chủ dự án)
R3 nhiều người (mời, vai trò, chuyển quyền), R4 soạn chung/Yjs, R5 FCM và liên kết công khai, R6 thanh toán và Lịch Google, R7 xóa tài khoản và xuất. Các mốc này cần Blaze, quyết định sản phẩm hoặc spike; Tech Lead sẽ đưa vào hàng đợi khi sẵn sàng.

## 5. Hành trình dùng để nghiệm thu mốc (chạy thật, kèm ảnh)

| # | Hành trình | Mốc |
|---|---|---|
| 1 | Cài, mở lần đầu bản release, qua giới thiệu | R0 |
| 5 | Tạo, sửa, xóa ghi chú, thư mục, thẻ; thùng rác | R0 |
| 6 | Soạn ghi chú, đính kèm ảnh/tệp (chọn tệp thật) | R0 |
| 7 | Tìm kiếm | R0 |
| 8 | Sự kiện lịch, lặp, múi giờ, việc | R0 |
| 9 | Nhắc hẹn cục bộ đến đúng giờ | R0 |
| 2 | Đăng ký, đăng nhập Email/Password, giữ phiên sau khi tắt app, đăng xuất | R1 |
| 10 | Tạo ghi chú ngoại tuyến, bật mạng, thấy trên máy thứ hai | R2 |

Cách chạy: iOS Simulator bản staging (`flutter run --flavor staging -t lib/main_staging.dart`) và, khi có, Android.

## 6. Quy trình và báo cáo

- Mỗi lượt: `git fetch origin`; sửa theo review trước; rồi lấy lát tiếp theo ở mục 4. Một lát lớn thì tách.
- Trước khi push: `flutter analyze`, `flutter test`, hai lệnh grep theme (xem skill `theme-consistency`), `bash tool/tests/run_all.sh`, `bash tool/regen_generated.sh` (sau khi commit README).
- Mô tả PR ghi: lát nào của ticket (`LOGIC-FIRST L2`), mã Q nếu có, **đã kiểm bằng cách nào** và **chưa kiểm được gì** (không viết "đã chạy" cho thứ chưa chạy).
- Gặp điểm chặn (cần quyết định chủ dự án, cần deploy, cần khóa): ghi một câu rõ ràng "CHỜ CHỦ DỰ ÁN: ..." trong mô tả PR và làm lát tiếp theo không phụ thuộc, không dừng cả vòng.
- Không tự thay đổi phạm vi ticket. Phát hiện việc ngoài ticket (lỗi cũ, đề xuất): ghi vào mô tả PR để Tech Lead xếp.

## 7. Định nghĩa "xong" của ticket

R0, R1 và R2 đạt nghiệm thu mục 5 trên staging, mỗi mốc kèm ảnh hoặc video ngắn, mọi test xanh, và REALITY-CHECK được Tech Lead cập nhật các hàng tương ứng sang THẬT. Sau đó dừng và báo chủ dự án để chọn mốc kế tiếp.
