# Mất phiên ngoài ý muốn → màn "Phiên hết hạn"

> Nhánh: `fix/session-expired-route` · Ngày: 2026-12-25 · PR: Q217

## Mục tiêu
Phiên bị thu hồi ở nơi khác (đổi mật khẩu ở máy khác, thu hồi) không còn đẩy người dùng về `/welcome` và xóa cờ đã đồng ý/đã chọn không gian. Thay vào đó tới `/session-expired`, đăng nhập lại đúng tài khoản là về đúng màn đang mở.

## Cách hoạt động
- `SessionState.expired` (mới): "mất phiên ngoài ý muốn", khác "chưa đăng nhập". Cổng điều hướng: chưa đăng nhập → `/welcome`; hết phiên → `/session-expired` và **lưu đích đang mở** (`pendingLocation`).
- `AuthController` thấy `authStateChanges` ra `null`: nếu không báo trước → `SessionNotifier.loseSession` (đặt `expired`, giữ cờ đồng ý/không gian, **không** xóa trong prefs).
- **Đúng tài khoản**: nút "Tiếp tục với …" đăng nhập lại, rồi `takePending` → về màn đang mở; không phải làm lại phần mở đầu.
- **Tài khoản khác** (kể cả chọn nhầm tài khoản Google khác): `signIn(uid:)` thấy khác tài khoản vừa hết phiên → `signOut()` đầy đủ trước (xóa đích, đồng ý, không gian) rồi mới đăng nhập, nên không thấy đích/dữ liệu của tài khoản cũ.
- **Như cũ**: tự đăng xuất (`AuthController.signOut`) và xóa tài khoản (`AccountAuth.deleteAccount`, bọc `_ExpectedExitAuth`) báo trước `expectSessionLoss()` → vẫn đăng xuất hẳn, không phải "hết phiên"; xóa lỗi thì hủy báo trước.

- **App bị tắt lúc phiên đã mất**: cờ đồng ý/không gian gắn với tài khoản sở hữu (`pref.session.ownerUid`); mở lại rồi tài khoản khác đăng nhập thì cờ bị xóa, người đó phải tự đồng ý.

## Ảnh chụp
![Phiên hết hạn (sáng)](screenshots/session-expired-google-light.png)
![Phiên hết hạn (tối)](screenshots/session-expired-google-dark.png)

## Kiểm thử
- `app/test/auth/session_loss_route_test.dart`: cổng điều hướng, giữ cờ, đúng/khác tài khoản, tự đăng xuất, xóa tài khoản.
- `app/test/auth/session_expired_real_test.dart`: nút Tiếp tục về đúng đích đã lưu.

## Ghi chú / việc còn lại
- Khởi động lại app khi phiên đã mất từ trước vẫn về `/welcome` (không có phiên để so tài khoản); chỉ mất phiên **đang dùng** mới vào `/session-expired`.
