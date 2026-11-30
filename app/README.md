# best_note

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Flavor (dev, staging, prod)

Ba môi trường cài song song được: mã ứng dụng `com.bestnote.best_note[.dev|.staging]` (iOS `com.bestnote.bestNote[...]`), tên hiển thị `Best Note Dev`, `Best Note Staging`, `Best Note`.
Khớp `lib/core/env/app_env.dart` (`AppEnv`), Android `productFlavors` và iOS schemes `dev`, `staging`, `prod` (configuration `Debug-<flavor>`, `Release-<flavor>`, `Profile-<flavor>`).

```bash
flutter run --flavor dev -t lib/main_dev.dart
flutter run --flavor staging -t lib/main_staging.dart
flutter build apk --flavor prod -t lib/main_prod.dart
flutter build ios --flavor prod -t lib/main_prod.dart
```

`flutter run` không chỉ định flavor dùng `main.dart` (đọc `--dart-define=FLAVOR`; không đặt thì dev ở debug, prod ở release). Chưa có Firebase: khi có `firebase_options` của từng môi trường, `bootstrap()` chọn theo `AppEnv`.
