# Thông báo: giờ yên lặng cho lời nhắc, hộp Thông báo

> Nhánh: `feat/notif-more` · Ngày: 2026-12-05 · Gói WP-11 lát 2 (Q31) · PR: sẽ ghi sau khi mở

## Mục tiêu
- Lời nhắc rơi vào giờ yên lặng vẫn đến **đúng giờ đã đặt**, chỉ không tiếng, không rung (Q407, theo prototype `notif-settings.html`); đúng cả khi đổi giờ mùa hè.
- Màn **Thông báo** (`SCR-NOTIF-LIST`): xem lời mời họp, đổi giờ, @nhắc đến, việc được giao, trả lời; không lộ nội dung khi mất quyền.
- `SCR-NOTIF-REMINDER` (sheet "Nhắc tôi trước") đã có từ trước, nay được gắn mã màn trong chú thích; `SCR-NOTIF-PUSH` là xem thử trên màn hình khóa đã nằm trong màn giải thích quyền thông báo.

## Cách hoạt động
- `data/reminders/quiet_hours_plan.dart`: `applyQuietHours` đánh dấu `silent` cho nhắc rơi vào giờ yên lặng (giờ tường của người xem); không dời, không bỏ. `applyNotificationPrefs`: loại "lời nhắc" tắt thì không lời nhắc nào. Android dùng kênh `reminders_silent` (không âm thanh, không rung, mức thấp; âm thanh của kênh không đổi được sau khi tạo), iOS đặt `presentSound: false`. Id nhắc im lặng khác bản kêu nên bật/tắt/đổi giờ yên lặng thì lịch được đặt lại.
- `planAllReminders(..., prefs:)` áp lựa chọn đó; `reminderAutoSyncProvider` truyền `notificationPrefsProvider` và lập lịch lại khi đổi giờ yên lặng/loại nhắc.
- `data/notifications/inbox.dart`: sắp xếp, đếm chưa đọc, đánh dấu đã đọc, nhóm Hôm nay/Hôm qua/Trước đó theo ngày của người xem (múi giờ, không phải UTC), lọc theo loại đang bật, `displayText` chỉ trả câu bảo vệ cho mục mất quyền.
- `NotificationInboxRepository` (bản giả; release báo "chưa khả dụng"), `inboxProvider` (đánh dấu lạc quan, lỗi thì hoàn lại), màn `/notifications` mở từ biểu tượng chuông ở thanh Ghi chú: biểu ngữ ngoại tuyến, "thông báo đẩy đang tắt" + "Cách bật", chạm chấm xanh hoặc vuốt phải để đánh dấu đã đọc, chạm mục mất quyền mở bảng giải thích.

- **Ghi chú khóa:** `InboxItem.noteId`; hộp thư ẩn (`hidden` + `lockedNote`) mọi mục thuộc ghi chú đang khóa + "Ẩn xem trước" (tra `noteLockSettingsProvider`, không phụ thuộc phiên mở khóa) và hiện câu riêng "Ghi chú này đang khóa". Nhắc việc thuộc ghi chú như vậy giữ giờ nhưng tiêu đề thành "Nhắc việc trong ghi chú đã khóa" (`planAllReminders(hiddenNoteIds:)`, nối ở `reminderAutoSyncProvider`).

## Ảnh chụp (iPhone 17 Pro, bản debug với dữ liệu giả)
| | Sáng | Tối |
|---|---|---|
| Thông báo | ![](screenshots/inbox-light.png) | ![](screenshots/inbox-dark.png) |

## Kiểm thử
- `test/reminders/quiet_hours_plan_test.dart`, `quiet_hours_silent_test.dart`: mốc 22:00/07:00, qua nửa đêm, New York qua 08/03 và 01/11, quét mọi mốc 15 phút trên 5 múi giờ/ngày đổi giờ (giữ đúng giờ, im lặng đúng khi trong khoảng), đặt lại không trùng khi đổi giờ yên lặng, thay nhắc đã dời từ bản cũ, kênh Android/iOS không phát tiếng.
- `test/notifications/locked_note_content_test.dart` (đỏ trước): ghi chú khóa + ẩn xem trước không lộ nội dung ở hộp thư và ở lời nhắc; tắt ẩn xem trước, không khóa, ghi chú khác: như cũ.
- `test/notifications/inbox_test.dart` (đỏ trước), `notifications_page_test.dart`: logic hộp thư, provider (lỗi, hoàn lại), màn (nhóm ngày, đã đọc, vuốt, mất quyền không lộ nội dung, ngoại tuyến/đẩy tắt, rỗng, lỗi, đang tải, chữ 200%).

## Ghi chú / việc còn lại
- Giờ yên lặng cho **thông báo đẩy từ máy chủ** (`Delivery.silent`) do bộ gửi quyết định khi nối FCM (TODO M3); ở đây xử lý lời nhắc cục bộ.
- Chưa có chấm chưa đọc trên biểu tượng chuông; bản thật chờ Firebase. Chuỗi tiếng Việt cứng (chờ i18n).
