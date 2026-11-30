import 'bootstrap.dart';
import 'core/env/app_env.dart';

/// Điểm vào flavor dev: `flutter run --flavor dev -t lib/main_dev.dart`.
void main() => bootstrap(AppEnv.dev);
