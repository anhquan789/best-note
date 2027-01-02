# Chạm thông báo nhắc của không gian khác (Q189 phần d)

Backlog: Q189 phần cuối. Nối tiếp [phần 1](../app-content-by-workspace/README.md), [2](../app-content-by-workspace-2/README.md), [3](../app-content-by-workspace-3/README.md).

## Đã làm
- Nhắc hẹn mang mã không gian chứa nó (`Reminder.workspaceId`, không nằm trong `Reminder.id` nên không lập lại lịch hàng loạt); payload thông báo có thêm `wid` (chỉ chữ, số, `_`, `-`).
- `reminderTapHandlerProvider`: chạm nhắc của không gian khác không gian đang mở thì chuyển qua `switchTo` (đổi cả vai: người xem của nơi đó thì không sửa được) rồi mới mở đúng màn; không gian cá nhân đi bằng `local-ws`. Dùng cho cả lúc app đang chạy và lúc app mở từ thông báo.
- Không gian đã bị gỡ, không còn trong danh sách, hoặc đã mất quyền (`lostWorkspaceIdsProvider`): không mở sai nơi, giữ nguyên không gian đang mở, hiện thông báo "Lời nhắc này thuộc một không gian bạn không còn ở nên không mở được" (vi/en/ja).
- Mất mạng nên danh sách không gian thiếu mà dữ liệu nơi đó vẫn ở trên máy: tải lại danh sách một lần; vẫn không có thì báo "Chưa mở được… Kiểm tra mạng", không nói là không còn ở.
- Thông báo đã đặt từ bản cũ (payload không có `wid`) mở trong không gian đang mở như trước; chúng được đặt lại kèm `wid` khi lịch nhắc đổi.

## Chưa làm
Test Emulator hai người dùng (thuộc Q191); thử tay trên máy thật việc chạm thông báo.

## Kiểm tra
`test/reminders/reminder_tap_workspace_test.dart` (payload, chuyển không gian và vai, không còn, payload lạ, hai ca mức màn hình), `reminders_all_workspaces_test.dart` (nhắc gắn đúng mã không gian).

## Ảnh
`screenshots/reminder_gone_notice_light.png`, `_dark.png`: thông báo khi nhắc thuộc không gian không còn (chụp từ widget test golden, chưa chụp trên Simulator).
