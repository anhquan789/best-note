import 'dart:convert';

import '../db/app_database.dart';
import '../db/outbox_op.dart';
import 'outbox_recorder.dart';
import 'payloads.dart';

/// Tự gộp xung đột revision của SỰ KIỆN và VIỆC theo từng trường (SYNC-DESIGN §3.2): trường tôi đã đổi (so với bản gốc lúc tôi bắt đầu sửa,
/// lưu ở `baseDoc` của thao tác) thắng, kể cả khi máy chủ cũng đổi trường đó (bản đẩy sau thắng); trường tôi không đổi lấy theo máy chủ.
/// Gộp xong xếp MỘT thao tác `update` chỉ mang các trường tôi đổi, cơ sở là revision máy chủ, và ghi một dòng vào nhật ký đồng bộ.
///
/// Không có bản gốc (thao tác cũ) hoặc không có bản máy chủ thì KHÔNG tự gộp (trả false): người dùng/bản sau quyết, không mất dữ liệu.
class FieldConflictResolver {
  FieldConflictResolver(this.db, {required this.recorder, required this.now});
  final AppDatabase db;
  final OutboxRecorder recorder;
  final DateTime Function() now;

  /// Trường được gộp theo từng loại (khớp `eventPayload`/`taskPayload`); `id` không bao giờ đổi.
  static const _eventFields = ['title', 'colorIndex', 'noteId', 'allDay', 'startDate', 'endDate', 'startUtc', 'endUtc', 'tz', 'rrule', 'exdates', 'location', 'attendees', 'reminders'];
  static const _taskFields = ['title', 'done', 'dueDate', 'dueUtc', 'tz', 'assigneeId', 'noteId', 'blockId', 'remindMinutes'];

  Future<bool> tryAutoMerge(String opId) async {
    final op = (await db.outbox.byStatus(OutboxStatus.conflict)).where((o) => o.opId == opId).firstOrNull;
    if (op == null || (op.entity != 'event' && op.entity != 'task') || op.kind != OutboxKind.update) return false;
    if (await db.outbox.hasDelete(op.entity, op.entityId)) return false; // như ghi chú: không tự bỏ lệnh xóa (Q377)
    final remote = _map(op.remote), base = _map(op.baseDoc), mine = _map(op.payload);
    final rev = remote?['revision'];
    if (remote == null || base == null || mine == null || rev is! int) return false;
    final fields = op.entity == 'event' ? _eventFields : _taskFields;
    String j(Object? v) => jsonEncode(v);
    // Trường tôi đã đổi so với bản gốc; trường khác lấy của máy chủ.
    final changed = <String, Object?>{for (final f in fields) if (mine.containsKey(f) && j(mine[f]) != j(base[f])) f: mine[f]};
    final merged = <String, Object?>{'id': op.entityId, for (final f in fields) if (remote.containsKey(f)) f: remote[f], ...changed};
    final effective = <String, Object?>{for (final e in changed.entries) if (j(remote[e.key]) != j(e.value)) e.key: e.value};
    await db.transaction(() async {
      await db.outbox.removeForEntity(op.entity, op.entityId);
      final newRev = effective.isEmpty ? rev : rev + 1;
      if (op.entity == 'event') {
        await db.events.upsert(eventFromPayload(merged, revision: newRev));
      } else {
        await db.tasks.upsert(taskFromPayload(merged, revision: newRev));
      }
      if (effective.isNotEmpty) await recorder.record(entity: op.entity, entityId: op.entityId, kind: OutboxKind.update, payload: effective, baseRevision: rev, baseDoc: remote);
      await db.syncLog.add('auto_merged', op.entity, op.entityId, detail: effective.keys.join(','), at: now());
    });
    return true;
  }

  Map<String, Object?>? _map(String? raw) {
    if (raw == null) return null;
    try {
      final d = jsonDecode(raw);
      return d is Map<String, Object?> ? d : null;
    } catch (_) {
      return null;
    }
  }
}
