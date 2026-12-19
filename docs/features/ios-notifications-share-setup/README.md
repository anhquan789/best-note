# Cấu hình iOS cho thông báo và chia sẻ tệp (+ kiểm tra Android)

> Nhánh: `fix/ios-notifications-share-setup` · Ngày: 2026-12-15 · PR: Q153 (ƯU TIÊN CAO) · phần "Chưa kiểm trên iOS" của `docs/features/release-boot-smoke/README.md`

## Từng dòng đã thêm
1. `app/ios/Runner/AppDelegate.swift`
   - `import UserNotifications`
   - trong `didFinishLaunchingWithOptions`: `UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate`
   Lý do: tài liệu `flutter_local_notifications` ("General setup") bắt buộc đặt delegate để thông báo hiện khi app đang mở và để chạm thông báo gọi lại về Dart (luồng mở đúng màn của Q149 dựa vào đây). `FlutterAppDelegate` đã tuân thủ giao thức này nên phép ép kiểu an toàn.
   **Không thêm** `setPluginRegistrantCallback` (chỉ cần cho hành động thông báo chạy nền, app không dùng) và không đổi `Info.plist`: quyền thông báo xin lúc chạy bằng `requestPermission` (đã có từ Q149), plugin không đòi khóa mô tả nào.
2. `app/lib/core/utils/share_origin.dart` (`shareOriginOf`) + `FileShareGateway.shareFile(..., origin)` + `NoteFileSink.share(..., {origin})`: hình chữ nhật của nút Xuất (toạ độ màn hình) đi tới `ShareParams.sharePositionOrigin`. iPad hiển thị bảng chia sẻ dạng popover neo vào nút này; thiếu thì lỗi. Hai màn Xuất (ghi chú và không gian) truyền hình chữ nhật của nút; không có thì `null` (mặc định, điện thoại không cần).
3. `app/android/app/build.gradle.kts`: `compileSdk = 37` (trước là `flutter.compileSdkVersion` = 36). Flutter báo `flutter_local_notifications` biên dịch với SDK 37 nên app không được thấp hơn.

## Kết quả kiểm tra
- **iOS**: `flutter build ios --simulator --debug --no-codesign` thành công với `AppDelegate.swift` mới (chỉ kiểm biên dịch; chưa chạy thật).
- **Android**: `./gradlew :app:processStagingDebugMainManifest` thành công; manifest gộp có `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `ScheduledNotificationReceiver` và `ScheduledNotificationBootReceiver`; cảnh báo SDK 37 biến mất sau khi đặt `compileSdk = 37`. Desugaring đã bật từ Q149.
- **Chưa build được APK đầy đủ trên máy này**: `flutter build apk --flavor staging --debug` dừng với "Failed to find target with hash string 'android-37'" vì máy chỉ cài nền tảng `android-37.0`. Đây là thiếu thành phần SDK trên máy, không phải lỗi cấu hình; cần `sdkmanager "platforms;android-37"` (hoặc tương đương) rồi build lại. CI hiện không build Android/iOS nên phần này chỉ kiểm tay.

## Kiểm tay (iPhone và iPad, bản debug hoặc TestFlight)
- [ ] iPhone: tạo sự kiện nhắc sau ~12 phút → hộp thoại quyền thông báo hiện → cấp → thông báo hiện khi app đóng; **khi app đang mở** thông báo vẫn hiện (banner); chạm vào mở đúng sự kiện.
- [ ] iPhone: Ghi chú → Xuất → Lưu hoặc chia sẻ → bảng chia sẻ hiện; lưu vào Tệp được.
- [ ] iPad: như trên; bảng chia sẻ hiện dạng popover neo ngay nút "Lưu hoặc chia sẻ", không lỗi.
- [ ] Android: build lại sau khi cài `platforms;android-37`, kiểm quyền thông báo (Android 13+) và thông báo sau khi khởi động lại máy.

## Kiểm thử Dart
`app/test/export/share_origin_test.dart`: cổng nhận đúng hình chữ nhật hoặc `null`; `shareOriginOf` trả đúng toạ độ màn hình và `null` khi không có ngữ cảnh; màn Xuất không gian truyền hình chữ nhật của nút.
