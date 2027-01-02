# Thiết bị đã đăng nhập, Bảo mật, Báo cáo lạm dụng

> Nhánh: `feat/settings-devices-report` · Ngày: 2026-12-06 · PR: xem PR của nhánh này

Mã màn hình: `SCR-SET-DEVICES` (Thiết bị đã đăng nhập), `SCR-SET-SECURITY` (Bảo mật), `SCR-SET-REPORT` (Báo cáo nội dung lạm dụng). Hàng đợi Q40, lát 3 của WP-15.

## Mục tiêu
Cho người dùng thấy máy nào đang đăng nhập tài khoản và đăng xuất máy lạ từ xa; xem một chỗ tình trạng bảo vệ của app; báo cáo nội dung lạm dụng mà không gửi kèm tiêu đề hay nội dung.

## Cách hoạt động
- Lối vào: Cài đặt → Tài khoản → "Thiết bị đã đăng nhập" (`/settings/devices`) và "Bảo mật" (`/settings/security`); Cài đặt → Hỗ trợ → "Báo cáo nội dung lạm dụng" (`/settings/report`, nhận thêm `?kind=&id=&ws=` để mở từ một nội dung cụ thể).
- Thiết bị: "Máy này" lên đầu và không có nút đăng xuất; máy khác sắp theo mới dùng gần nhất, mỗi máy có "Đăng xuất" và có xác nhận trước. "Đăng xuất tất cả máy khác" cũng xác nhận. Ngoại tuyến: vẫn xem danh sách đã tải, nút đăng xuất bị khóa kèm biểu ngữ, hành động báo "Cần có mạng". Lỗi máy chủ giữ nguyên danh sách.
- Bảo mật: thẻ trạng thái (đã khóa/chưa có khóa), lối tới màn Khóa ứng dụng, chọn thời gian khóa lại (dùng cài đặt khóa hiện có), ghi chú giới hạn của khóa, lối tới thiết bị, và mục "Đăng nhập trên máy mới" luôn bật (không tắt được).
- Báo cáo: chọn loại (hoặc dùng loại từ nội dung được truyền vào), lý do, ghi chú thêm (tối đa 500 ký tự; bắt buộc với "Lý do khác"). Gói gửi đi chỉ có `kind`, `contentId`, `workspaceId`, `reason` và `note` do chính người báo gõ; không có tiêu đề, nội dung hay tên. Cần mạng; lỗi thì chữ đã nhập vẫn còn. Thành công hiện mã báo cáo.
- Cổng trừu tượng: `DevicesGateway` và `ReportGateway`. Bản debug/test dùng bản giả; bản release chưa có cổng thật (chờ nối Firebase, M4) nên cả hai màn báo "chưa khả dụng", không rơi âm thầm về bản giả.

## Ảnh chụp
![Thiết bị (sáng)](screenshots/devices-light.png)
![Thiết bị (tối)](screenshots/devices-dark.png)
![Bảo mật (sáng)](screenshots/security-light.png)
![Bảo mật (tối)](screenshots/security-dark.png)
![Báo cáo (sáng)](screenshots/report-light.png)
![Báo cáo (tối)](screenshots/report-dark.png)

## Kiểm thử
- Logic và provider: `app/test/settings_security/devices_test.dart` (sắp xếp, không đăng xuất được máy đang cầm, ngoại tuyến chặn, lỗi giữ danh sách, release báo chưa khả dụng), `abuse_report_test.dart` (gói chỉ có mã, cắt 500 ký tự, "Khác" cần ghi chú, ngoại tuyến/lỗi/release).
- Giao diện: `devices_page_test.dart`, `report_page_test.dart`, `security_page_test.dart` (xác nhận hủy/đồng ý, ngoại tuyến, chữ 200% và giao diện tối không tràn).

## Ghi chú / việc còn lại
- Chưa có màn "không có quyền xem nội dung" của báo cáo (cần kiểm quyền theo nội dung); chưa đính ảnh chụp màn hình vào báo cáo.
- Bảo mật chưa có công tắc "Ẩn nội dung khi chuyển app" và "Xem nhật ký thay đổi" (nhật ký thuộc Q43).
- Địa điểm máy chỉ là chuỗi do cổng trả về; thời hạn lưu nhật ký đăng nhập chờ pháp lý (NFR-018).
