# Q260: bỏ các nút chỉ báo "sẽ có ở bước sau"

Quy tắc: chỗ đã có màn đích thì nối tới, chỗ chưa có thì ẩn.

| Chỗ | Trước | Sau |
|---|---|---|
| Ghi chú › menu › Thành viên | thông báo | mở màn Thành viên |
| Cài đặt › tìm không thấy › Mở Trợ giúp | thông báo | mở màn Trợ giúp |
| Cài đặt › Quản trị không gian | thông báo | bỏ hàng này: trùng "Cài đặt của không gian" và mô tả những mục chưa có; tìm "quản trị" ra hàng còn lại |
| Cài đặt không gian › không có chủ sở hữu › Liên hệ hỗ trợ | thông báo | mở màn Trợ giúp |
| Tạo ghi chú (chỉ xem) › Chuyển không gian | thông báo | mở bảng chuyển không gian |
| Chia sẻ ghi chú › Gửi | thông báo | đưa liên kết cho cổng chia sẻ; bản phát hành chưa có cổng nên ẩn |
| Bảng chuyển không gian › Có lời mời / Tạo mới | thông báo khi chưa dùng được | ẩn khi chưa dùng được |
| Gói › Quản lý gói / Khôi phục giao dịch | thông báo | ẩn (chưa bán gói) |
| Ngôn ngữ › câu phạm vi dịch | câu đã cũ | bỏ |

Giữ lại: ghi chú "chỉ xem trước" ở Studio giao diện, vì màu, mật độ và bo góc chọn ở đó chưa áp dụng cho cả app. Đây không phải nút bấm.

`test/core/no_soon_test.dart` quét ARB (vi/en/ja) và `lib/` để cụm "sẽ có ở bước sau" không quay lại.

Ảnh (chữ Nhật và liên kết hiện thành ô vuông do phông của test):

| Sáng | Tối |
|---|---|
| ![](screenshots/bang-chuyen-sang.png) | ![](screenshots/bang-chuyen-toi.png) |
| ![](screenshots/bang-chia-se-sang.png) | ![](screenshots/bang-chia-se-toi.png) |
| ![](screenshots/goi-sang.png) | ![](screenshots/goi-toi.png) |
| ![](screenshots/ngon-ngu-sang.png) | ![](screenshots/ngon-ngu-toi.png) |
