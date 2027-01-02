import '../../data/db/db_health.dart';
import '../../data/errors/crash_reporter.dart';
import '../../l10n/app_localizations.dart';

/// Lỗi ghi vào máy: SQLite (hết chỗ, tệp méo, chỉ đọc; lỗi từ isolate nền chỉ chắc giữ được phần chữ) hoặc tệp.
/// Kho Drift không bọc các lỗi này và màn chỉ bắt lỗi theo loại, nên chúng lọt tới vùng bảo vệ (Q356).
bool isWriteFailure(Object error) {
  final s = '$error';
  return s.contains('SqliteException') || s.contains('FileSystemException');
}

/// Câu báo cho một lần ghi hỏng: hết chỗ thì nói hết chỗ, còn lại thì mời thử lại.
String writeFailureText(AppLocalizations l, Object error) =>
    isDiskFull(error) ? l.dbFailFull : l.dbWriteFailed;

/// Việc nền tự thử lại: máy còn hết chỗ thì không báo lại mỗi lượt (Q361). [reset] khi một lượt chạy xong.
class OncePerStreak {
  var _told = false;

  /// false: lỗi hết chỗ này đã báo trong đợt hỏng hiện tại.
  bool allow(Object error) {
    if (!isDiskFull(error)) return true;
    if (_told) return false;
    return _told = true;
  }

  void reset() => _told = false;
}

/// Ghi nhật ký như thường, thêm một việc: lỗi ghi không ai bắt thì gọi [onWriteFailure] để người dùng được biết.
/// Lỗi khung giao diện không tính: đã có khối "Có lỗi xảy ra".
class AnnouncingReporter implements CrashReporter {
  AnnouncingReporter(this._inner, this.onWriteFailure);
  final CrashReporter _inner;
  final void Function(Object error) onWriteFailure;

  @override
  void record(ErrorSource source, Object error, StackTrace? stack) {
    _inner.record(source, error, stack);
    if (source == ErrorSource.flutter || !isWriteFailure(error)) return;
    try {
      onWriteFailure(error);
    } catch (_) {} // app đang đóng: hợp đồng của CrashReporter là không bao giờ ném
  }
}
