# Màn đồng bộ cho biết đang tải dữ liệu lần đầu (Q303)

Máy mới cài hoặc máy thứ hai: trong lúc kéo toàn bộ dữ liệu về, Trung tâm đồng bộ và màn hàng đợi ghi "Đang tải dữ liệu lần đầu" thay vì "đang gửi" hay "đã đồng bộ hết".

"Lần đầu" nghĩa là máy chưa từng đồng bộ xong và chưa kéo trọn lần nào. Đứt mạng giữa chừng thì lần thử lại vẫn tính là lần đầu; các trang đã tải được giữ, kéo tiếp từ con trỏ.

| Sáng | Tối |
|---|---|
| ![Đang tải lần đầu, nền sáng](screenshots/first-download-light.png) | ![Đang tải lần đầu, nền tối](screenshots/first-download-dark.png) |

## Số đo tốc độ kéo đầu

Emulator với Rules thật trên máy Mac, độ trễ giả 150 ms mỗi trang, mỗi ghi chú 10 đoạn.

| Số ghi chú | Thời gian | Lượt đọc trang | Khựng dài nhất |
|---|---|---|---|
| 500 | 4,1 giây | 9 | 35 ms (một lần) |
| 5.000 | 12,9 giây | 32 | 22 ms |

Dưới ngưỡng 1 phút nên không sửa bộ kéo. Chưa đo trên điện thoại và mạng di động thật.
