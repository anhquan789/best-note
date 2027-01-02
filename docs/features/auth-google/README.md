# Đăng nhập Google thật — lát 2: adapter google_sign_in, URL scheme iOS theo flavor, Android

> Nhánh: `feat/auth-google` (xếp chồng trên `feat/auth-providers`, PR #561) · Ngày: 2026-12-25 · PR: (xem PR) · Mốc R1

## Mục tiêu
Nút "Đăng nhập bằng Google" ở dev/staging dùng SDK thật rồi đổi sang credential Firebase (cổng và lỗi đã có từ lát 1). Apple vẫn "Chưa khả dụng" (lát 3).

## Cách hoạt động
- `GoogleProviderSignIn` + `GoogleSignInClient` (lớp mỏng `PluginGoogleSignInClient`): khởi tạo SDK một lần, lấy idToken, ánh xạ lỗi (hủy/ngắt → hủy im lặng; cấu hình sai → `notConfigured`; mạng; còn lại → lỗi chung).
- Khả dụng: iOS cần `iosClientId`; Android cần `serverClientId` = Web client ID, mặc định theo flavor ở `google_config.dart` (dev/staging: `86276681446-8imon7489liq54thsgmak066tlbqlj1t.apps.googleusercontent.com`, công khai; ghi đè bằng `--dart-define=GOOGLE_SERVER_CLIENT_ID`); nền tảng khác → "Chưa hỗ trợ trên thiết bị này"; thiếu → "Chưa cấu hình cho bản này". `androidClientId` (client loại Android, gắn SHA-1, nay đã có trong firebase_options) **không phải** `serverClientId`: theo README của `google_sign_in_android`, Credential Manager cần client **Web** làm `serverClientId` (hoặc `google-services.json` có client_type 3 qua plugin Gradle, dự án chưa áp). Vì vậy mã dùng Web client ID ở `google_config.dart`.
- iOS: `Info.plist` có `CFBundleURLTypes` với `$(GOOGLE_REVERSED_CLIENT_ID)`; pbxproj gán giá trị riêng cho dev, staging (đảo ngược của iosClientId), prod là giá trị giữ chỗ (chưa có project).
- Android: không cần sửa manifest (Credential Manager). Cần SHA-1 đã đăng ký (chủ dự án đã làm cho debug dev/staging; bản release/Play cần thêm SHA-1 tương ứng).
- Dữ liệu/đồng bộ: không đụng.

## Ảnh chụp (widget test 402×874)
Trạng thái Google dùng được trông như nút ở [auth-providers](../auth-providers/screenshots/login-providers-ready-light.png) (#561); ảnh dưới chỉ là trạng thái mới của lát này.

| | Sáng | Tối |
|---|---|---|
| Google chưa cấu hình (thiếu serverClientId) | ![](screenshots/login-google-notconfigured-light.png) | ![](screenshots/login-google-notconfigured-dark.png) |

## Kiểm thử
- `app/test/auth/google_provider_sign_in_test.dart` (khả dụng theo nền tảng/cấu hình, khởi tạo một lần, ánh xạ lỗi), `google_ios_config_test.dart` (scheme từng flavor khớp iosClientId), cùng bộ test lát 1.
- Đã build: `flutter build ios --flavor dev --simulator` (Info.plist thành phẩm có đúng scheme dev) và `flutter build apk --flavor dev --debug`.

## Sửa theo review
- `initialize` chỉ gọi một lần: hủy hay lỗi lúc đăng nhập không đặt lại; chỉ khi chính `initialize` lỗi mới khởi tạo lại (test).
- `ProviderCredential.email` điền từ tài khoản Google (liên kết chỉ gắn đúng tài khoản cùng email).
- Đăng xuất gọi cả `signOut` của SDK Google (`ProviderSignIn.signOut`); lỗi ở SDK không chặn đăng xuất.
- Người chỉ dùng Google xóa được tài khoản: Q199 (#579), phải vào `staging` trước PR này.
- Cần chủ dự án xác nhận: `androidClientId` của staging giống hệt của dev trong `firebase_options_*` (do FlutterFire sinh). Mã không dùng giá trị này, nhưng nếu app Android staging chưa có SHA-1 riêng thì đăng nhập Google ở staging Android sẽ lỗi cấu hình.

## Ghi chú / việc còn lại — CHỜ CHỦ DỰ ÁN thử tay
- **Chưa đăng nhập thử thật** (cần tài khoản Google thật, agent không nhập). Thử iOS: `flutter run --flavor dev -t lib/main_dev.dart` → "Đăng nhập bằng Google". Android: `flutter run --flavor dev -t lib/main_dev.dart` (không cần cờ thêm).
- `firebase_options_dev/staging.dart` đã được cập nhật từ `flutterfire configure` (chỉ thêm dòng `androidClientId`, FlutterFire đặt trong khối iOS); mã không dùng giá trị này.
- `Package.resolved` (SwiftPM) tự cập nhật theo plugin mới.
