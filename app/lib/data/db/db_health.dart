import 'app_database.dart';

/// Vì sao chưa mở được cơ sở dữ liệu trên máy (Q325). Trường hợp nào app cũng KHÔNG xóa và không ghi đè tệp.
enum DbFailure { newer, corrupt, full, other }

/// Dữ liệu do bản app mới hơn tạo ra.
class DatabaseTooNew extends StateError {
  DatabaseTooNew(int from, int to) : super('database version $from is newer than app version $to');

  @override
  String toString() => 'DatabaseTooNew: $message';
}

/// Theo chữ của lỗi: lỗi từ isolate nền chỉ chắc còn giữ được phần này. 11 = tệp méo, 26 = không phải tệp SQLite, 13 = hết chỗ.
DbFailure classifyDbError(Object error) {
  final s = '$error';
  if (s.contains('DatabaseTooNew')) return DbFailure.newer;
  if (s.contains('SqliteException(11)') || s.contains('SqliteException(26)')) return DbFailure.corrupt;
  if (s.contains('SqliteException(13)')) return DbFailure.full;
  return DbFailure.other;
}

/// Máy hết chỗ: SQLite (13) hoặc ghi tệp (errno 28).
bool isDiskFull(Object error) => classifyDbError(error) == DbFailure.full || '$error'.contains('errno = 28');

/// Câu của `quick_check` không nói tệp hỏng: "ok", hoặc một dòng trái ràng buộc (vẫn đọc được, không đáng khóa cả app).
final _readable = RegExp(r'^(ok$|NULL value in |CHECK constraint failed in )');

/// Mở (và nâng cấp nếu cần) rồi soát nhanh toàn tệp: trang hỏng ở giữa chỉ lộ khi đọc tới, không soát thì thành màn trống khó hiểu.
Future<DbFailure?> checkDatabase(AppDatabase db) async {
  try {
    final rows = await db.customSelect('PRAGMA quick_check').get();
    return rows.every((r) => _readable.hasMatch('${r.data.values.first}')) ? null : DbFailure.corrupt;
  } catch (e) {
    return classifyDbError(e);
  }
}
