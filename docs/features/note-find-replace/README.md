# Q268: thay thế trong một ghi chú (SCR-EDIT-FIND)

Màn Tìm trong ghi chú có thêm nút "Thay thế": ô "Thay bằng…", nút "Thay" (chỗ đang chọn) và "Thay tất cả".

- Chỉ hiện từ Người chỉnh sửa và khi ghi chú không khóa.
- Giữ định dạng chữ xung quanh; chữ thay vào mang định dạng của ký tự đầu tiên bị thay.
- Khi mở "Thay thế", chữ phải khớp đúng dấu: "ban" không đổi "bạn", "bàn" (hoa/thường và toàn/bán chiều vẫn bỏ qua). Chỗ tô sáng đúng bằng chỗ sẽ thay, không giới hạn 500. Màn chỉ tìm vẫn bỏ dấu như cũ.
- Rời màn thì nút "Hoàn tác" được cất.
- "Thay tất cả" là một lần sửa; "Hoàn tác" trả lại hết. Báo số chỗ đã thay.
- Sửa qua bộ điều khiển trình soạn thảo nên màn soạn bên dưới không bị xung đột.
- Ô của bảng không nằm trong phạm vi tìm nên cũng không được thay.

Chuỗi mới `findReplace*` (vi/en/ja) chờ chủ dự án duyệt.

| | Sáng | Tối |
|---|---|---|
| Mở thay thế | ![](screenshots/thay-the-sang.png) | ![](screenshots/thay-the-toi.png) |
| Sau Thay tất cả | ![](screenshots/da-thay-sang.png) | ![](screenshots/da-thay-toi.png) |
