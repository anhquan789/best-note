# Hết giờ tạm dừng đồng bộ thì màn đang mở tự đổi (Q251)

**Lỗi:** tạm dừng 1 giờ rồi để màn Cài đặt đồng bộ mở: hết giờ đồng bộ đã chạy lại nhưng màn vẫn ghi đang tạm dừng.

**Sửa:** màn hẹn đúng lúc hết tạm dừng và đọc lại đồng hồ khi app quay lại từ nền; hẹn giờ nằm ở màn (không ở provider) và hủy khi rời màn.

**Kiểm:** `app/test/settings/sync_pause_expiry_test.dart`. Giao diện không đổi.

| | Đang tạm dừng | Hết giờ |
| --- | --- | --- |
| Sáng | ![](screenshots/dang-tam-dung-sang.png) | ![](screenshots/het-gio-sang.png) |
| Tối | ![](screenshots/dang-tam-dung-toi.png) | ![](screenshots/het-gio-toi.png) |
