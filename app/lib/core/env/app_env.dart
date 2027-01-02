import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Môi trường build: khớp với Android `productFlavors` và iOS schemes cùng tên (dev, staging, prod).
enum Flavor { dev, staging, prod }

/// Cấu hình theo môi trường. Chưa có Firebase: khi chủ dự án gửi `firebase_options`, mỗi flavor sẽ có file riêng và
/// `AppEnv` chọn `FirebaseOptions` tương ứng (TODO(chờ chủ dự án)). Không đặt khóa bí mật ở đây.
@immutable
class AppEnv {
  const AppEnv({required this.flavor, required this.appName, required this.idSuffix, this.shareHost, this.supportEmail});

  /// Tên hiển thị dưới biểu tượng app; trùng `app_name` (Android) và `APP_DISPLAY_NAME` (iOS).
  final Flavor flavor;
  final String appName;

  /// Hậu tố mã ứng dụng (`com.bestnote.best_note` + hậu tố); prod không có hậu tố nên cài song song được ba bản.
  final String idSuffix;

  /// Tên miền của liên kết chia sẻ theo flavor. null = chưa có tên miền thật nên ẩn chia sẻ liên kết (prod không dùng địa chỉ `.example`).
  /// TODO(chờ chủ dự án): điền tên miền thật cho prod khi được cấp (Firebase Hosting/Dynamic Links).
  final String? shareHost;

  static const dev = AppEnv(flavor: Flavor.dev, appName: 'Best Note Dev', idSuffix: '.dev', shareHost: 'dev.teamnotes.example', supportEmail: 'support@teamnotes.example');
  static const staging = AppEnv(flavor: Flavor.staging, appName: 'Best Note Staging', idSuffix: '.staging', shareHost: 'staging.teamnotes.example', supportEmail: 'support@teamnotes.example');
  static const prod = AppEnv(flavor: Flavor.prod, appName: 'Best Note', idSuffix: '');

  /// Email hỗ trợ theo flavor. null = chưa có địa chỉ thật nên màn Về ứng dụng/Trợ giúp ẩn dòng email.
  /// TODO(chờ chủ dự án): điền địa chỉ thật cho prod khi được cấp; không dùng địa chỉ `.example` ở prod.
  final String? supportEmail;

  bool get isProd => flavor == Flavor.prod;

  static AppEnv of(Flavor f) => switch (f) {
        Flavor.dev => dev,
        Flavor.staging => staging,
        Flavor.prod => prod,
      };

  /// Đọc `--dart-define=FLAVOR=dev|staging|prod`. Không đặt thì: dev ở debug/profile, prod ở release (an toàn: bản phát hành không bao giờ tự rơi về dev).
  /// Giá trị lạ trong release cũng về prod; ở debug thì ném lỗi để lộ sớm.
  static AppEnv fromDefine([String raw = const String.fromEnvironment('FLAVOR')]) {
    if (raw.isEmpty) return kReleaseMode ? prod : dev;
    for (final f in Flavor.values) {
      if (f.name == raw) return of(f);
    }
    if (kReleaseMode) return prod;
    throw ArgumentError.value(raw, 'FLAVOR', 'Chỉ nhận dev, staging hoặc prod');
  }
}

/// Môi trường đang chạy. `main_<flavor>.dart` ghi đè; test dùng mặc định.
final appEnvProvider = Provider<AppEnv>((ref) => AppEnv.fromDefine());

/// Thông tin bản dựng để hiện ở "Về ứng dụng" và kèm khi báo lỗi.
@immutable
class AppInfo {
  const AppInfo({required this.version, required this.build, required this.platform});
  final String version, build, platform;

  /// "1.0.0 (1)".
  String get label => '$version ($build)';
}

/// Phiên bản và số bản dựng của app. PHẢI khớp `version:` trong pubspec.yaml (test `app_version_test.dart` canh).
/// TODO(chờ chủ dự án): đọc từ package_info_plus khi thêm phụ thuộc, bỏ hằng này.
const appVersion = '0.1.0';
const appBuild = '1';

final appInfoProvider = Provider<AppInfo>((ref) => AppInfo(version: appVersion, build: appBuild, platform: defaultTargetPlatform.name));
