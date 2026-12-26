# Đang soạn mà ghi chú bị đưa vào thùng rác (Q287)

Trước đây, máy khác đưa ghi chú vào thùng rác trong lúc bạn đang soạn thì trình soạn vẫn lưu tiếp vào bản ở thùng rác, không báo gì; hết hạn là mất chữ.

## Nay

- Kho không ghi vào ghi chú đang ở thùng rác.
- Trình soạn hiện dải báo, **Khôi phục** và **Đóng**. Chữ đang gõ vẫn ở trên màn hình; khôi phục xong thì lưu và đồng bộ như thường.
- Nếu trong lúc đó người khác đã sửa nội dung, khôi phục sẽ báo xung đột để bạn chọn bản giữ lại.
- Người chỉ xem thấy dải báo nhưng không có nút Khôi phục.
- Bị xóa hẳn: nút **Giữ thành ghi chú mới** tạo ghi chú mới từ chữ đang có.
- Mở thẳng một ghi chú ở thùng rác (qua liên kết) cũng hiện dải báo.
- Đóng khi còn chữ chưa lưu thì hỏi lại như trường hợp lưu lỗi.

## Ảnh

| | Sáng | Tối |
|---|---|---|
| Ở thùng rác | ![](screenshots/thung-rac-sang.png) | ![](screenshots/thung-rac-toi.png) |
| Đã xóa hẳn | ![](screenshots/xoa-han-sang.png) | ![](screenshots/xoa-han-toi.png) |

## Giới hạn

- Ghi chú mới tạo từ bản đã xóa hẳn chỉ mang tiêu đề và nội dung; thư mục, thẻ, đính kèm, bình luận không đi theo.
- Chưa thử tay trên máy thật; hai máy được kiểm bằng Emulator.
