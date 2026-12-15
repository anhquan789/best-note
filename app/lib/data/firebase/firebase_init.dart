import 'package:firebase_core/firebase_core.dart';

import '../../core/env/app_env.dart';
import '../../firebase_options_dev.dart' as dev;
import '../../firebase_options_staging.dart' as staging;

/// Cấu hình Firebase theo flavor. `dev` và `staging` cùng project `teamnotes-dev` (asia-east1) nhưng khác ứng dụng.
/// `prod` chưa có project riêng: trả null để app chạy ngoại tuyến, không bao giờ dùng nhầm cấu hình của dev.
FirebaseOptions? firebaseOptionsFor(Flavor flavor) => switch (flavor) {
      Flavor.dev => dev.DefaultFirebaseOptions.currentPlatform,
      Flavor.staging => staging.DefaultFirebaseOptions.currentPlatform,
      Flavor.prod => null,
    };

typedef FirebaseInitializer = Future<Object?> Function(FirebaseOptions options);

Future<Object?> _defaultInitializer(FirebaseOptions options) => Firebase.initializeApp(options: options); // coverage:ignore-line — gọi SDK thật, chỉ chạy được khi có plugin Firebase; hành vi quanh nó đã được test qua `initializer`.

/// Khởi tạo Firebase cho [env]. Trả true khi thành công; false khi flavor chưa có cấu hình hoặc khởi tạo lỗi.
/// Lỗi không làm sập app (offline-first): báo qua [onError] rồi chạy tiếp ở chế độ cục bộ.
Future<bool> initFirebase(
  AppEnv env, {
  FirebaseInitializer initializer = _defaultInitializer,
  void Function(Object error, StackTrace stack)? onError,
}) async {
  final options = firebaseOptionsFor(env.flavor);
  if (options == null) return false;
  try {
    await initializer(options);
    return true;
  } catch (e, s) {
    onError?.call(e, s);
    return false;
  }
}
