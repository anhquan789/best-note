# Nhắc hẹn cục bộ thật (thông báo của hệ điều hành)

> Nhánh: `feat/local-reminders` · Ngày: 2026-12-15 · PR: Q149 (ƯU TIÊN CAO) · R0 của `docs/REALITY-CHECK.md`

## Vấn đề
Phần tính lời nhắc, đồng bộ và xin quyền đã có, nhưng ở release không có bộ lập lịch thật nên lời nhắc "chưa khả dụng": không có thông báo nào hiện.

## Thay đổi
- `NotificationsGateway` (`data/reminders/notifications_gateway.dart`): cổng mỏng tới thông báo hệ điều hành (khởi tạo, lên lịch/hủy/liệt kê, quyền, mở Cài đặt, luồng chạm, payload lúc mở app). Bản thật `FlutterNotificationsGateway` (plugin `flutter_local_notifications` 23.1.0, đánh dấu `coverage:ignore-file`); bản giả `FakeNotificationsGateway` cho test.
- `local_notifications.dart`: `LocalNotificationScheduler` (id số băm FNV-1a ổn định từ id lần nhắc; thông báo chỉ có tiêu đề; giờ UTC), `LocalNotificationPermissionService` (đang bật → đã cấp; chưa bật + chưa từng hỏi → chưa quyết định; chưa bật + đã hỏi → bị từ chối, nhớ bằng `pref.notifPermissionAsked`), `routeForPayload` chỉ chấp nhận `/calendar/event/:id` và `/calendar/day`.
- Provider: release dùng bản thật qua `notificationsGatewayProvider`; debug/test giữ bản giả. `reminderTapBootProvider` (xem trong `BestNoteApp`) mở đúng màn khi chạm thông báo lúc app đang chạy và xử lý đúng một lần thông báo đã mở app từ trạng thái tắt; payload lạ/hỏng/trỏ ra ngoài bị bỏ.
- Android: quyền `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, hai receiver của plugin, bật core library desugaring.
- Việc có hạn (`task:…`) mở lịch ngày; sự kiện mở chi tiết sự kiện.

## Giới hạn (nói thật)
- Chưa build/chạy trên Android hay iPhone thật: phần plugin chỉ được kiểm bằng phân tích tĩnh; logic còn lại kiểm bằng cổng giả.
- Dùng lịch không chính xác (`inexactAllowWhileIdle`) để khỏi cần quyền báo thức chính xác: có thể lệch vài phút khi máy tiết kiệm pin.
- Hệ điều hành không phân biệt "từ chối" và "từ chối vĩnh viễn" nên màn Cài đặt luôn có nút "Mở Cài đặt".
- iOS: chưa thêm cấu hình riêng ngoài mặc định của plugin; tên kênh Android là tiếng Anh ("Reminders").

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chữ hiện khối vì test chỉ nạp font Roboto; chưa dùng simulator).

| Màn Cài đặt thông báo | Sáng | Tối |
|---|---|---|
| Release, quyền bị từ chối (hiện nút bật lại) | ![](screenshots/denied-light.png) | ![](screenshots/denied-dark.png) |
| Release, đã cấp quyền | ![](screenshots/granted-light.png) | |

## Kiểm thử
`app/test/reminders/local_notifications_test.dart` (20 ca): id ổn định, route/payload, lên lịch/thay/hủy/liệt kê, luồng đầy đủ qua `ReminderCoordinator` (múi giờ Tokyo, sự kiện lặp, chỉ có tiêu đề), quyền (3 trạng thái, request, mở Cài đặt, bị từ chối không lên lịch), wiring provider release/debug, deep link chạm/khởi động nguội/payload lạ. Ba ca cũ về "release chưa có bản thật" đổi trong commit `test(fix)`.
