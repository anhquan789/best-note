import 'bootstrap.dart';
import 'core/env/app_env.dart';

/// Mặc định cho `flutter run` không chỉ định flavor: đọc `--dart-define=FLAVOR` (không có thì dev ở debug, prod ở release).
void main() => bootstrap(AppEnv.fromDefine());
