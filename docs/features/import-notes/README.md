# Q283: nhập ghi chú

Cài đặt → Dữ liệu → "Nhập ghi chú" (người chỉnh sửa trở lên): chọn tệp → xem trước → nhập → có thể Hoàn tác.

- Nhận `.md`/`.markdown` (một ghi chú) và `du-lieu.json` hoặc cả gói zip app xuất (Q286, xem `docs/features/import-zip`).
- Luôn tạo ghi chú mới, không ghi đè. Màu, biểu tượng, thẻ đi theo (thẻ trùng tên thì dùng thẻ đang có). Tệp JSON xuất từ nay có thêm biểu tượng.
- Xem trước nêu phần không nhập: thùng rác, ghi chú khóa, ghi chú hơn 900 KB, khối hỏng, hình ảnh, Sự kiện, việc, mẫu được nhập từ Q292 (xem `docs/features/import-calendar`). Thư mục được giữ từ Q290 (xem `docs/features/import-folders`).
- Tệp hỏng, sai loại, hơn 5 MB hoặc hơn 500 ghi chú: báo rõ, không tạo gì.
- Nội dung tệp không được tin: id trong tệp bị bỏ (không ghi đè ghi chú có sẵn), biểu tượng và màu lạ về mặc định, tên thẻ cắt còn 24 ký tự.
- Tệp hơn 200 KB được đọc ở luồng khác.
- Hoàn tác đưa đúng những ghi chú vừa nhập vào thùng rác và gỡ thẻ do lượt đó tạo.

Chuỗi mới chờ chủ dự án duyệt: `import*`, `settingsCatItemImport*` (vi/en/ja). Chọn tệp chưa thử trên máy thật.

| Sáng | Tối |
|---|---|
| ![](screenshots/xem-truoc-sang.png) | ![](screenshots/xem-truoc-toi.png) |
