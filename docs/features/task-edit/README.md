# Q295: sửa, dời ngày và xóa việc

Bấm vào tên việc (lịch ngày, tuần, tháng, ghi chú ngày) mở bảng sửa: tên, ngày, giờ, nhắc; nút Xóa ghim ở đáy cùng nút Lưu.

- Xóa xong có "Hoàn tác". Việc được tạo lại với mã mới vì máy chủ không cho ghi đè bản ghi đã xóa.
- Chỉ trường bạn đổi mới được ghi, nên thay đổi từ máy khác lúc bảng đang mở không bị đè.
- Việc sinh từ khối trong ghi chú: tên sửa ở ghi chú (có nút "Mở ghi chú"); xóa việc không xóa khối.
- Lời nhắc của việc đã xóa biến mất theo danh sách việc.
- Việc đã bị xóa ở máy khác: báo rõ, giữ chữ, có "Tạo lại thành việc mới".
- Người chỉ xem không mở được bảng sửa.

Người được giao không đổi ở đây (giao việc vẫn làm trong ghi chú). Màn "Việc từ cuộc họp" cập nhật theo danh sách nhưng không mở bảng này.

Kiểm: test xóa hai máy trên Emulator. Chưa thử lời nhắc và bảng chọn ngày trên máy thật.

Chuỗi mới chờ chủ dự án duyệt (vi/en/ja): `dayEditTaskTitle`, `dayTaskName`, `dayTaskDate`, `daySaveTask`, `dayDeleteTask`, `dayTaskDeleted`, `dayTaskFromNote`, `dayOpenNote`, `dayRecreateTask`.

| Sáng | Tối |
|---|---|
| ![](screenshots/sua-viec-sang.png) | ![](screenshots/sua-viec-toi.png) |
