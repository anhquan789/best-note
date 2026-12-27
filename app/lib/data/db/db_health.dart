import 'app_database.dart';

/// Vì sao chưa mở được cơ sở dữ liệu trên máy (Q325). Trường hợp nào app cũng KHÔNG xóa và không ghi đè tệp.
enum DbFailure { newer, corrupt, full, other }

/// Dữ liệu do bản app mới hơn tạo ra.
class DatabaseTooNew extends StateError {
  DatabaseTooNew(int from, int to) : super('Cơ sở dữ liệu phiên bản $from mới hơn app (phiên bản $to). Hãy cập nhật app.');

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

/// Mở (và nâng cấp nếu cần) rồi soát nhanh toàn tệp: trang hỏng ở giữa chỉ lộ khi đọc tới, không soát thì thành màn trống khó hiểu.
Future<DbFailure?> checkDatabase(AppDatabase db) async {
  try {
    final rows = await db.customSelect('PRAGMA quick_check(1)').get();
    return rows.length == 1 && rows.single.data.values.first == 'ok' ? null : DbFailure.corrupt;
  } catch (e) {
    return classifyDbError(e);
  }
}
