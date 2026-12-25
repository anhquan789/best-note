# Đăng xuất, giờ đồng bộ và thẻ hồ sơ dùng dữ liệu thật

> Nhánh: `feat/real-account-status` · Ngày: 2026-12-25 · Q204, issue #569

## Mục tiêu
Hộp đăng xuất, giờ đồng bộ ở Cài đặt và thẻ hồ sơ nói đúng tình trạng thật của tài khoản, không còn dữ liệu mẫu.

## Cách hoạt động
**Đăng xuất**
- Đếm và liệt kê thao tác chưa lên máy chủ của **mọi** không gian (chờ gửi, xung đột, bị từ chối).
- "Đồng bộ rồi đăng xuất" chạy lượt đồng bộ thật. Chỉ đăng xuất khi chạy được, không lỗi và không còn thao tác nào; ngược lại báo chưa xong và vẫn đăng nhập.
- Muốn thoát khi còn thao tác phải tích xác nhận; thao tác ở lại trên máy và gửi khi đăng nhập lại.
- Đăng xuất gọi đăng xuất **thật** của tài khoản (trước đây chỉ đặt lại phiên giao diện nên mở lại app là đăng nhập lại). **Không xóa dữ liệu máy.**
- Phiên chỉ trên máy và đồng bộ đang tắt có chữ riêng, không có nút đồng bộ.

**Giờ đồng bộ** (Cài đặt): lần đồng bộ xong gần nhất, được nhớ theo tài khoản qua lần mở app sau; chưa từng, đang tắt, ngoại tuyến, chỉ trên máy có chữ riêng.

**Thẻ hồ sơ:** tên ở hồ sơ; không có thì tên hiển thị của tài khoản; không có nữa thì phần trước `@` của email.

## Ảnh chụp
![Còn thay đổi chưa gửi (sáng)](screenshots/logout-unsent-light.png)
![Còn thay đổi chưa gửi (tối)](screenshots/logout-unsent-dark.png)

## Kiểm thử
- `app/test/settings/logout_sheet_test.dart` (bộ điều phối đồng bộ thật trên kho trong bộ nhớ, gồm một không gian chung).
- `app/test/settings/profile_card_real_test.dart`.

## Chưa kiểm
- Trên máy thật với tài khoản thật; chế độ máy bay.
- Chủ dự án chưa chọn có xóa dữ liệu máy khi đăng xuất hay không.
