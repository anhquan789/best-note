# Khóa ứng dụng thật ở bản release (LOGIC-FIRST L1)

> Nhánh: `feat/release-app-lock` · Ngày: 2026-12-15 · PR: LOGIC-FIRST **L1** (`docs/tickets/LOGIC-FIRST.md`), R0 của `docs/REALITY-CHECK.md`

## Rà soát R0 (kết quả quét)
- `grep UnimplementedError app/lib`: **không còn chỗ nào** (đã gỡ ở Q145).
- Việc không cần máy chủ và đã làm thật ở các PR trước: ba repository đăng nhập/không gian/chia sẻ cục bộ (Q145), chọn tệp/ảnh (Q146), nhắc hẹn cục bộ (Q149), xuất/chia sẻ tệp (Q150), smoke test release (Q151), phiên cục bộ và hồ sơ (Q152), cấu hình iOS/Android (Q153).
- **Còn `null` ở release trước PR này: `appLockServiceProvider`** (khóa ứng dụng, chỉ cần `local_auth`, không cần máy chủ) → PR này làm thật.
- Còn `null` ở release **và cần máy chủ** nên giữ cổng "Chưa khả dụng" rõ ràng (không ném lỗi, không dùng bản giả): bình luận, hộp thông báo, hiện diện, phiên bản, gói/thanh toán, cờ từ xa/crash, báo cáo lỗi, thiết bị, Lịch Google, liên kết chia sẻ, mời. Thuộc R1–R6.
- Chưa làm (cần chủ dự án cho phép theo ticket): widget màn hình chính, ghi âm giọng nói (mã native), mã hóa DB (SQLCipher).

## Thay đổi
- `DeviceAuthenticator` (cổng tới `local_auth`: `isSupported`, `authenticate(reason)`) + `PluginDeviceAuthenticator` (lớp mỏng, `coverage:ignore-file`, **không** đặt `biometricOnly` nên mật mã/PIN của thiết bị vẫn dùng được, tránh khóa chết) + `FakeDeviceAuthenticator` cho test.
- `LocalAuthAppLockService`: thiết bị không hỗ trợ → `unavailable` (không hiện hộp thoại); đúng → `success`; sai → `failed`; mã lỗi plugin → `outcomeOfCode` (hủy/hết giờ → `cancelled`; chưa có mật mã/sinh trắc học → `unavailable`; còn lại, kể cả mã mới, → `failed`); lỗi bất ngờ → `failed`. **Chỉ `success` mở khóa.** Lý do hiện trong hộp thoại lấy từ ARB theo ngôn ngữ đang chọn (`authReasonText`).
- `appLockServiceProvider`: release dùng bản thật; debug/test giữ bản giả.
- Native: `MainActivity` đổi sang `FlutterFragmentActivity` (bắt buộc của `local_auth` trên Android; quyền `USE_BIOMETRIC` do plugin tự khai báo, đã thấy trong manifest gộp); `Info.plist` thêm `NSFaceIDUsageDescription` (song ngữ vi/en trong một chuỗi; chưa dùng `InfoPlist.strings` theo ngôn ngữ).

## Đã kiểm
- Test mới `app/test/security/local_auth_app_lock_service_test.dart` (ánh xạ mọi mã lỗi, không bao giờ `success` khi lỗi, provider release/debug, bật khóa chạy được qua cổng giả).
- Test liên quan (`settings`, `security`, `release`) và toàn bộ `flutter test` qua; manifest gộp Android có `USE_BIOMETRIC` (`processStagingDebugMainManifest`).

## Chưa kiểm
- Chưa chạy trên thiết bị thật: hộp thoại Face ID/vân tay/PIN, khóa khi vào nền, và bản dựng APK/IPA đầy đủ (máy thiếu `android-37`, xem Q153).
- Kiểm tay: bật Khóa ứng dụng ở Cài đặt › Bảo mật → hệ điều hành hỏi xác thực → vào nền quá thời gian chờ rồi mở lại phải bị khóa → mở được bằng Face ID/vân tay/PIN; thiết bị chưa đặt mật mã thì công tắc báo không khả dụng, không tự khóa.

## Ảnh chụp
Widget test 402×874 (chưa simulator): màn Khóa ứng dụng ở release (công tắc dùng được).

| Sáng | Tối |
|---|---|
| ![](screenshots/app-lock-release-light.png) | ![](screenshots/app-lock-release-dark.png) |
