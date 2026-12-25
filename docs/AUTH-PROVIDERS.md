# Đăng nhập Google và Apple (mốc R1)

Thiết kế ngắn + việc chủ dự án cần làm. Trạng thái: **lát 1 xong** (cổng, lỗi có kiểu, liên kết, màn đăng nhập, Emulator); **lát 2 xong phần mã** (adapter Google thật, URL scheme iOS theo flavor, Android; chờ thử tay trên máy thật); **lát 3 xong phần mã iOS** (Apple có nonce, entitlements theo flavor; chờ thử tay) (adapter thật Apple, capability) còn chờ.

## 1. Luồng và ranh giới

```
LoginPage → AuthController.signInWith(kind) → FirebaseAuthRepository.signIn(kind)
   1) ProviderSignIn.obtain()          ← cổng nhà cung cấp: google_sign_in / sign_in_with_apple (lát 2-3), bản giả ở test
        trả ProviderCredential {idToken, accessToken?, rawNonce?, givenName?, familyName?}  (chỉ trong bộ nhớ)
   2) FirebaseAuthGateway.signInWithCredential(credential)   ← đổi sang credential Firebase (GoogleAuthProvider / OAuthProvider('apple.com'))
   3) Apple lần đầu: nếu hồ sơ chưa có tên và credential có tên → gateway.updateDisplayName(tên) (token mang tên mới)
```

- `ProviderSignIn` (`app/lib/data/auth/provider_sign_in.dart`): `kind`, `availability`, `obtain()`; lỗi chỉ ném `ProviderSignInException(ProviderFailure)`. Bản giả `FakeProviderSignIn` phát credential dạng JSON `{"sub","email","display_name"}` — đúng dạng **Firebase Auth Emulator** chấp nhận, nên cùng credential dùng được ở test và Emulator.
- `providerSignInsProvider` (`auth_providers.dart`) là nơi duy nhất gắn bản thật; mặc định `UnavailableProviderSignIn(notBuilt)`.
- Repository không giữ nhà cung cấp nào ngoài bản đồ được truyền vào: **không có đường giả âm thầm**.

## 2. Lỗi có kiểu (`AuthErrorCode`)

| Tình huống | Mã | Hiển thị |
|---|---|---|
| Người dùng đóng cửa sổ | `cancelled` | không báo gì |
| Mất mạng (nhà cung cấp hoặc Firebase) | `network` | "Không có mạng…" |
| Thiếu cấu hình (không có cổng, `availability` không sẵn sàng, SHA-1/clientId/capability thiếu, `operation-not-allowed`) | `notConfigured` | "Cách đăng nhập này chưa được cấu hình…" |
| Email đã có tài khoản bằng phương thức khác (`account-exists-with-different-credential`) hoặc credential đã thuộc uid khác (`credential-already-in-use`) | `accountExistsWithDifferentCredential` | hướng dẫn: đăng nhập bằng cách cũ trước, sẽ tự liên kết |
| Còn lại | `unknown` | "Đăng nhập chưa thành công…" |

`AuthException.message` luôn rỗng (lỗi gốc có thể chứa email).

## 3. Một uid, nhiều nhà cung cấp

Firebase giữ **một tài khoản cho mỗi email**. Khi Google/Apple trả email đã thuộc tài khoản mật khẩu:
1. Đăng nhập bị từ chối với `accountExistsWithDifferentCredential`; repository **giữ credential trong bộ nhớ** (`hasPendingLink`).
2. Người dùng đăng nhập bằng cách cũ (email/mật khẩu); ngay sau đó repository gọi `linkCredential` — từ đó Google và mật khẩu cùng một uid (lần sau Google vào đúng uid đó). Liên kết lỗi không làm hỏng đăng nhập chính.
3. Đã đăng nhập thì `ProviderLinking.linkProvider(kind)` liên kết thủ công (màn Tài khoản sẽ gọi ở lát sau). Không dùng `fetchSignInMethodsForEmail` (bị tắt khi bật bảo vệ liệt kê email).

## 4. Hành vi khi chưa cấu hình

Nút Google/Apple **luôn hiện** ở màn đăng nhập Firebase (dev/staging) nhưng khi `availability` không sẵn sàng thì vô hiệu và ghi lý do ngay trên nút: "Chưa khả dụng trong bản này" (`notBuilt`), "Chưa cấu hình cho bản này" (`notConfigured`), "Chưa hỗ trợ trên thiết bị này" (`platformUnsupported`). Prod (chưa có project) vẫn dùng phiên cục bộ như cũ.

## 5. Apple: tên một lần, email ẩn

- Apple chỉ trả `givenName/familyName` ở **lần đầu** cấp quyền. Ta ghi tên vào tên hiển thị Firebase (từ đó vào `users/{uid}` qua đường đẩy tên hiện có) **chỉ khi hồ sơ chưa có tên**; lần sau không có tên cũng không ghi đè.
- Email có thể là địa chỉ ẩn `…@privaterelay.appleid.com`. App **không ghi email thô** vào hồ sơ `users/{uid}` và không đưa vào log; email chỉ nằm trong phiên Firebase. Gửi thư thật tới relay cần cấu hình miền gửi ở Apple (chưa cần cho R1).
- Phải dùng nonce: băm SHA-256 gửi cho Apple, `rawNonce` đưa cho Firebase (lát 3).

## 6. Kiểm thử

- `app/test/auth/provider_sign_in_test.dart`: repository + cổng giả (hủy, mạng, thiếu cấu hình, liên kết, Apple tên một lần, không rò email).
- `app/test/auth/login_providers_test.dart`: nút (sẵn sàng / chưa khả dụng / đang tải / lỗi), vi/en/ja, a11y, chữ 200%, vùng chạm ≥ 44.
- `app/test/data/firebase/auth_provider_emulator_test.dart` (tag `emulator`): credential giả Google/Apple đổi được trên **Auth Emulator**, liên kết nhiều nhà cung cấp một uid, credential thuộc uid khác bị từ chối. Chạy: `firebase emulators:exec --only auth --project demo-best-note "cd app && flutter test --tags emulator test/data/firebase/auth_provider_emulator_test.dart"`. CI job `emulator` đã thêm `auth`.

## 7. Việc của CHỦ DỰ ÁN

### Google (lát 2)
**Đã có trong mã:** `GoogleProviderSignIn` (`google_sign_in` 7.x) nối ở `bootstrap.dart` khi Firebase sẵn sàng. iOS: `iosClientId` của `firebase_options_<flavor>.dart`; URL scheme đảo ngược nằm ở biến build `GOOGLE_REVERSED_CLIENT_ID` theo từng cấu hình trong pbxproj, Info.plist đọc biến đó (test `google_ios_config_test.dart` canh lệch). Android: dùng Credential Manager; `androidClientId` (client Android gắn SHA-1, FlutterFire đặt trong khối iOS của options) chỉ cần tồn tại ở phía Console, mã **không** đọc nó. Cần **client OAuth loại Web** làm `serverClientId`: đã đặt **mặc định theo flavor** ở `app/lib/data/auth/google_config.dart` (dev và staging cùng Web client ID `86276681446-8imon7489liq54thsgmak066tlbqlj1t.apps.googleusercontent.com`, lấy ở Console → Authentication → Google → Web SDK configuration; công khai, không phải bí mật; prod chưa có project nên chưa có). Không cần cờ dòng lệnh; muốn ghi đè thì `--dart-define=GOOGLE_SERVER_CLIENT_ID=<id>`. Chạy mẫu Android: `flutter run --flavor dev -t lib/main_dev.dart`. Thiếu giá trị (prod) thì nút ghi "Chưa cấu hình cho bản này". Dự án chưa áp plugin `google-services` nên không đọc `default_web_client_id` từ resource.

1. Firebase Console → Authentication → Google đã bật (có). Tải lại cấu hình **không cần**; `firebase_options_*.dart` giữ nguyên.
2. **Android:** đăng ký SHA-1 (và SHA-256) của khóa ký vào Project settings → Your apps → Android, rồi tải lại `google-services.json` (không commit). Lấy SHA-1:
   ```bash
   # khóa debug
   keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android -keypass android
   # hoặc theo Gradle (mọi variant, kể cả release)
   cd app/android && ./gradlew signingReport
   ```
   Bản phát hành qua Play cần thêm SHA-1 của **khóa ký app của Play** (Play Console → Integrity). Agent không tự đăng ký.
3. **iOS:** mỗi flavor (dev/staging) có `iosClientId` riêng trong `firebase_options_<flavor>.dart`; lát 2 sẽ thêm `CFBundleURLTypes` với **REVERSED_CLIENT_ID** tương ứng vào Info.plist theo flavor (sẽ báo Tech Lead trên PR trước khi sửa vì là tệp nhạy cảm).

### Apple (lát 3)
**Đã có trong mã:** `AppleProviderSignIn` (`sign_in_with_apple` 8.x), chỉ iOS. Mỗi lần: nonce gốc ngẫu nhiên 32 byte, gửi Apple bản SHA-256, đưa nonce gốc cho Firebase. Scope tên + email; tên được ghi vào hồ sơ (nếu chưa có), email chỉ nằm trong `ProviderCredential` trong bộ nhớ để liên kết đúng tài khoản cùng email (không lưu, không log; địa chỉ relay không khớp tài khoản nào nên không tự liên kết), `authorizationCode` chỉ để thu hồi token khi xóa tài khoản (Q199). Entitlements `com.apple.developer.applesignin` ở `ios/Runner/Runner-dev.entitlements` và `Runner-staging.entitlements`, trỏ bằng `CODE_SIGN_ENTITLEMENTS` ở các cấu hình dev/staging trong pbxproj; prod chưa có App ID nên không khai. Android/web: nút ghi "Chưa hỗ trợ trên thiết bị này".

**Ký Xcode (chủ dự án):** App ID `com.bestnote.bestNote.dev` và `.staging` (team RARE BASE, K.K., Team ID `GJ29F5RU9Z`, công khai) đã bật Sign in with Apple; pbxproj đã gán `DEVELOPMENT_TEAM` cho dev/staging với ký tự động. Trên máy thật: mở `app/ios/Runner.xcworkspace`, chọn scheme `dev` hoặc `staging`, tab Signing & Capabilities phải thấy "Sign in with Apple" và provisioning tự sinh (đăng nhập đúng Apple ID thuộc team). Simulator build không cần ký.

**Firebase Console → Authentication → Apple:** với iOS gốc (bundle ID) chỉ cần bật nhà cung cấp Apple. Services ID, Team ID, Key ID và khóa `.p8` chỉ cần cho web/Android hoặc để Firebase thu hồi token khi xóa tài khoản (R7); chủ dự án dán thẳng khóa vào Console, **không bao giờ vào repo hay chat** (test `apple_ios_config_test.dart` chặn `.p8/.p12` trong `ios/`).
- Android và web: để sau.

## 8. Xóa tài khoản và thu hồi token (Q199)
Người chỉ dùng Google/Apple xác minh lại bằng chính nhà cung cấp (`reauthenticateWithCredential`) rồi xóa. Tài khoản có Apple: bắt buộc xác minh bằng Apple để lấy `authorizationCode` mới và thu hồi token (`revokeTokenWithAuthorizationCode`) **trước** khi xóa dữ liệu; mã chỉ trong bộ nhớ, không lưu, không log. Chi tiết: `docs/features/delete-account-providers/README.md`.
