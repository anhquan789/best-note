# Đánh giá hiện trạng: phần nào thật, phần nào giả — Best Note

> Bản nháp để chủ dự án và Tech Lead thống nhất. Căn cứ: `docs/ARCHITECTURE.md`, `docs/APP-FLOW-AND-STRUCTURE.md` và đọc mã trên `origin/staging` (`8393462`) ngày 14/12/2026.
> Chưa chạy thử bản release (môi trường không có Flutter), nên các nhận định "release sẽ ..." suy ra từ mã, cần xác minh bằng bản build thật.

## 1. Kết luận ngắn

- App hiện là **ứng dụng ghi chú + lịch dùng trên một máy, không cần tài khoản**. Phần lõi (ghi chú, thư mục, thẻ, thùng rác, mẫu, lịch, việc, tìm kiếm, cài đặt) lưu thật bằng Drift/SQLite ở bản release.
- **Mọi thứ cần máy chủ hoặc hệ điều hành đều chưa thật**: đăng nhập, không gian làm việc nhiều người, đồng bộ, bình luận, phiên bản, hiện diện, mời/vai trò, chia sẻ liên kết, thông báo nhắc, thanh toán, Lịch Google, khóa ứng dụng, chọn tệp, xuất tệp.
- **Rủi ro lớn nhất: bản release có thể không qua nổi màn đăng nhập.** `authRepositoryProvider`, `workspaceRepositoryProvider`, `shareRepositoryProvider` đều `throw UnimplementedError` khi `kReleaseMode` (`app/lib/data/providers/auth_providers.dart:10`, `app/lib/features/workspace/providers.dart:16`, `app/lib/data/providers/share_providers.dart:13`). Cần dựng bản release và thử mở app.
- Firebase chưa được khởi tạo: `app/lib/bootstrap.dart` còn `TODO(M0): Firebase.initializeApp`. `pubspec.yaml` chưa có gói `firebase_*`, đăng nhập Google/Apple, thông báo cục bộ, chọn tệp, sinh trắc học, chia sẻ hệ thống.
- Phía máy chủ mới có khung: `functions/src` chỉ có `createWorkspace` (25 dòng), `firebase/firestore.rules` 57 dòng, `storage.rules` 24 dòng, bộ test rules. Kiến trúc nêu ~25 hàm Cloud Functions.

## 2. Bảng phân loại theo thành phần

Chú thích trạng thái:
- **THẬT-LOCAL**: chạy thật trên máy ở release (Drift hoặc SharedPreferences).
- **GIẢ**: chỉ có bản giả ở `app/lib/data/fake/`; release trả `null` hoặc ném lỗi, giao diện báo "chưa khả dụng" hoặc có thể hỏng.
- **CHƯA CÓ**: chưa có mã nào ngoài giao diện.

| Thành phần | Trạng thái | Bằng chứng | Cần để thành thật |
|---|---|---|---|
| Ghi chú (danh sách, tạo, sửa, ghim, nhân đôi, xóa) | THẬT-LOCAL | `DriftNotesRepository`, `DriftNoteActionsRepository` | Đồng bộ lên Firestore |
| Nội dung ghi chú, định dạng B/I/U (schema v12) | THẬT-LOCAL | `DriftNoteDocumentsRepository`, `inline_spans.dart` | Yjs/CRDT cho sửa chung (chưa có, kiến trúc §5) |
| Thư mục, thẻ, mẫu, thùng rác | THẬT-LOCAL | `DriftFoldersRepository`, `DriftTagsRepository`, `DriftTemplatesRepository`, `DriftTrashRepository` | Job dọn thùng rác 30 ngày phía máy chủ |
| Lịch: sự kiện, lặp, múi giờ, kéo-thả | THẬT-LOCAL; đồng bộ hai máy đã kiểm trên Emulator (Q164, Q165) | `DriftCalendarRepository`, `PullEngine` | Kiểm Firestore thật |
| Việc cần làm, ghi chú gắn sự kiện | THẬT-LOCAL; đồng bộ hai máy đã kiểm trên Emulator (Q164, Q165) | `DriftTasksRepository`, `DriftEventNotesRepository`, `PullEngine` | Kiểm Firestore thật |
| Tìm kiếm | THẬT-LOCAL | `lib/data/search` (đo 5.000 ghi chú) | Không cần máy chủ |
| Cài đặt giao diện, ngôn ngữ, cỡ chữ, cử chỉ | THẬT-LOCAL | `SharedPreferences` | Đồng bộ tùy chọn giữa máy (tùy) |
| i18n vi/en/ja | THẬT-LOCAL (bản dịch nháp) | ARB, 3.488 chuỗi | Người bản ngữ duyệt; luật sư duyệt 53 chuỗi pháp lý |
| Tệp đính kèm | THẬT-LOCAL một phần | `DriftAttachmentsRepository`; nhưng `filePickerProvider` trả `null` ở release (`attachments_providers.dart:25`) | Gói chọn tệp/ảnh; Cloud Storage |
| Xuất ghi chú ra tệp | GIẢ | `noteFileSinkProvider` null ở release (`export_providers.dart:16`) | Gói lưu/chia sẻ tệp |
| Nhật ký lỗi cục bộ | THẬT-LOCAL | `LocalCrashReporter` | Crashlytics khi có Firebase |
| Hàng đợi đồng bộ (outbox) và đồng bộ một người, nhiều máy | THẬT-LOGIC, **chưa kiểm Firebase thật** (cập nhật 2026-12-19, Q165) | `OutboxRecorder`, `SyncEngine`, `FirestoreRemoteGateway`, `PullEngine` (7 bộ sưu tập), gộp xung đột, nhật ký đồng bộ; `remoteGatewayProvider` chỉ nối khi đủ ba điều kiện (đăng nhập thật, đã đồng ý, đã bật; mặc định TẮT). Hành trình 10 kiểm bằng hai máy trên Emulator (`emulator_two_device_journey_test.dart`) | Chủ dự án deploy Rules; kiểm trên Firestore thật (`PluginDocStore` mới chỉ kiểm bằng biên dịch); sổ nhật ký đồng bộ chưa có màn hình |
| Danh tính người dùng | GIẢ | `currentUserIdProvider = 'local'` (`database_providers.dart:17`); `meIdProvider` lấy id từ `FakeMembersRepository` | Firebase Auth `uid` |
| Đăng nhập Google/Apple/email, đăng xuất, phiên hết hạn | GIẢ | `FakeAuthRepository`; release ném `UnimplementedError` | `firebase_auth`, `google_sign_in`, Apple, deep link; khai báo SHA/Team ID |
| Hồ sơ | GIẢ | Nút Lưu là `() {}`, email cứng `quan@example.com` (Q138 đã giao, dev chưa làm) | Đọc/ghi `users/{uid}` |
| Xóa tài khoản | GIẢ | Luồng giao diện; `processAccountDeletion` chưa có | Hàm máy chủ 30 ngày + trang web xóa |
| Không gian làm việc (tạo, chuyển, rời, xóa) | GIẢ | `FakeWorkspaceRepository`; release ném lỗi | Hàm `createWorkspace` (mới có khung), `leaveWorkspace`, xóa |
| Thành viên, vai trò, mời, liên kết mời, chuyển quyền | GIẢ (Drift chỉ có bảng `MemberRows`) | `FakeWorkspaceAdminRepository` null ở release; `workspace_admin_providers.dart:14` | `inviteMember`, `acceptInvite`, `changeRole`, `transferOwnership`; Security Rules đầy đủ |
| Chia sẻ ghi chú/sự kiện, liên kết công khai | GIẢ | `shareRepositoryProvider` ném lỗi ở release; `FakeShareLinkGateway` | `createPublicLink`, `getPublicNote`, Hosting `web/public` |
| Bình luận, @nhắc, bình luận mồ côi | GIẢ | `commentsRepositoryProvider` null ở release | Firestore `comments`, neo bằng Yjs relative position |
| Phiên bản, so sánh, khôi phục | GIẢ | `versionsRepositoryProvider` null ở release | `createSnapshot`, lưu snapshot |
| Hiện diện ("ai đang xem") | GIẢ | `presenceGatewayProvider` null ở release | Firestore presence TTL hoặc RTDB |
| Soạn thảo cộng tác | CHƯA CÓ | Chưa có Yjs/CRDT, chưa spike IME | Spike Yjs trên Dart (rủi ro #1 trong kiến trúc §11) |
| Hộp thông báo, đẩy (FCM) | GIẢ | `inboxRepositoryProvider` null ở release | `firebase_messaging`, `onComment/onMention/onInvite` |
| Nhắc hẹn cục bộ | GIẢ | `reminderSchedulerProvider`, `reminderPermissionServiceProvider` null ở release (`reminder_providers.dart:23-29`) | `flutter_local_notifications`, quyền thông báo OS, `sendReminders` |
| Gói & thanh toán | GIẢ | `planGatewayProvider` null ở release | App Store/Play IAP, `verifyPurchase`; chủ dự án chốt G1 và giá |
| Lịch Google | GIẢ | `FakeGcalGateway` | OAuth, xác minh app Google (mất vài tuần, nộp sớm) |
| Thiết bị đăng nhập, bảo mật | GIẢ | `FakeDevicesGateway` | Dữ liệu phiên từ Auth |
| Khóa ứng dụng | GIẢ | `appLockServiceProvider` null ở release (`app_lock_providers.dart:16`) | `local_auth`, SQLCipher, Keychain/Keystore |
| Quyền riêng tư: cờ từ xa, crash, analytics | GIẢ (cổng cục bộ đã có) | `FakeRemoteFlagsGateway`, `FakeCrashSink` null ở release | Remote Config, Crashlytics, Analytics |
| Báo cáo lỗi, hỗ trợ | GIẢ | `FakeReportGateway` null ở release | Email hỗ trợ thật, kênh gửi |
| Vai trò hiện tại | GIẢ ở debug | Debug tự nâng lên `owner` (`bootstrap.dart:53`); release mặc định ít quyền nhất | Lấy từ `members/{uid}.role` |
| Widget màn hình chính | CHƯA CÓ | Cần mã native | `home_widget`, chủ dự án cho phép |
| Ghi âm giọng nói (`SCR-NOTE-VOICE`) | CHƯA CÓ | Cần mã native | Chủ dự án cho phép |
| Cloud Functions | CHƯA CÓ phần lớn | Chỉ `createWorkspace` | ~25 hàm theo kiến trúc §6 |
| Security/Storage Rules | MỘT PHẦN | 57 + 24 dòng, test ma trận quyền | Hoàn thiện theo `permissions.json`, thử bằng Emulator |
| Môi trường Firebase | CHƯA CÓ | Chưa có `firebase_options_*.dart`, project `bestnote-staging/prod` | Chủ dự án tạo project (asia-east1; kiến trúc ghi `asia-southeast1`, cần thống nhất) |
| Domain chia sẻ, email hỗ trợ | GIẢ | `teamnotes.example` ở dev/staging (`app_env.dart:24-25`); prod là `null` | Chủ dự án chốt |
| Nội dung "Có gì mới" | GIẢ | `release_notes.dart` 4 mục, bản nháp 101 | Duyệt bản nháp rồi nạp |

## 3. Các thao tác người dùng cần để app dùng thật

Cột "Hôm nay" là trạng thái ở bản release trên một máy, không có tài khoản.

| # | Hành trình người dùng | Hôm nay | Khối còn thiếu |
|---|---|---|---|
| 1 | Cài app, mở lần đầu, xem giới thiệu | Giao diện có | Đăng nhập thật; kiểm xem release có vào được app không |
| 2 | Đăng nhập Google/Apple/email, giữ phiên, đăng xuất | Giả | `firebase_auth`, deep link, `firebase_options` |
| 3 | Đồng ý quyền riêng tư (lưu thật, ảnh hưởng đo lường) | Thật-local | Ghi đồng ý lên `users/{uid}` |
| 4 | Tạo không gian, tham gia bằng liên kết mời | Giả | `createWorkspace`, `acceptInvite`, deep link |
| 5 | Tạo/sửa/xóa ghi chú, thư mục, thẻ, mẫu, thùng rác | Thật-local; đồng bộ hai máy đã kiểm trên Emulator (Q164, Q165; thùng rác và khôi phục sang máy kia) | Kiểm Firestore thật; deploy Rules |
| 6 | Soạn ghi chú (B/I/U, checklist, đính kèm ảnh/tệp) | Thật-local, đính kèm bị chặn (không có chọn tệp) | Gói chọn tệp, Cloud Storage |
| 7 | Tìm kiếm ghi chú và sự kiện | Thật-local | — |
| 8 | Tạo/sửa sự kiện, lặp, múi giờ, việc, ghi chú sự kiện | Thật-local; đồng bộ hai máy đã kiểm trên Emulator (Q164, Q165) | Kiểm Firestore thật; deploy Rules |
| 9 | Nhận nhắc hẹn đúng giờ | Giả (không có lịch nhắc ở release) | `flutter_local_notifications`, quyền OS |
| 10 | Dùng ngoại tuyến rồi tự đồng bộ khi có mạng | **Đạt trên Emulator** (Q165): tạo ghi chú, sự kiện, việc ngoại tuyến ở máy A, chưa có mạng thì máy B không thấy và hàng đợi của A giữ nguyên, bật mạng thì máy B thấy đủ và hàng đợi trống; sửa đồng thời gộp đúng kèm nhật ký; xóa sang thùng rác ở máy kia; tài khoản khác không thấy dữ liệu. **Chưa kiểm Firebase thật** (cần Rules đã deploy) | Kiểm trên Firestore thật sau khi chủ dự án deploy Rules; cần chạy tay trên hai thiết bị |
| 11 | Mời đồng nghiệp, đặt vai trò, chuyển quyền, rời/xóa không gian | Giả | Nhóm hàm quyền + Rules + test Emulator |
| 12 | Cùng sửa một ghi chú, thấy ai đang xem | Chưa có | Spike Yjs + IME, presence |
| 13 | Bình luận, @nhắc, xem/khôi phục phiên bản | Giả | Firestore + Functions |
| 14 | Chia sẻ ghi chú/sự kiện qua liên kết | Giả | `createPublicLink`, Hosting |
| 15 | Nhận thông báo đẩy khi được nhắc/mời | Giả | FCM + hàm kích hoạt |
| 16 | Kết nối Lịch Google | Giả | OAuth + xác minh app |
| 17 | Nâng cấp gói, khôi phục mua | Giả | IAP + `verifyPurchase` + giá chốt |
| 18 | Khóa ứng dụng bằng sinh trắc học | Giả | `local_auth`, SQLCipher |
| 19 | Xuất dữ liệu, sao lưu/khôi phục | Giả ở release | Gói lưu tệp, `exportWorkspace` |
| 20 | Xóa tài khoản và dữ liệu (30 ngày) | Giả | `processAccountDeletion`, trang web |
| 21 | Báo lỗi, liên hệ hỗ trợ | Giả | Email hỗ trợ thật |

## 4. Gợi ý thứ tự làm (để thống nhất)

Nguyên tắc: mỗi mốc kết thúc bằng một hành trình chạy thật từ đầu đến cuối trên máy thật, không chỉ thêm màn hình.

| Mốc | Mục tiêu nghiệm thu | Phụ thuộc chủ dự án |
|---|---|---|
| **R0 — Bản release mở được** | Dựng release, mở app, đi hết hành trình 1, 5–8 trên máy thật. Sửa mọi chỗ `UnimplementedError` ở release bằng cổng "chưa khả dụng" an toàn. Gói chọn tệp, thông báo cục bộ, lưu tệp xuất | Không |
| **R1 — Tài khoản thật** | Đăng nhập Google/Apple/email, giữ phiên, hồ sơ lưu thật, đăng xuất | Tạo Firebase staging, tên thương hiệu, cấu hình khóa đăng nhập |
| **R2 — Một người, nhiều máy** | Đồng bộ ghi chú, thư mục, lịch, việc (một người dùng); thùng rác; ngoại tuyến → trực tuyến | Firebase staging; quyết định vùng (`asia-east1` hay `asia-southeast1`) |
| **R3 — Nhiều người** | Không gian, mời, vai trò, chuyển quyền, Rules + test Emulator | Quy tắc vai trò đã chốt |
| **R4 — Cộng tác** | Spike Yjs + IME rồi soạn chung, bình luận, phiên bản, hiện diện | Chấp nhận phương án dự phòng nếu spike không đạt |
| **R5 — Thông báo và chia sẻ** | Nhắc hẹn, FCM, liên kết công khai, Hosting | Domain chia sẻ, email hỗ trợ |
| **R6 — Tiền và Google** | IAP, Lịch Google, xác minh app Google | G1 (có gói trả phí ở 1.0 không), giá |
| **R7 — Vòng đời và phát hành** | Xóa tài khoản, xuất/sao lưu, nội dung "Có gì mới" thật, kiểm máy thật, beta | Duyệt bản dịch, pháp lý |

## 5. Việc cần chủ dự án quyết

1. Chấp nhận mốc R0 làm việc ưu tiên số một (trước Q138–Q144, vốn chỉ là hoàn thiện giao diện).
2. Tạo Firebase `bestnote-staging` và `bestnote-prod`, thống nhất vùng, gửi `firebase_options_<env>.dart`.
3. Chốt tên thương hiệu, domain chia sẻ, email hỗ trợ.
4. Chốt G1 (gói trả phí ở 1.0) và giá; quyết định thời điểm nộp hồ sơ xác minh Lịch Google.
5. Cho phép mã native (widget, giọng nói) hay hoãn sau 1.0.
6. Xác nhận phạm vi 1.0 gồm cộng tác thời gian thực hay chỉ đồng bộ một người dùng trước (ảnh hưởng thứ tự R2–R4).
