import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Băm uid để ghi dấu "đã xử lý cho tài khoản nào" mà không lưu uid thô trong tệp cài đặt (MIGRATION-DESIGN R1).
String hashUid(String uid) => sha256.convert(utf8.encode('best-note-local-migration|$uid')).toString();

/// [declined]: người dùng chọn "Không đưa" (DB `local` vẫn nguyên; chỉ hỏi lại khi có bản ghi mới).
/// [paused]: lượt đưa dừng giữa chừng vì hạn mức/hàng đợi gửi đầy; hỏi lại (tiếp tục) lần sau, không nhân đôi.
enum LocalMigrationState { inProgress, done, declined, paused }

/// Dấu xử lý của DB `local` (một dấu duy nhất cho cả máy): đã đưa cho tài khoản nào, đang dở hay xong, và "dáng" của `local` lúc đó
/// (số bản ghi + mốc sửa mới nhất) để biết sau này có bản ghi MỚI hay không.
class LocalMigrationMark {
  const LocalMigrationMark({required this.uidHash, required this.state, required this.sourceCount, required this.sourceNewestMs, required this.doneAtMs});
  final String uidHash;
  final LocalMigrationState state;
  final int sourceCount, sourceNewestMs;
  final int? doneAtMs;

  Map<String, Object?> toJson() => {'uid': uidHash, 'state': state.name, 'count': sourceCount, 'newest': sourceNewestMs, 'doneAt': doneAtMs};

  static LocalMigrationMark? fromJson(Object? j) {
    if (j is! Map) return null;
    final state = LocalMigrationState.values.where((s) => s.name == j['state']).firstOrNull;
    final uid = j['uid'], count = j['count'], newest = j['newest'], doneAt = j['doneAt'];
    if (state == null || uid is! String || count is! int || newest is! int || (doneAt != null && doneAt is! int)) return null;
    return LocalMigrationMark(uidHash: uid, state: state, sourceCount: count, sourceNewestMs: newest, doneAtMs: doneAt as int?);
  }
}

/// Nơi lưu dấu xử lý (tách ra để test không chạm đĩa).
abstract interface class LocalMigrationStore {
  Future<LocalMigrationMark?> read();
  Future<void> write(LocalMigrationMark mark);

  /// Sổ các bản ghi do lượt đưa tạo ra, dạng `entity:id` (để hoàn tác 7 ngày chỉ gỡ đúng những bản ghi đó).
  Future<List<String>> readLedger();
  Future<void> writeLedger(List<String> entries);
}

class InMemoryLocalMigrationStore implements LocalMigrationStore {
  LocalMigrationMark? _mark;
  @override
  Future<LocalMigrationMark?> read() async => _mark;
  @override
  Future<void> write(LocalMigrationMark mark) async => _mark = mark;
  List<String> _ledger = const [];
  @override
  Future<List<String>> readLedger() async => _ledger;
  @override
  Future<void> writeLedger(List<String> entries) async => _ledger = List.of(entries);
}

/// Lưu trong SharedPreferences; dữ liệu hỏng coi như chưa có dấu.
class PrefsLocalMigrationStore implements LocalMigrationStore {
  PrefsLocalMigrationStore(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'local_migration_mark';

  @override
  Future<LocalMigrationMark?> read() async {
    final s = _prefs.getString(_key);
    if (s == null) return null;
    try {
      return LocalMigrationMark.fromJson(jsonDecode(s));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(LocalMigrationMark mark) => _prefs.setString(_key, jsonEncode(mark.toJson()));

  static const _ledgerKey = 'local_migration_ledger';

  @override
  Future<List<String>> readLedger() async {
    final s = _prefs.getString(_ledgerKey);
    if (s == null) return const [];
    try {
      final j = jsonDecode(s);
      return j is List ? [for (final e in j) if (e is String) e] : const [];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> writeLedger(List<String> entries) => _prefs.setString(_ledgerKey, jsonEncode(entries));
}
