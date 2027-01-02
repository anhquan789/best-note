# Cấu hình Firebase theo flavor

> Nhánh: `feat/firebase-config` · Ngày: 2026-12-15 · PR: (xem PR của nhánh)

## Mục tiêu
Nối app với Firebase thật cho `dev` và `staging` (cùng project `teamnotes-dev`, Firestore ở `asia-east1`/Đài Loan). Đây là bước nền; chưa có đăng nhập hay đồng bộ.

## Cách hoạt động
- `app/lib/firebase_options_dev.dart` và `firebase_options_staging.dart` do `flutterfire configure` sinh. Cùng project, khác ứng dụng Android/iOS (`com.bestnote.best_note.dev|staging`, `com.bestnote.bestNote.dev|staging`). Khóa trong đó là cấu hình phía client công khai, không phải khóa bí mật; bảo mật nằm ở `firebase/firestore.rules`.
- `app/lib/data/firebase/firebase_init.dart`: `firebaseOptionsFor(flavor)` và `initFirebase(env)`. `prod` trả null (chưa có project prod, không dùng nhầm cấu hình dev). Khởi tạo lỗi thì báo qua `CrashReporter` rồi app vẫn chạy ngoại tuyến.
- `bootstrap.dart` gọi `initFirebase` trước khi dựng giao diện. Thêm `firebase_core`, `firebase_auth` vào `pubspec.yaml`.
- Cố ý không dùng `google-services.json`/`GoogleService-Info.plist` và không sửa `project.pbxproj`/Gradle: Dart truyền options trực tiếp nên không cần, và flavor `prod` chưa có file nên plugin `google-services` sẽ làm hỏng build prod.
- Gói Firebase: Spark (miễn phí). Cloud Functions cần Blaze, chưa bật.
- Authentication đã bật Email/Password và Google trên Console; app chưa dùng.

## Ảnh chụp
iOS Simulator, flavor `staging`, khởi động bình thường sau khi khởi tạo Firebase (giao diện không đổi).

![Staging iOS (sáng)](screenshots/staging-ios-light.jpg)
![Staging iOS (tối)](screenshots/staging-ios-dark.jpg)

## Kiểm thử
- `app/test/data/firebase/firebase_init_test.dart`: dev/staging cùng project khác appId, prod null, không khởi tạo khi thiếu cấu hình, trả đúng options, lỗi không làm sập.
- Kiểm tay trên iOS Simulator: `staging` khởi tạo thành công, `Firebase.app()` đúng project `teamnotes-dev` và appId staging (kiểm bằng log tạm, đã gỡ). Nhật ký iOS vẫn có cảnh báo `I-COR000012 Could not locate GoogleService-Info.plist` do cố ý không dùng file này; không ảnh hưởng.

## Ghi chú / việc còn lại
- Chưa kiểm: Android, flavor `dev` trên iOS, bản release.
- Việc tiếp theo: đăng nhập thật (Email/Google), kho dữ liệu Firestore và đồng bộ outbox, triển khai rules; project prod; nâng Blaze khi cần Functions.
