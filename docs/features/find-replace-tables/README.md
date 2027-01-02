# Q271: tìm và thay thế trong ô bảng

Trước đây màn Tìm trong ghi chú bỏ qua ô bảng nên báo "Không có" dù chữ nằm trong bảng.

- Tìm cả ô bảng, theo thứ tự đọc (khối trước, ô theo hàng rồi cột).
- Bảng hiện đúng hàng cột, chỗ khớp được tô; nút Trước/Sau cuộn tới đúng ô. Bảng rộng cuộn ngang.
- "Thay" và "Thay tất cả" đổi được chữ trong ô; một lần "Hoàn tác" trả lại cả khối chữ và bảng.
- Khi thay vẫn phải khớp đúng dấu.
- Chỗ đang chọn dùng chữ tối trên nền hổ phách (token `onAccent`), đọc được ở cả hai chế độ; ô "hôm nay" ở danh sách lịch cũng dùng token này.

Không thêm chuỗi mới.

| Sáng | Tối |
|---|---|
| ![](screenshots/bang-sang.png) | ![](screenshots/bang-toi.png) |
