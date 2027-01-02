# Đăng nhập Google/Apple — lát 1: cổng nhà cung cấp, lỗi có kiểu, liên kết, nút trên màn đăng nhập

> Nhánh: `feat/auth-providers` · Ngày: 2026-12-25 · PR: (xem PR) · Mốc R1 (docs/REALITY-CHECK.md)

## Mục tiêu
Chuẩn bị toàn bộ phần Dart cho đăng nhập Google/Apple thật: người dùng thấy hai nút ở màn đăng nhập Firebase, biết khi nào chưa dùng được và vì sao. **Chưa có SDK thật** (lát 2-3) nên ở bản này cả hai nút ghi "Chưa khả dụng trong bản này".

## Cách hoạt động
- Thiết kế đầy đủ, bước cho chủ dự án (SHA-1, Apple Developer): [docs/AUTH-PROVIDERS.md](../../AUTH-PROVIDERS.md).
- `ProviderSignIn` (cổng) → `ProviderCredential` → `FirebaseAuthGateway.signInWithCredential`; bản giả cho test, không có bản giả âm thầm ở release.
- Trạng thái nút: sẵn sàng · vô hiệu kèm lý do (chưa có trong bản này / chưa cấu hình / thiết bị không hỗ trợ) · đang tải (cả hai nút vô hiệu, bấm đúp chỉ gọi một lần) · lỗi (hủy: im lặng; mạng; chưa cấu hình; email đã có tài khoản khác phương thức → hướng dẫn liên kết).
- Liên kết: credential bị từ chối vì trùng email được giữ trong bộ nhớ, tự gắn vào tài khoản sau khi đăng nhập bằng cách cũ; `linkProvider` cho liên kết thủ công.
- Apple: tên (chỉ có lần đầu) ghi vào tên hiển thị nếu hồ sơ chưa có; email (kể cả relay) không ghi đi đâu.
- Dữ liệu/đồng bộ: không đụng bảng/outbox.

## Ảnh chụp (widget test 402×874; chưa simulator vì chưa có SDK thật)
| | Sáng | Tối |
|---|---|---|
| Sẵn sàng | ![](screenshots/login-providers-ready-light.png) | ![](screenshots/login-providers-ready-dark.png) |
| Chưa khả dụng | ![](screenshots/login-providers-unavailable-light.png) | ![](screenshots/login-providers-unavailable-dark.png) |
| Email đã có tài khoản khác | ![](screenshots/login-providers-link-hint-light.png) | ![](screenshots/login-providers-link-hint-dark.png) |
| Đang tải | ![](screenshots/login-providers-busy-light.png) | ![](screenshots/login-providers-busy-dark.png) |

## Kiểm thử
- `app/test/auth/provider_sign_in_test.dart`, `login_providers_test.dart`, `app/test/data/firebase/auth_provider_emulator_test.dart` (Auth Emulator, tag `emulator`, CI đã bật `auth`). Ảnh sinh bằng `login_providers_shots_test.dart` (`SHOTS_DIR=...`).
- Ca biên: hủy, mạng, thiếu cấu hình, trùng email → liên kết, credential thuộc uid khác, Apple lần sau không tên, bấm đúp, vi/en/ja, chữ 200%, a11y nhãn kèm lý do, vùng chạm ≥ 44.
- Test cũ phải đổi theo hợp đồng mới (có lý do): `operation-not-allowed` nay là `notConfigured` (trước `unknown`); `signIn(google)` khi chưa nối cổng là `notConfigured` (trước `unknown`); màn đăng nhập Firebase nay có nút Google/Apple (vô hiệu, nêu lý do) nên test "không có chữ Google" đổi thành kiểm lý do.

## Ghi chú / việc còn lại
- Lát 2: adapter `google_sign_in` + `Info.plist` URL scheme theo flavor + Android (CHỜ chủ dự án đăng ký SHA-1). Lát 3: `sign_in_with_apple`, entitlements (CHỜ Apple Developer). Không đụng `firebase_options`, Info.plist, pbxproj ở PR này.
- Màn Tài khoản gọi `linkProvider` (liên kết thủ công) chưa có giao diện.

## Sửa theo review #561 (Q197)
- Credential Google/Apple chờ liên kết (vì trùng email với tài khoản mật khẩu) chỉ được gắn vào tài khoản vừa đăng nhập khi **cùng email** (chuẩn hóa chữ thường, bỏ khoảng trắng); không biết email thì không tự gắn. Credential bị bỏ khi đăng xuất, đăng ký, đăng nhập thành công bằng nhà cung cấp khác, và sau 5 phút.
- Ghi tên hiển thị lỗi (mất mạng) không còn làm đăng nhập thất bại: phiên vẫn có, tên được nhớ qua `PendingProfileNames` để tự đẩy lại khi mở app/có mạng (Apple chỉ trả tên một lần).
- Chưa làm: dòng lý do trên nút vẫn bị mờ theo `Opacity .55` (góp ý nhỏ); sửa kèm ảnh golden ở PR sau để không trộn thay đổi giao diện vào bản sửa bảo mật.
