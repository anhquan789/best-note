# Luồng xin quyền thông báo (lát 1)

> Nhánh: `feat/notif-permission-flow` · Ngày: 2026-12-05 · Gói: WP-11 (lát 1) · Màn: SCR-NOTIF-PRIMER, SCR-NOTIF-OSPROMPT, SCR-NOTIF-DENIED, SCR-NOTIF-SETTINGS

## Mục tiêu
Xin quyền thông báo đúng cách ở mọi lối vào (màn sự kiện lẫn Cài đặt › Thông báo): giải thích trước, chỉ hỏi hệ điều hành khi còn hỏi được, chỉ đường bật lại khi bị chặn; thử được cả ba trạng thái (chưa hỏi, từ chối, từ chối vĩnh viễn) bằng bản giả.

## Đã có từ trước (giữ nguyên)
`ReminderPermissionService`/`ReminderPermissionGate` (chưa hỏi → primer; từ chối vĩnh viễn → mở Cài đặt; không bao giờ tự bật hộp thoại hệ điều hành), `FakeReminderPermissionService`, màn Cài đặt › Thông báo (sáu loại, giờ yên lặng).

## Lát này làm thêm
- **Xem thử thông báo** ở màn giải thích (SCR-NOTIF-PRIMER): chạm "Lời nhắc sự kiện / Việc được giao / Bình luận mới" để thấy thông báo mẫu; không hỏi hệ điều hành.
- **Hộp thoại hệ điều hành mô phỏng** (SCR-NOTIF-OSPROMPT, chỉ bản debug với dịch vụ giả `interactive`): sau "Bật thông báo" hiện hộp thoại giống của máy với "Cho phép / Không cho phép" để thử cả hai kết quả; kết quả đi qua đúng đường `requestAfterPrimer`. Release không có màn này (hộp thoại thật do máy hiển thị).
- **Lối vào từ Cài đặt › Thông báo** (SCR-NOTIF-SETTINGS): chưa hỏi → nút "Bật thông báo" chạy cả luồng; bị từ chối → thêm "Hướng dẫn 3 bước" (màn SCR-NOTIF-DENIED) cạnh "Xem cách bật lại"; thẻ tự cập nhật sau khi quay về. Bản chưa có dịch vụ thông báo thật (release) ghi rõ "chưa khả dụng", không có nút bật.
- Luồng xin quyền chuyển sang `core/widgets/notif_permission_flow.dart` (dùng chung hai nơi, không import chéo feature) và **bỏ toàn bộ số cứng** (khoảng cách, cỡ chữ, độ dày viền → token); chuỗi chuyển sang `NotifFlowStrings`. Có test chặn số cứng ở tệp này.

## Ảnh chụp
![Cài đặt (sáng)](screenshots/settings-light.png) ![Cài đặt (tối)](screenshots/settings-dark.png)
![Giải thích + xem thử (sáng)](screenshots/primer-light.png) ![Giải thích + xem thử (tối)](screenshots/primer-dark.png)
![Hộp thoại hệ điều hành mô phỏng (sáng)](screenshots/osprompt-light.png) ![Hộp thoại hệ điều hành mô phỏng (tối)](screenshots/osprompt-dark.png)
![Bị từ chối ở Cài đặt (sáng)](screenshots/settings-denied-light.png) ![Bị từ chối ở Cài đặt (tối)](screenshots/settings-denied-dark.png)
![Thông báo đang tắt (sáng)](screenshots/denied-light.png) ![Thông báo đang tắt (tối)](screenshots/denied-dark.png)

## Kiểm thử
- `test/notifications/notif_flow_more_test.dart` (đỏ trước): xem thử thông báo (đổi theo loại, không hỏi hệ điều hành); hộp thoại mô phỏng (chưa hỏi cho tới khi chọn; Cho phép → được cấp; Không cho phép → false; bản giả thường không có hộp thoại); Cài đặt (chưa hỏi → bật được; "Để sau"; từ chối vĩnh viễn → hướng dẫn → mở Cài đặt → bật lại; đã cấp không có nút; release báo chưa khả dụng); chặn số cứng.
- `test/calendar/reminder_permission_flow_test.dart` (luồng đủ ba trạng thái, từ chối vĩnh viễn, mở Cài đặt, golden): chỉ đổi đường dẫn import.

## Ghi chú / việc còn lại
- "Gửi thử một thông báo" và "Lời nhắc mặc định" của prototype (cần plugin thông báo thật) để lát sau; nối `flutter_local_notifications`/`permission_handler` thật cũng ở lát sau.
- Mặc định bản debug dùng dịch vụ giả tương tác; "Mở Cài đặt" giả lập người dùng bật quyền.
