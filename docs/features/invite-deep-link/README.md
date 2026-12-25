# Liên kết mời dạng scheme riêng của app (Q194, phần còn lại của A4)

## Đã làm
- **Liên kết**: `<scheme>://join/<mã>`. Scheme = mã định danh app ở **một** hằng (`appLinkIdentifier = com.bestnote.best-note`, `lib/core/env/app_link.dart`; không dùng tên thương hiệu) + hậu tố flavor: prod `com.bestnote.best-note`, dev `….dev`, staging `….staging`. Bản dev không nhận liên kết của bản prod và ngược lại.
- **Mở liên kết** (`appLinkBootProvider`, chỉ release): khi app đang chạy (luồng liên kết) và khi app đóng (liên kết đã mở app, xử lý đúng một lần lúc khởi động) → `/join/<mã>`, tức màn **xem trước**, không tự tham gia (app khác có thể đăng ký cùng scheme). Chưa đăng nhập thì màn đó tự hiện "cần đăng nhập" và nhớ đích để quay lại đúng lời mời sau khi đăng nhập (đã có sẵn). Mã sai, hết hạn, đã thu hồi: màn `/join` đã báo rõ.
- **Liên kết lạ bị bỏ** (`routeForAppLink`): sai scheme/host, thừa hay thiếu đoạn đường dẫn, mã ngoài bộ ký tự `[A-Za-z0-9][A-Za-z0-9._-]{3,127}`, có userinfo hoặc cổng. Query/fragment bị bỏ.
- **Nhật ký**: không ghi liên kết hay mã; đường dẫn `/join/…` vẫn bị che bởi `redactRoute`.
- **Trang mời** (cloud): ngoài mã để nhập tay còn có dòng liên kết, nút **Sao chép liên kết** và **Gửi liên kết** (bảng chia sẻ). Lời nhắn đi kèm không nêu tên không gian. Dán liên kết vào ô nhập mã vẫn ra mã (`inviteCodeFrom`).
- vi/en/ja.

## Cấu hình cho chủ dự án (đã làm trong mã, cần biết khi build)
- **Android**: `AndroidManifest.xml` có `intent-filter` VIEW/BROWSABLE với `android:scheme="${appLinkScheme}"`, host `join`; `build.gradle.kts` đặt `manifestPlaceholders["appLinkScheme"]` cho từng flavor. Không cần khóa hay tên miền.
- **iOS**: `Info.plist` có `CFBundleURLTypes` thứ hai với `$(APP_LINK_SCHEME)`; `project.pbxproj` đặt `APP_LINK_SCHEME = "com.bestnote.best-note"`. **Dự án iOS hiện chỉ có MỘT mã gói (`com.bestnote.bestNote`) cho cả ba flavor**, nên cả bản dev lẫn prod build từ iOS đều đăng ký scheme của prod. Khi tách iOS theo flavor (mỗi flavor một cấu hình build), đặt `APP_LINK_SCHEME` riêng cho từng cấu hình theo bảng trên; nếu không thì bản dev trên iOS (đặt `FLAVOR=dev`) sẽ không nhận được liên kết (Dart chỉ nhận scheme của flavor mình).
- Test `test/core/app_link_test.dart` kiểm hằng Dart khớp cấu hình Android/iOS.

## Chưa làm / giới hạn
- Chưa thử trên máy thật hay Simulator: mở liên kết từ Zalo/LINE/Ghi chú. Zalo/LINE có thể không biến `<scheme>://` thành liên kết bấm được (nhiều ứng dụng chat chỉ nhận `https://`); đó là lý do vẫn giữ mã nhập tay, và khi có tên miền thật sẽ chuyển sang liên kết web (App Links/Universal Links).
- Chưa có liên kết web `https://` (chưa có tên miền).

## Kiểm tra
`test/core/app_link_test.dart`, `test/data/providers/app_link_boot_test.dart` (đang chạy, app đóng, chưa đăng nhập, liên kết lạ/flavor khác, cổng hỏng), `test/workspace/invite_deep_link_ui_test.dart` (trang mời).

## Ảnh
`screenshots/invite_link_light.png`, `invite_link_dark.png` (golden dung sai từ widget test, chưa chụp trên Simulator).
