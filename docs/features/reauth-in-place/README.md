# Xác minh lại tại chỗ khi chuyển quyền chủ hoặc xóa không gian

> Nhánh: `fix/reauth-in-place` · Ngày: 2026-12-25

## Mục tiêu
Máy chủ đòi "vừa đăng nhập" khi chuyển quyền chủ và hẹn xóa không gian. Trước đây app chỉ báo lỗi, người dùng phải tự đăng xuất, đăng nhập lại rồi làm lại từ đầu.

## Cách hoạt động
- Gặp `recentLoginRequired`: mở bảng xác minh ngay trên màn đang đứng, theo cách đăng nhập của tài khoản (mật khẩu, Google hoặc Apple).
- Xác minh xong: chạy lại đúng thao tác đó **một lần**. Máy chủ vẫn từ chối thì báo lỗi, không lặp.
- Sai mật khẩu: ở lại bảng, hiện lý do. Hủy: đóng bảng, giữ nguyên màn và tên không gian đã gõ, chưa đổi gì.
- Không đăng xuất. Tài khoản chỉ có Apple trên máy không có đăng nhập Apple: chỉ dẫn làm trên iPhone hoặc iPad.
- Lời lỗi cũ "hãy đăng xuất, đăng nhập lại" đã đổi (vi/en/ja).

## Ảnh chụp
![Mật khẩu (sáng)](screenshots/password-light.png)
![Mật khẩu (tối)](screenshots/password-dark.png)
![Google (sáng)](screenshots/google-light.png)
![Google (tối)](screenshots/google-dark.png)

Ô vuông ở tên thành viên là do phông chữ của môi trường test không có chữ Nhật.

## Kiểm thử
`app/test/workspace/ws_reauth_test.dart`: chạy lại đúng một lần, sai mật khẩu, hủy, Google, Apple, tài khoản không có Apple trên máy, ba ngôn ngữ ở chữ 200% giao diện tối.

## Ghi chú / việc còn lại
- Chưa thử với Firebase và Functions thật trên thiết bị (cần chủ dự án): sau `reauthenticateWithCredential`, SDK phải gửi token mới trong lần gọi lại.
