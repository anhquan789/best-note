# Spike R4: trình soạn cộng tác (Q196)

Mã thử nghiệm, **không merge**, không đụng `app/`. Kết quả và khuyến nghị: `docs/R4-SPIKE-REPORT.md` (PR `docs/r4-spike-report`).

| Thư mục | Nội dung |
|---|---|
| `dart/` | Bộ so hội tụ, "máy" `yjs_dart`, OT tối giản (`lib/ot.dart`), đo cỡ, ca tái hiện lỗi |
| `dart_ycrdt/` | "Máy" `y_crdt` (cần tải thư viện gốc lúc build) |
| `js/` | Yjs JavaScript làm mốc đối chiếu (cũng là lõi phương án WebView), trang soạn Quill |
| `embed/` | Phương án 4: Yjs trong QuickJS nhúng (`flutter_js`), giữ `TextField` Flutter |
| `ime/` | Mô phỏng gõ có vùng `composing` khi chữ từ xa đến |
| `tool/size.sh` | Đo cỡ APK release |

## Chạy (Node 22, Flutter 3.47.9)
```bash
cd js && npm install && node bench.js && node repro.js
npx esbuild webview/editor.js --bundle --minify --format=iife --outfile=webview/editor.bundle.js
node webview_sim.mjs   # mô phỏng IME và độ trễ cầu nối trong Chromium (cần playwright)
cd ../dart && dart pub get && dart test && dart run bin/converge.dart 200 && dart run bin/ot_converge.dart 200 && dart run bin/ot_bench.dart
cd ../dart_ycrdt && dart pub get && dart test && dart run bin/converge.dart 200 && dart run bin/bench.dart
cd ../ime && flutter pub get && flutter test
cd ../js && npx esbuild embed.js --bundle --minify --format=iife --platform=browser --outfile=../embed/assets/yjs_embed.js
cd ../embed && flutter pub get && LIBQUICKJSC_TEST_PATH=$HOME/.pub-cache/hosted/pub.dev/flutter_js-0.8.7/linux/shared/libquickjs_c_bridge_plugin.so flutter test
cd .. && ANDROID_HOME=<sdk> tool/size.sh <thư-mục-trống-ngoài-repo>
```
`js/` phải `npm install` trước vì các bộ so trong Dart gọi `js/peer.js`.

## Chạy tay trên máy thật
- Ô soạn Flutter (phương án 1 và 3): `cd ime && flutter create --platforms=android,ios . && flutter run`.
- Trang WebView (phương án 2): chạy `tool/size.sh <dir>` rồi `cd <dir>/webview && flutter run`.
- Phương án 4: `cd <dir>/embed && flutter run` (Android; iOS cần `flutter create --platforms=ios .`); màn hình phải hiện nội dung khối vừa tạo.
Kịch bản gõ ở `docs/R4-SPIKE-REPORT.md`.
