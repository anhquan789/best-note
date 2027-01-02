# Lịch Google chỉ đọc (WP-17)

> Nhánh: `feat/gcal-readonly` · Ngày: 2026-12-05 · PR: xem PR của nhánh này

## Mục tiêu
Người dùng kết nối Lịch Google để xem sự kiện Google ngay cạnh lịch của không gian làm việc. Một chiều (Google → app), chỉ đọc, chỉ chủ tài khoản thấy.

## Cách hoạt động
- **SCR-GCAL-CONNECT** (`/settings/gcal`): giới thiệu 3 bước, "App sẽ / App sẽ không", quyền xin `calendar.readonly`. "Tiếp tục tới Google" mở đồng ý của Google. Hủy: "Chưa kết nối Lịch Google" (Thử lại / Để sau). Bị quản trị viên Google chặn: "Tài khoản này không được phép kết nối". Đã kết nối: tài khoản, chọn lịch, ghi chú "Chỉ mình bạn thấy".
- **SCR-GCAL-ERROR** (cùng route, theo trạng thái): hết hạn / bị thu hồi / Google lỗi. Dữ liệu đã tải được giữ (đánh dấu có thể cũ), có công tắc "Ẩn sự kiện Google có thể đã cũ", Kết nối lại (giữ lịch đã chọn), Về Lịch, ngắt kết nối. Lịch và ghi chú của không gian không bị ảnh hưởng.
- **SCR-GCAL-DISCONNECT** (`/settings/gcal/disconnect`): xác nhận bằng sheet. Xóa token và dữ liệu Google trên máy NGAY, kể cả khi ngoại tuyến; việc thu hồi ở Google chờ có mạng (`revokePending`, thử lại bằng `retryRevoke`). Lịch Google và lịch team không đổi.
- **SCR-GCAL-OVERLAY** (`/calendar/google`, vào từ menu Lịch hoặc "Xem trên Lịch"): danh sách sự kiện Google theo ngày, huy hiệu G, chạm mở chi tiết CHỈ ĐỌC (không sửa/xóa), công tắc lớp, Làm mới (ngoại tuyến thì báo cần mạng), banner khi kết nối hỏng.
- Release: chưa có cổng thật (`gcalGatewayProvider` null) nên mọi màn báo "Lịch Google chưa khả dụng".
- Dữ liệu: trạng thái giữ trong bộ nhớ (`GcalNotifier`), chưa lưu bền. Sự kiện Google là kiểu riêng `ExternalEvent`, không đi qua outbox hay đồng bộ cho đồng đội.

## Ảnh chụp
![Giới thiệu (sáng)](screenshots/intro-light.png)
![Đã kết nối (sáng)](screenshots/connected-light.png)
![Đã kết nối (tối)](screenshots/connected-dark.png)
![Lớp phủ (sáng)](screenshots/overlay-light.png)
![Lớp phủ (tối)](screenshots/overlay-dark.png)

## Kiểm thử
- Logic thuần: `app/test/gcal/gcal_test.dart` (phạm vi chỉ đọc, chỉ chủ thấy, hết hạn giữ dữ liệu, kết nối lại giữ lựa chọn, ngắt kết nối xóa sạch).
- Cổng, bản giả và trạng thái: `app/test/gcal/gcal_providers_test.dart` (hủy, bị chặn, ngoại tuyến, hết hạn/thu hồi/lỗi, thu hồi chờ mạng, release không có cổng).
- UI bốn màn: `app/test/gcal/gcal_ui_test.dart` (mọi trạng thái, 200% chữ và giao diện tối không tràn). Lối vào: `settings_test.dart`, `calendar_offline_entry_test.dart`.

## Ghi chú / việc còn lại
- TODO M4: cổng thật dùng Google Sign-In/OAuth `calendar.readonly`, lưu refresh token phía máy chủ.
- "Mở trong Lịch Google" chưa có (chưa có gói mở liên kết ngoài).
- Công tắc từ xa `gcal` (kill-switch) sẽ nối ở Q35 (Quyền riêng tư).
- Lớp Google chưa vẽ trực tiếp lên lưới tháng/tuần/ngày; hiện có màn danh sách riêng.
- Ảnh tối của màn giới thiệu chưa chụp.
