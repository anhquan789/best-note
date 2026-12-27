import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor, QueryExecutorUser, OpeningDetails;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

/// Kết quả một lần dọn: [done] false = chưa dọn được (lỗi đọc, DB hỏng đang giữ lại) nên KHÔNG xóa gì và lần mở sau thử lại.
typedef SweepResult = ({bool done, int removed});

/// Dọn một lần các tệp đính kèm mồ côi trong kho `attachments/` (Q232): ghi chú bị xóa hẳn trước #597 có thể để lại tệp mà không bản ghi nào
/// trỏ tới. Chỉ xóa tệp (không đụng thư mục con) khi TẤT CẢ đúng: đủ cũ ([minAge], tệp vừa chọn chưa kịp có bản ghi thì giữ),
/// không bản ghi nào ở bất kỳ không gian hay tài khoản nào trên máy trỏ tới (đọc mọi tệp `best_note*.sqlite`; kể cả đính kèm chờ tải lên hay lỗi,
/// vì chúng vẫn có bản ghi). So theo TÊN tệp (có mã duy nhất), không theo đường dẫn tuyệt đối vì thư mục app có thể đổi chỗ sau khi cập nhật.
/// Mọi lỗi đọc cơ sở dữ liệu → không xóa gì. Có cơ sở dữ liệu hỏng đang được giữ lại (`*.damaged-*`) → không dọn (còn cần khôi phục).
class OrphanAttachmentSweeper {
  OrphanAttachmentSweeper({required this.docsDir, required this.storeDir, DateTime Function()? now, this.minAge = const Duration(hours: 24)}) : _now = now ?? DateTime.now;
  final Directory docsDir, storeDir;
  final Duration minAge;
  final DateTime Function() _now;

  Future<SweepResult> sweep() async {
    try {
      if (!await storeDir.exists()) return (done: true, removed: 0);
      final entries = await docsDir.list().toList();
      if (entries.any((e) => e is Directory && p.basename(e.path).contains('.damaged-'))) return (done: false, removed: 0);
      final referenced = <String>{};
      for (final e in entries) {
        final name = p.basename(e.path);
        if (e is File && name.startsWith('best_note') && name.endsWith('.sqlite')) referenced.addAll(await _referencedNames(e));
      }
      final cutoff = _now().subtract(minAge);
      var removed = 0;
      await for (final e in storeDir.list(followLinks: false)) {
        if (e is! File || referenced.contains(p.basename(e.path))) continue;
        try {
          if ((await e.lastModified()).toUtc().isAfter(cutoff.toUtc())) continue;
          await e.delete();
          removed++;
        } catch (_) {} // tệp không xóa được: bỏ qua, lần sau thử lại
      }
      return (done: true, removed: removed);
    } catch (_) {
      return (done: false, removed: 0);
    }
  }

  Future<Set<String>> _referencedNames(File dbFile) async {
    final QueryExecutor db = NativeDatabase(dbFile);
    try {
      if (!await db.ensureOpen(_User())) throw StateError('không mở được');
      await db.runCustom('PRAGMA query_only = ON');
      final rows = await db.runSelect("SELECT local_path FROM note_attachments WHERE local_path <> ''", const []);
      return {for (final r in rows) p.basename('${r['local_path']}')};
    } finally {
      await db.close();
    }
  }
}

const _doneKey = 'pref.attachments.orphanSweepDone';

/// Hẹn dọn sau [delay] kể từ lúc mở app (không làm chậm khung đầu); làm xong một lần thì ghi cờ và không chạy lại, chưa xong thì lần mở sau thử lại.
void scheduleOrphanSweep(SharedPreferences prefs, Future<SweepResult> Function() run, {Duration delay = const Duration(seconds: 45)}) {
  if (prefs.getBool(_doneKey) ?? false) return;
  Timer(delay, () async {
    try {
      final r = await run();
      if (r.done) await prefs.setBool(_doneKey, true);
    } catch (_) {}
  });
}

class _User extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;
  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {}
}
