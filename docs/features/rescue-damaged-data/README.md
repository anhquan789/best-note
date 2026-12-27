# Lưu phần còn đọc được khi tệp dữ liệu hỏng (Q329)

Màn "Chưa mở được dữ liệu trên máy" (Q325), trường hợp tệp hỏng, có thêm nút "Lưu phần còn đọc được". App đọc từng ghi chú, sự kiện, việc còn đọc được của mọi không gian, đóng gói zip (Markdown, iCalendar và `du-lieu.json` cho mỗi không gian) rồi mở bảng chia sẻ. Sau đó nói rõ đã gói bao nhiêu, bao nhiêu mục không đọc được, bao nhiêu ghi chú chỉ lấy được một phần, bao nhiêu mục bị bỏ vì ghi chú đang khóa.

| | Sáng | Tối |
|---|---|---|
| Trước khi bấm | ![trước](screenshots/before-light.png) | ![trước](screenshots/before-dark.png) |
| Sau khi lưu | ![sau](screenshots/after-light.png) | ![sau](screenshots/after-dark.png) |

Ảnh dựng từ widget test với số liệu giả. Chưa thử trên máy thật.

- Tệp gốc không bị mở: app chép sang thư mục tạm, đọc bản chép (không ghi gì vào đó ngoài việc SQLite tự khôi phục nhật ký dở) rồi xóa. Cần đủ chỗ trống cho bản chép.
- Mọi ghi chú đang đặt khóa bị bỏ, kể cả khóa không ẩn xem trước, cùng các việc sinh từ chúng (tên việc là chữ trong ghi chú). Sự kiện giữ nguyên.
- Đường dẫn trong zip không chứa mã tài khoản hay mã không gian: `ca-nhan/`, `khong-gian-chung-1/`.
- Không có tệp đính kèm và bình luận (bộ xuất hiện có cũng chưa có).
- Tệp bản cũ mà hỏng tới mức không nâng cấp được thì không đọc được mục nào.
- Chưa làm: tạo tệp mới hay kéo lại từ máy chủ (chờ chủ dự án).
