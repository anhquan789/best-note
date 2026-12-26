# Smoke test bản release: dùng được từ đầu đến cuối, không cần mạng

> Nhánh: `test/release-boot-smoke` · Ngày: 2026-12-15 · PR: Q151 (ƯU TIÊN CAO) · chốt R0 của `docs/REALITY-CHECK.md`

## Mục đích
Chứng minh bằng test tự động (chạy trong `flutter test`/CI) rằng bản release đi trọn một hành trình thật. Test dùng ĐÚNG cách nối của release (`releaseModeProvider` = true, `useLocalDataProvider` = true, vai trò qua `bootRoleOverride(debug: false)`, DB Drift trong bộ nhớ); chỉ ba plugin nền tảng bị thay bằng cổng giả: thông báo (`FakeNotificationsGateway`), chia sẻ tệp (`FakeFileShareGateway`), chọn tệp (`RawFilePicker` giả).

## Hành trình được kiểm (`app/test/release/release_boot_smoke_test.dart`)
`/welcome` → `/login` (Dùng trên máy này) → `/consent` → `/intro` → `/choose` → tạo không gian cá nhân → ghi chú nhanh (lưu, quay về thấy trong danh sách) → mở ghi chú, sửa, gắn thẻ → xóa vào thùng rác và khôi phục → sự kiện có nhắc (đúng một thông báo được lên lịch ở giờ UTC đúng; màn sửa sự kiện không ghi "Chưa khả dụng") → đính kèm tệp → xuất ghi chú (tệp `.md`, bảng chia sẻ mở một lần) → tìm kiếm → Cài đặt → Hồ sơ lưu tên.
Sau mỗi màn quan trọng kiểm: không có ngoại lệ chưa bắt và không có chữ "chưa khả dụng" (riêng dòng giải thích PDF là chủ ý). Ca thứ hai cố ý đưa bộ lập lịch về `null` ở release và chứng minh bộ kiểm bắt được.

## Lỗi thật mà smoke test bắt được (đã sửa trong PR này)
1. **Vai trò mặc định "chỉ xem" ở release**: tạo không gian xong vẫn không tạo/sửa được ghi chú nào. → `LocalModeRoleNotifier` (chủ sở hữu khi chạy cục bộ), nối qua `bootRoleOverride`.
2. **Lập lịch nhắc không bao giờ chạy**: `reminderAutoSyncProvider` không được ai theo dõi nên thông báo không được lên lịch. → `BestNoteApp` theo dõi nó.
3. **Danh sách ghi chú cũ sau khi tạo ghi chú**: danh sách nằm sẵn bên dưới màn tạo nên không dựng lại. → `localWriteTickProvider` (tăng mỗi lần ghi DB) để `notesProvider` đọc lại.
4. **Hồ sơ trống**: DB cục bộ không có thành viên của chính người dùng và `meIdProvider` là id demo. → `DriftMembersRepository.ensureMe` tạo Chủ sở hữu cục bộ; `meIdProvider` dùng id cục bộ ở phiên cục bộ.
5. Test cũ `settings_test` (commit `test(fix)`): `BestNoteApp` nay nghe lịch nên test phải hủy cây/container trước khi kết thúc.

## Còn tồn tại (ghi nhận, chưa sửa trong PR này)
- Tên không gian ở đầu danh sách vẫn là dữ liệu demo "Studio Hoa Mai" (`LocalWorkspaceRepository.createWorkspace` chưa lưu gì).
- Màn chọn không gian hiện tên demo "Quân Phạm"; màn Hồ sơ ghi "Lấy từ tài khoản Google" dù là phiên cục bộ.
- Màn "Tùy chỉnh lần đầu" còn dòng nội bộ "Đề xuất CS-14 — chờ chủ dự án duyệt ở G1".
- Phiên đăng nhập cục bộ và lựa chọn không gian chưa được lưu qua lần mở app sau (cần kiểm riêng).

## Kiểm tay trên máy thật (người kiểm)
Android (thật hoặc emulator API 33+) và iPhone, bản release, tắt Wi‑Fi/dữ liệu:
- [ ] Mở app → "Dùng trên máy này" → tạo không gian → tạo ghi chú → thoát hẳn app, mở lại: dữ liệu còn.
- [ ] **Thông báo**: tạo sự kiện bắt đầu sau ~12 phút, nhắc trước 10 phút → hệ điều hành hỏi quyền (Android 13+/iOS) → cấp → thông báo hiện đúng giờ khi app đóng; chạm vào mở đúng sự kiện. Thử từ chối quyền rồi dùng "Mở Cài đặt".
- [ ] **Chọn tệp**: Đính kèm → chọn một PDF và một ảnh từ thư viện → tệp hiện trong danh sách; từ chối quyền thư viện thì có thông báo rõ ràng.
- [ ] **Chia sẻ/lưu tệp**: Ghi chú → Xuất → Lưu hoặc chia sẻ → bảng hệ điều hành mở; lưu vào Tệp (iOS)/Drive hoặc gửi cho ứng dụng khác, tệp mở được.
- [ ] Tìm kiếm ra ghi chú vừa tạo; Hồ sơ đổi tên lưu được.

**Chưa kiểm trên iOS**: `AppDelegate` và cấu hình quyền thông báo (plugin `flutter_local_notifications` cần thêm đoạn khởi tạo/ủy quyền ở `AppDelegate.swift` khi chạy thật), `UIActivityViewController` của chia sẻ tệp trên iPad (`sharePositionOrigin`). Android: chưa build release thật (chỉ phân tích tĩnh).
