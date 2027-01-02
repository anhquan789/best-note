import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/crash_reporter.dart';
import '../errors/error_log.dart';

/// Nhật ký lỗi cục bộ (vòng 200 mục). `bootstrap` ghi đè bằng bản nạp từ bộ nhớ máy; test dùng bản rỗng trong bộ nhớ.
final errorLogProvider = Provider<ErrorLog>((_) => ErrorLog());

/// Cổng báo lỗi chưa bắt. Bản cục bộ ghi nhật ký; Crashlytics nối sau khi có Firebase (TODO(chờ chủ dự án)).
final crashReporterProvider = Provider<CrashReporter>((ref) => LocalCrashReporter(log: ref.watch(errorLogProvider), now: DateTime.now));
