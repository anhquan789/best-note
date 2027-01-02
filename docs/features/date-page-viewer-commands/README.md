# Trang ngày cho người chỉ đọc

> Nhánh: `fix/date-page-viewer-commands` · Ngày: 2026-12-25

## Mục tiêu
Người xem và người bình luận không còn thấy lệnh bấm không được.

## Cách hoạt động
- Ghi chú hằng ngày còn trống: "Chưa có ghi chú cho …", không phải nút. Đã có chữ thì vẫn mở được để đọc.
- Việc chưa có giờ: không hiện "Đặt giờ". Việc đã có giờ: vẫn hiện giờ, không dùng màu nút.
- Người sửa được: không đổi.

## Ảnh chụp
![Người xem (sáng)](screenshots/date_page_viewer_light.png)
![Người xem (tối)](screenshots/date_page_viewer_dark.png)

## Kiểm thử
- `app/test/calendar/calendar_date_page_test.dart`: người xem, người bình luận, người sửa; ảnh sáng/tối.
