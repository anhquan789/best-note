# Đăng nhập Email/Password bằng Firebase Auth (LOGIC-FIRST L2 = Q148)

> ⚠ **Ảnh lỗi thời** — màn đăng nhập hiện tại có Google/Apple thật trong một khối duy nhất: xem `docs/features/auth-providers/screenshots/login-providers-ready-*.png` và `docs/features/login-cleanup/`. Ảnh dưới đây chỉ giữ để tham khảo lịch sử.

> Nhánh: `feat/auth-firebase-email` · Ngày: 2026-12-15 · PR: LOGIC-FIRST **L2**, Q148 (R1 của `docs/REALITY-CHECK.md`) · Gói: R1

## Thay đổi
- **Cổng** `FirebaseAuthGateway` (`app/lib/data/firebase/`): người dùng, đăng ký/đăng nhập/đăng xuất/thư đặt lại mật khẩu, luồng thay đổi. Bản thật `PluginFirebaseAuthGateway` (`firebase_auth`, lớp mỏng, `coverage:ignore-file`, chỉ chuyển **mã** lỗi, bỏ thông báo gốc vì có thể chứa email); bản giả `FakeFirebaseAuthGateway`.
- `FirebaseAuthRepository` cài `AuthRepository` + `EmailPasswordAuth` (interface mới): chuẩn hóa email (cắt khoảng trắng, chữ thường); phiên do SDK lưu và có ngay khi mở lại app; `authStateChanges` chỉ phát khi ĐỔI; phiên bị hủy từ xa → phát null; `reauthenticate` → `sessionExpired` (đưa về màn đăng nhập); Google/Apple → lỗi rõ ràng (làm lát sau).
- **Ánh xạ lỗi** (`authCodeOfFirebase`) sang `AuthErrorCode` mới (`invalidEmail, wrongCredentials, emailInUse, weakPassword, tooManyRequests, accountDisabled` + có sẵn `network, sessionExpired, unknown`); ARB vi/en/ja. Sai mật khẩu và email chưa đăng ký **cùng** `wrongCredentials`, và thư đặt lại mật khẩu cho email lạ vẫn báo "đã gửi" — không lộ email nào đã đăng ký.
- **Chọn repository**: `firebaseReadyProvider` (bootstrap gán bằng kết quả `initFirebase`; prod và khi khởi tạo lỗi là false) → có Firebase thì `FirebaseAuthRepository` (dev/staging, cả debug lẫn release); không thì như cũ (release: phiên cục bộ; debug/test: bản giả).
- **Màn đăng nhập** (`EmailAuthForm`): ô email, mật khẩu (che chữ), nút Đăng nhập/Tạo tài khoản, chuyển chế độ, "Quên mật khẩu?" (cần email hợp lệ, xác nhận chung chung); kiểm tra tại chỗ (email đúng dạng, mật khẩu ≥ 6); chống bấm đúp; không còn nút Google/Apple/"Dùng trên máy này" khi dùng Firebase. Màn Tài khoản ghi "Đăng nhập bằng email".
- **Hệ quả hạ tầng**: `currentUserIdProvider` lấy `uid` khi đã đăng nhập (trước là `'local'`); `soleUserModeProvider` (phiên cục bộ hoặc Firebase): người dùng duy nhất của máy là Chủ sở hữu dữ liệu trên máy, có thành viên của chính mình; chưa có `members/{uid}` thật (R3).
- **Quyền riêng tư**: không lưu mật khẩu; `AuthException.message` luôn rỗng; test quét mã nguồn lớp Firebase không có `print/debugPrint/log/analytics/crashReporter`.

## Đã kiểm
- `app/test/auth/firebase_auth_repository_test.dart` (luồng, ánh xạ từng mã lỗi, không rò email/mật khẩu), `firebase_auth_providers_test.dart` (chọn repository, vai trò, uid, AuthController), `login_email_form_test.dart` (form, kiểm tra, lỗi, đăng ký, quên mật khẩu, bấm đúp, en/ja, 200% sáng/tối), `test/release/firebase_auth_boot_test.dart` (cả app: đăng ký → đồng ý → tạo không gian → /notes; mở lại app giữ phiên; đăng xuất về màn chào). Toàn bộ `flutter test` qua.

## Chưa kiểm / CHỜ CHỦ DỰ ÁN
- **Chưa gọi Firebase Auth thật** và chưa dùng Auth Emulator (app chưa có công tắc nối Emulator). **Bước thử tay của chủ dự án** (dev/staging, máy thật hoặc Simulator, có mạng): chạy `flutter run --flavor staging -t lib/main_staging.dart` → Bắt đầu → "Chưa có tài khoản? Đăng ký" → email thật + mật khẩu ≥ 6 ký tự → vào app → tắt hẳn rồi mở lại (phải vẫn đăng nhập) → Cài đặt › Tài khoản → Đăng xuất → đăng nhập lại; thử sai mật khẩu và "Quên mật khẩu?" (kiểm hộp thư; thư có thể rơi vào Spam). Việc này tạo tài khoản thật trên `teamnotes-dev` nên agent không làm.
- Email/Password phải đang bật trên Console (ticket nói đã bật). Mẫu thư đặt lại mật khẩu mặc định của Firebase.
- Google/Apple chưa làm. Vai trò vẫn là Chủ sở hữu cục bộ; chưa đọc `users/{uid}` (hồ sơ vẫn lưu cục bộ).
- **Ghi nhận:** DB cục bộ chưa tách theo người dùng: hai tài khoản đăng nhập trên cùng một máy thấy chung dữ liệu cục bộ (cần chốt trong `SYNC-DESIGN.md`, L3a). Prod chưa có project nên vẫn dùng phiên cục bộ.
- Ảnh là widget test 402×874 (chưa simulator).

## Ảnh chụp
| | Sáng | Tối |
|---|---|---|
| Form đăng nhập | ![](screenshots/login-email-light.png) | ![](screenshots/login-email-dark.png) |
| Sai mật khẩu | ![](screenshots/login-error-light.png) | ![](screenshots/login-error-dark.png) |
