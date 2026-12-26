# Q289: mục đang sửa bị máy khác xóa

| Nơi sửa | Trước | Sau |
|---|---|---|
| Sự kiện (màn sửa) | lỗi: form bị thay bằng "Không tìm thấy", mất chữ đang gõ | giữ form; Lưu báo đã bị xóa; nút "Tạo lại thành sự kiện mới" |
| Thư mục (bảng đổi tên) | lỗi: báo "đã lưu" mà không lưu gì | bảng giữ nguyên chữ, báo đã bị xóa |
| Thẻ (bảng sửa) | lỗi: báo "đã lưu" mà không lưu gì | như trên |
| Mẫu (bảng đổi tên) | lỗi: báo sai lý do "chỉ sửa được mẫu của team", mất chữ | như trên |
| Việc (bảng đặt giờ) | không lỗi: đã báo việc bị xóa, không tạo lại; không có chữ nhập | không đổi |

Không tự tạo lại mục nào: người dùng phải bấm nút. Sự kiện lặp được tạo lại theo nội dung đang có trên form, không kèm các lần đã bỏ.

Trình soạn ghi chú không nằm trong phạm vi (Q287).

Chuỗi mới chờ chủ dự án duyệt (vi/en/ja): `errItemDeletedElsewhere`, `calRecreateEvent`. Chưa thử với hai máy thật.

| | Sáng | Tối |
|---|---|---|
| Sự kiện | ![](screenshots/su-kien-sang.png) | ![](screenshots/su-kien-toi.png) |
| Thư mục | ![](screenshots/thu-muc-sang.png) | ![](screenshots/thu-muc-toi.png) |
