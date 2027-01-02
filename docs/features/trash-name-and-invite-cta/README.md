# Q266: tên người xóa ở Thùng rác và nút mời sau khi tạo không gian

- Thùng rác từng ghi mã người dùng ("abc123 đã xóa"). Nay: mình (kể cả phiên cục bộ `local`) thì "Bạn", thành viên khác ghi tên, không tra được thì "Đã xóa · …". Không bao giờ hiện mã.
- Nút "Mời thành viên" sau khi tạo không gian từng mở Ghi chú. Nay mở màn mời, "Quay lại" về Ghi chú. Chưa mời được (không gian cục bộ, chưa có máy chủ) thì ẩn cả nút lẫn thẻ rủ mời (`Entry.inviteLink`).
- Dữ liệu mẫu của thùng rác dùng mã thành viên thay cho tên.

Chuỗi mới `trashDeletedAt` (vi/en/ja) chờ chủ dự án duyệt.

| Màn | Sáng | Tối |
|---|---|---|
| Thùng rác | ![](screenshots/thung-rac-sang.png) | ![](screenshots/thung-rac-toi.png) |
| Tạo xong, mời được | ![](screenshots/tao-xong-sang.png) | ![](screenshots/tao-xong-toi.png) |
| Tạo xong, chưa mời được | ![](screenshots/tao-xong-chua-moi-duoc-sang.png) | ![](screenshots/tao-xong-chua-moi-duoc-toi.png) |
