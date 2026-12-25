# Đăng nhập Apple thật (iOS) — lát 3: sign_in_with_apple có nonce, entitlements theo flavor

> Nhánh: `feat/auth-apple` (xếp chồng trên #565 và #561) · Ngày: 2026-12-25 · PR: (xem PR) · Mốc R1

## Mục tiêu
Nút "Đăng nhập bằng Apple" ở dev/staging trên iOS dùng Sign in with Apple thật rồi đổi sang credential Firebase (cổng, lỗi, liên kết, tên một lần đã có từ lát 1).

## Cách hoạt động
- `AppleProviderSignIn` + `AppleSignInClient` (lớp mỏng `PluginAppleSignInClient`): nonce ngẫu nhiên mỗi lần (Apple nhận SHA-256, Firebase nhận bản gốc); tên chỉ có lần đầu được chuyển lên `ProviderCredential` (repository lát 1 ghi vào tên hiển thị nếu hồ sơ chưa có tên); email không được đọc ra khỏi plugin.
- Lỗi: hủy → im lặng; `notHandled` hoặc máy không có Sign in with Apple → "Chưa cấu hình"; mạng; còn lại lỗi chung. Nền tảng khác iOS → "Chưa hỗ trợ trên thiết bị này".
- iOS: `Runner-dev.entitlements` / `Runner-staging.entitlements` (`com.apple.developer.applesignin`), `CODE_SIGN_ENTITLEMENTS` và `DEVELOPMENT_TEAM = GJ29F5RU9Z` (Team ID công khai) cho dev/staging; prod không đổi. Hướng dẫn ký Xcode: [docs/AUTH-PROVIDERS.md](../../AUTH-PROVIDERS.md).
- Dữ liệu/đồng bộ: không đụng.

## Ảnh chụp (widget test 402×874)
| | Sáng | Tối |
|---|---|---|
| Apple chưa hỗ trợ trên nền tảng này (Android/web) | ![](screenshots/login-apple-platform-light.png) | ![](screenshots/login-apple-platform-dark.png) |

## Kiểm thử
- `app/test/auth/apple_provider_sign_in_test.dart` (nonce + băm, tên lần đầu/lần sau, ánh xạ lỗi, nền tảng), `apple_ios_config_test.dart` (entitlements từng flavor, không có khóa trong `ios/`).
- Đã build `flutter build ios --flavor staging --simulator`; binary có entitlement applesignin.

## Ghi chú / việc còn lại — CHỜ CHỦ DỰ ÁN
- **Chưa đăng nhập thử thật** (cần máy iOS thật/Apple ID; simulator có thể thử nếu đã đăng nhập iCloud). Bật Apple trong Firebase Console → Authentication → Sign-in method.
- Android/web, xóa tài khoản + thu hồi token Apple (R7) để sau; cần Services ID và khóa `.p8` (dán vào Console, không vào repo).
