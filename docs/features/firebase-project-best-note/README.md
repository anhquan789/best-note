# App nối project Firebase mới `best-note-cfce7`

> Nhánh: `feat/firebase-project-best-note` · Ngày: 2026-12-24 · Không đổi giao diện

## Thay đổi
- `app/lib/firebase_options_dev.dart`, `firebase_options_staging.dart`: do `flutterfire configure` sinh cho project `best-note-cfce7` (số `86276681446`), chủ dự án chạy; chỉ chứa **giá trị công khai** (appId, khóa API phía máy khách, client ID iOS). Khóa API phía máy khách không phải bí mật nhưng nên bị hạn chế theo bundle id/package trong Google Cloud Console (việc của chủ dự án). Không có `google-services.json`/`GoogleService-Info.plist` trong kho.
- Chỉ sao chép hai tệp này; mọi thay đổi khác do flutterfire sửa (gradle, pbxproj, `app/firebase.json`) KHÔNG đưa vào.
- `firebase_init.dart`: chú thích theo project mới. `firebase_init_test.dart`: kiểm project, số project khớp appId, không còn dấu vết project cũ, bundle id đúng flavor (iOS), khóa API đúng dạng công khai.
- Android chưa có `androidClientId`: Google Sign-In trên Android cần SHA-1 đăng ký ở Console (chủ dự án làm sau). Ứng dụng hiện chưa dùng Google Sign-In nên `Info.plist` chưa có client ID cần sửa (đã kiểm: không còn tham chiếu project cũ trong `ios/` và `android/`).

## Ảnh chụp (màn không đổi)
![](screenshots/notes-list-light-golden.png)

## Kiểm thử
`test/data/firebase/firebase_init_test.dart` (8 ca); toàn bộ test và Emulator chạy như CI.
