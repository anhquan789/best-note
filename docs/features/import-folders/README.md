# Q290: nhập giữ thư mục

Cài đặt → Dữ liệu → "Nhập ghi chú": nhập từ `du-lieu.json` (hoặc gói zip có tệp đó) đưa ghi chú về đúng thư mục theo tên.

- Trùng tên (không phân biệt hoa thường) thì dùng thư mục đang có; chưa có thì tạo cùng màu. Chỉ tạo thư mục có ghi chú được nhập.
- Tên trong tệp được làm sạch: cắt khoảng trắng, tối đa 40 ký tự, tên rỗng thì ghi chú không vào thư mục; màu lạ về mặc định.
- Xem trước nói rõ sẽ tạo mấy thư mục.
- Hoàn tác gỡ thư mục do lượt đó tạo, trừ khi đã có ghi chú khác trong đó (kể cả đang ở thùng rác). Ghi chú vừa nhập nằm trong thùng rác sẽ không còn thư mục khi khôi phục.
- Tệp Markdown (và zip không có `du-lieu.json`) không mang thông tin thư mục.

Kiểm: test hai máy trên Emulator (`test/data/sync/emulator_import_test.dart`). Chọn tệp chưa thử trên máy thật.

Chuỗi chờ chủ dự án duyệt: `importNewFolders` (vi/en/ja); bỏ `importSkipFolders`.

| Sáng | Tối |
|---|---|
| ![](screenshots/xem-truoc-sang.png) | ![](screenshots/xem-truoc-toi.png) |
