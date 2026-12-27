# Đăng nhập hỏng: bảng từng trường hợp (Q348)

> Nhánh: `test/login-provider-errors` · Ngày: 2026-12-28 · Không đăng ký hay đăng nhập tài khoản thật (toàn bộ dùng bản giả).

Test: `app/test/auth/login_failure_matrix_test.dart` (+ vài ô ở `session_expired_real_test.dart`). Mỗi ô kiểm: lời báo bằng chữ đã dịch (không lộ mã như `operation-not-allowed`), không kẹt vòng xoay, bấm lại được.

| Cách đăng nhập | Người dùng hủy | Mất mạng | Nhà cung cấp chưa bật | Email đã có ở cách khác | Tài khoản bị khóa | Lỗi lạ | Rời màn giữa chừng |
|---|---|---|---|---|---|---|---|
| Google | im lặng, ở lại màn, thử lại được | "Không có mạng…" | "chưa được cấu hình" | "đăng nhập bằng cách đó" | "Tài khoản này đã bị khóa." | "Đăng nhập chưa thành công…" | không ném lỗi, hết bận |
| Apple | như Google | như Google | như Google | như Google | như Google | như Google | như Google |
| Email + mật khẩu | (không có cửa sổ để hủy) | như Google | như Google | đăng ký trùng: "Email này đã có tài khoản. Hãy đăng nhập." | như Google | như Google | như Google |
| Đăng nhập lại (phiên hết hạn) | ở lại, không lỗi | báo lỗi | báo rõ | — | báo rõ | báo rõ | — |

## Tìm ra và sửa
- **Lời báo cũ không mất khi thử cách khác:** Google báo lỗi rồi thử email (hoặc ngược lại) làm hai ô hiện hai lời báo lệch nhau. Nay chỉ một lời báo (`loginFailureProvider`) thuộc về cách vừa thử; rời màn là xóa.
- Các ô còn lại đã đúng sẵn, giờ có test giữ.

## Ghi chú
- Google `interrupted` được coi như hủy (im lặng): chủ ý, người dùng tự ngắt cửa sổ.
- Không đổi giao diện nên không có ảnh chụp.
