# Q286: nhập thẳng gói zip

Cài đặt → Dữ liệu → "Nhập ghi chú" nhận thêm tệp `.zip` do app xuất (tiếp nối Q283, xem `docs/features/import-notes`).

- Gói có `du-lieu.json`: đọc tệp đó (đủ màu, biểu tượng, thẻ). Không có: đọc các tệp `.md`; `thung-rac/` không nhập và được nêu trong xem trước. Tệp khác bỏ qua.
- Nhận cả zip do app xuất (không nén) lẫn zip được nén lại bằng deflate.
- Gói do người dùng nén lại cả thư mục (có một thư mục bọc ngoài, có tệp phụ `__MACOSX/`, `._*` của macOS) đọc như gói gốc.
- Đọc trong bộ nhớ, không ghi gì ra đĩa. Tên có `..` hoặc đường dẫn tuyệt đối bị bỏ qua.
- Chặn zip bom: tệp chọn tối đa 5 MB, giải nén tối đa 20 MB (đếm byte thật, không tin kích thước khai trong tệp), tối đa 2000 mục và 500 ghi chú.
- Zip hỏng, có mật khẩu hoặc không có gì đọc được: báo rõ, không tạo gì.

Giới hạn: không đọc zip64 hay kiểu nén khác (báo tệp hỏng); gói xuất lớn hơn 5 MB vẫn phải giải nén trước. Chọn tệp chưa thử trên máy thật.

Chuỗi chờ chủ dự án duyệt: `importErrEncrypted` (mới), `importLead`, `importErrType`, `importErrTooLarge` (đã đổi), vi/en/ja.

| Sáng | Tối |
|---|---|
| ![](screenshots/xem-truoc-sang.png) | ![](screenshots/xem-truoc-toi.png) |
