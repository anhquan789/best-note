import 'error_log.dart';

export 'error_log.dart' show ErrorSource;

/// Cổng báo lỗi chưa bắt. Bản cục bộ ghi nhật ký; bản Crashlytics (có lọc như `buildCrashReport`) nối sau khi có Firebase.
abstract class CrashReporter {
  /// Ghi một lỗi chưa bắt. Không bao giờ ném.
  void record(ErrorSource source, Object error, StackTrace? stack);
}

/// Ghi vào [ErrorLog] cục bộ: chỉ nguồn, loại lỗi, giờ và màn; thông điệp lỗi và ngăn xếp bị bỏ ngay tại đây.
class LocalCrashReporter implements CrashReporter {
  LocalCrashReporter({required this.log, required this.now, this.currentScreen, this.onChanged});
  final ErrorLog log;
  final DateTime Function() now;
  final String Function()? currentScreen;

  /// Gọi sau mỗi lần ghi (để lưu nhật ký).
  final void Function(ErrorLog log)? onChanged;

  @override
  void record(ErrorSource source, Object error, StackTrace? stack) {
    try {
      var screen = '?';
      try {
        screen = screenOf(currentScreen?.call() ?? '?');
        if (currentScreen == null) screen = '?';
      } catch (_) {
        screen = '?';
      }
      final type = error.runtimeType.toString().replaceAll(RegExp(r'[^\w<>?, ]'), '');
      log.add(ErrorLogEntry(source: source, type: type.length > 80 ? type.substring(0, 80) : type, atUtc: now().toUtc(), screen: screen));
      onChanged?.call(log);
    } catch (_) {
      // Báo lỗi không được tự gây lỗi.
    }
  }
}
