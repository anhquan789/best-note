# Xóa tài khoản cho người chỉ dùng Google/Apple (Q199)

> Nhánh: `feat/delete-account-providers` · Ngày: 2026-12-25 · PR: (xem PR) · Gói: WP-R1/R7 · Màn: SCR-AUTH-DELETE-CONFIRM

## Mục tiêu
Người đăng nhập bằng Google hoặc Apple (không có mật khẩu) xóa được tài khoản: xác minh lại bằng chính nhà cung cấp; với Apple thì thu hồi token Apple bằng `authorizationCode` vừa xin (yêu cầu của Apple khi xóa tài khoản). Mã không được lưu và không ghi log.

## Cách hoạt động
- `AccountAuth.reauthMethods`: chỉ mật khẩu → ô mật khẩu (luồng cũ); có Google → nút "Xác minh bằng Google"; **có Apple → chỉ Apple** (cần mã mới để thu hồi); nhiều cách → hiện từng cách khả dụng. Máy không có đăng nhập Apple (Android): dùng cách còn lại, bỏ qua thu hồi và báo trước rằng người dùng phải tự gỡ quyền trong cài đặt Tài khoản Apple; chỉ có Apple thì báo phải xóa trên iPhone hoặc iPad.
- `reauthenticateWithProvider(kind)` → `gateway.reauthenticateWithCredential` (Firebase `reauthenticateWithCredential`). Credential của tài khoản khác → `user-mismatch` → báo sai tài khoản. Hủy → im lặng; mất mạng → báo mạng; chưa xóa gì.
- Apple: `authorizationCode` chỉ nằm trong bộ nhớ của repository tới khi dùng. `AccountDeleter.run` gọi `revokeProviderAccess()` **trước** khi rời không gian chung và xóa dữ liệu đám mây: thu hồi lỗi → `revokeFailed` ("chưa xóa gì, hãy thử lại"), dữ liệu và tài khoản còn nguyên, thử lại được. Thu hồi xong thì không thu hồi lần hai khi thử lại bước xóa. Đăng xuất xóa mã còn nhớ.
- `FirebaseAuthRepository.reauthenticate()` (màn phiên hết hạn): đăng nhập bằng Google/Apple thì đăng nhập lại bằng chính nhà cung cấp đó; mật khẩu hoặc chưa biết thì về màn đăng nhập.
- Cổng Firebase mới: `linkedProviderIds`, `reauthenticateWithCredential`, `revokeAppleToken` (`revokeTokenWithAuthorizationCode`). `ProviderCredential.authorizationCode` (adapter Apple điền ở #566).

## Ảnh chụp (widget test 402×874)
| | Sáng | Tối |
|---|---|---|
| Tài khoản Google: xác minh bằng Google | ![](screenshots/delete-google-verify-light.png) | ![](screenshots/delete-google-verify-dark.png) |
| Android, tài khoản Apple + Google | ![](screenshots/delete-android-apple-google-light.png) | ![](screenshots/delete-android-apple-google-dark.png) |
| Apple: thu hồi lỗi, chưa xóa gì | ![](screenshots/delete-apple-revoke-error-light.png) | ![](screenshots/delete-apple-revoke-error-dark.png) |

## Kiểm thử
- `app/test/auth/delete_providers_test.dart` (repository + cổng giả: cách xác minh, Google, Apple thu hồi đúng mã/đúng thứ tự, thu hồi lỗi, hủy/mạng, sai tài khoản, đăng xuất xóa mã, `reauthenticate` phiên), `delete_providers_ui_test.dart` (màn xóa: Google, Apple, lỗi thu hồi, hủy, mạng, en/ja, chữ 200%). Luồng mật khẩu giữ nguyên (test cũ `delete_account_flow_test` xanh).
- Test golden `delete_account_shared_test` đỏ sẵn trên `origin/staging` (khác biệt render theo máy), không liên quan.

## Ghi chú / việc còn lại
- **Chưa thử với tài khoản Google/Apple thật** (adapter thật nằm ở #565 và #566; #566 cần điền `authorizationCode` từ `sign_in_with_apple`).
- App bị tắt giữa chừng: lần mở sau tự xóa nốt dữ liệu đám mây; riêng tài khoản đăng nhập chỉ xóa được sau khi người dùng xác minh lại bằng Apple.
- Màn phiên hết hạn vẫn hardcode email giả (`quan@example.com`) và logo Google: chưa sửa ở PR này.
