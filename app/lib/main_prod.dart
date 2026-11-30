import 'bootstrap.dart';
import 'core/env/app_env.dart';

/// Điểm vào flavor prod: `flutter run --flavor prod -t lib/main_prod.dart`.
void main() => bootstrap(AppEnv.prod);
