# Q292: nhập sự kiện, việc và mẫu

Cài đặt → Dữ liệu → "Nhập ghi chú" nay nhập cả lịch và mẫu trong `du-lieu.json` (hoặc gói zip có tệp đó).

- Tất cả thành mục MỚI: sự kiện (lặp, ngoại lệ, cả ngày, múi giờ, địa điểm, nhắc), việc, mẫu của team.
- Liên kết với ghi chú (sự kiện, việc từ khối, tờ họp) trỏ sang ghi chú vừa nhập; ghi chú không nhập thì bỏ liên kết. Việc từ khối không bị nhân đôi.
- Người tham gia và người được giao không phải thành viên bị bỏ.
- Dữ liệu không tin cậy: tên được cắt theo giới hạn của app, luật lặp hỏng bị bỏ, múi giờ lạ về UTC, mục tên rỗng, ngày vô lý hoặc mẫu quá lớn (hơn 900 KB) bị bỏ và được đếm ở màn xem trước. Tối đa 2000 sự kiện, 2000 việc, 100 mẫu; hơn thì không nhập gì.
- Mẫu trùng tên được thêm số. Mô tả, màu, biểu tượng của mẫu trong tệp không giữ (kho mẫu chỉ tạo từ tên và nội dung).
- Hoàn tác gỡ đúng những gì lượt đó tạo.

Sửa kèm (lỗi có sẵn): bộ đọc tệp xuất bỏ mất địa điểm, người tham gia, lời nhắc của sự kiện và liên kết khối, người được giao, giờ nhắc của việc. Tệp xuất từ nay có thêm `eventNotes` (liên kết tờ họp); tệp cũ không có thì tờ họp không được nối lại.

Kiểm: test hai máy trên Emulator với Rules thật. Chọn tệp chưa thử trên máy thật.

Chuỗi chờ chủ dự án duyệt (vi/en/ja): `importAlso`, `importConfirmItems`, `importErrTooManyItems`, `importSkipItems`, `importDoneItems` (mới), `importUndone` (đổi); bỏ `importSkipOther`.

| Sáng | Tối |
|---|---|
| ![](screenshots/xem-truoc-sang.png) | ![](screenshots/xem-truoc-toi.png) |
