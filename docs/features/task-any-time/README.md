# Q300: đặt giờ bất kỳ cho việc

Lưới giờ của việc chỉ có 06:00 đến 21:30, bước 30 phút. Nay có ô "Giờ khác" mở bảng chọn giờ sẵn có (`time_sheet.dart`, chế độ một giờ) ở:

- bảng sửa việc,
- bảng đặt giờ,
- bảng thêm việc (đặt giờ ngay khi tạo, có "Bỏ giờ").

Bảng chọn đi theo bước 15 phút, đủ 24 giờ. Giờ đang có ngoài lưới (khuya, giờ lẻ từ tệp nhập) hiện thành một ô được chọn; mở "Giờ khác" rồi bấm Xong thì giờ lẻ được làm tròn về bước 15 phút.

Chuỗi mới chờ chủ dự án duyệt (vi/en/ja): `dayOtherTime`. Chưa thử trên máy thật.

(Ảnh: ô vuông ở một tên việc là chữ Nhật, do phông không được nạp trong test.)

| | Sáng | Tối |
|---|---|---|
| Đặt giờ | ![](screenshots/dat-gio-sang.png) | ![](screenshots/dat-gio-toi.png) |
| Giờ khác | ![](screenshots/gio-khac-sang.png) | ![](screenshots/gio-khac-toi.png) |
