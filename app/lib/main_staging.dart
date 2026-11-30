import 'bootstrap.dart';
import 'core/env/app_env.dart';

/// Điểm vào flavor staging: `flutter run --flavor staging -t lib/main_staging.dart`.
void main() => bootstrap(AppEnv.staging);
