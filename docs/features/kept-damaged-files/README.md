# Bản dữ liệu hỏng được giữ lại (Q340)

Từ Q336, khi người dùng "Bắt đầu với dữ liệu trống", tệp hỏng được chuyển vào thư mục `<tên tệp>.damaged-<giờ UTC>`. Mục này cho người dùng thấy,
lấy lại phần còn đọc được và xóa các bản đó.

## Ở đâu
Cài đặt → **Dữ liệu trên máy này**. Không có bản nào thì không hiện mục.

## Làm được gì
- Danh sách bản giữ lại **của tài khoản đang mở** (ngày giờ, dung lượng), mới nhất trước.
- **Lưu phần còn đọc được**: cùng cách với màn tệp hỏng (`rescueDatabase`), vẫn chừa ghi chú đang khóa. Bản giữ lại không bị sửa.
- **Xóa bản này**: phải xác nhận, nói rõ không lấy lại được. Xóa hỏng giữa chừng thì báo, bản còn trong danh sách để thử lại.
- Bản còn đuôi `.moving` (chuyển dở) không cho xóa.

App **không tự xóa** bản nào, kể cả khi đăng xuất hay xóa tài khoản.

| Sáng | Tối |
|---|---|
| ![Danh sách](screenshots/list-light.png) | ![Danh sách](screenshots/list-dark.png) |
| ![Xác nhận xóa](screenshots/delete-light.png) | ![Xác nhận xóa](screenshots/delete-dark.png) |

## Chữ mới, chờ chủ dự án duyệt
`keptHead`, `keptInfo`, `keptDelete`, `keptDeleteTitle`, `keptDeleteText`, `keptDeleteYes`, `keptDeleteNo`, `keptDeleteFail`, `keptMoving` (vi/en/ja).

## Giới hạn
Chưa thử trên máy thật (đường dẫn, bảng chia sẻ).
