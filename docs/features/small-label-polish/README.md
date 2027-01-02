# Ba lỗi chữ nhỏ: tên không gian ở màn hẹp, nút liên kết mời, ngày sự kiện

> Nhánh: `fix/small-label-polish` · Ngày: 2026-12-25 · Issue #607

## Mục tiêu
Chữ quan trọng đọc được ở máy hẹp; không lệch nút, không lặp thông tin.

## Cách hoạt động
- Màn hẹp hơn 360 px: nút ở thanh đầu hẹp lại (vẫn đủ vùng chạm 44). Lịch: nhãn "Chỉ xem" nằm dưới tên trong viên không gian. Ghi chú: bỏ mũi tên trong viên (cả viên vẫn bấm được).
- Màn gửi mã mời: "Sao chép liên kết" và "Gửi liên kết" xếp dọc, cao bằng nhau.
- Chi tiết sự kiện: ngày ghi một lần, có thứ và năm, đúng thứ tự vi/en/ja.
- Sửa thêm: hàng "Đã đồng bộ" ở Ghi chú tràn ngang khi chữ 200% trên máy hẹp, nay xuống dòng.

## Ảnh chụp
![Lịch 300 px (sáng)](screenshots/calendar_300_light.png)
![Lịch 300 px (tối)](screenshots/calendar_300_dark.png)
![Ghi chú 300 px (sáng)](screenshots/notes_300_light.png)
![Ghi chú 300 px (tối)](screenshots/notes_300_dark.png)
![Chi tiết sự kiện (sáng)](screenshots/event_light.png)
![Chi tiết sự kiện (tối)](screenshots/event_dark.png)
![Gửi mã mời (sáng)](screenshots/invite_light.png)
![Gửi mã mời (tối)](screenshots/invite_dark.png)

## Kiểm thử
- `app/test/layout_small_labels_test.dart`: bề rộng tên ở 300 px (hai vai, ba ngôn ngữ), chữ 200% không tràn, ngày ghi một lần.
- `app/test/workspace/invite_deep_link_ui_test.dart`: hai nút cao bằng nhau ở 402 px, chữ 100% và 200%.

## Ghi chú / việc còn lại
Không.
