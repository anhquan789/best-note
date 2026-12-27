# Bắt đầu với dữ liệu trống sau khi tệp dữ liệu hỏng (Q336)

Trên màn báo tệp hỏng, sau khi đã lưu phần còn đọc được (Q329), hoặc không có gì để lưu, hiện thêm "Bắt đầu với dữ liệu trống". Bấm vào còn phải xác nhận: app nói tệp cũ được giữ lại, còn bao nhiêu thay đổi chưa gửi sẽ không lên máy chủ, bao nhiêu mục của ghi chú đang khóa sẽ không quay lại, và việc gì xảy ra tiếp.

| | Sáng | Tối |
|---|---|---|
| Sau khi lưu | ![nút](screenshots/offer-light.png) | ![nút](screenshots/offer-dark.png) |
| Xác nhận | ![xác nhận](screenshots/confirm-light.png) | ![xác nhận](screenshots/confirm-dark.png) |

Ảnh dựng từ widget test với số liệu giả. Chưa thử trên máy thật.

- Tệp hỏng cùng `-journal`, `-wal`, `-shm` được chuyển vào thư mục `<tên tệp>.damaged-<giờ UTC>` trong thư mục dữ liệu của app. Không xóa; làm lần nữa thì thêm số, không đè.
- Thư mục mang đuôi `.moving` tới khi chuyển xong. Bị tắt giữa chừng thì lần mở sau làm nốt trước khi mở tệp, để tệp mới không nằm cạnh nhật ký dở của tệp cũ. Chưa chuyển được gì thì vẫn thấy màn báo.
- Đang bật đồng bộ thì tệp mới kéo lại mọi thứ từ máy chủ (chưa có con trỏ, hàng đợi trống nên không gửi lệnh xóa nào). Chưa bật và đã lưu được tệp thì app mở màn Nhập.
- Ghi chú đang khóa chưa từng lên máy chủ và không có trong tệp cứu: chúng chỉ còn trong tệp cũ được giữ lại.
- Chưa có màn nào để mở hay xóa bản giữ lại. Đăng xuất và xóa tài khoản không đụng tới thư mục này (chờ chủ dự án quyết).
