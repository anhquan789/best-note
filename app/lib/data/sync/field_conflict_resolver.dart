import 'dart:convert';

import '../db/app_database.dart';
import '../db/outbox_op.dart';
import 'outbox_recorder.dart';
import 'payloads.dart';

/// Tự gộp xung đột revision của SỰ KIỆN và VIỆC theo từng trường (SYNC-DESIGN §3.2): trường tôi đã đổi (so với bản gốc lúc tôi bắt đầu sửa,
/// lưu ở `baseDoc` của thao tác) thắng, kể cả khi máy chủ cũng đổi trường đó (bản đẩy sau thắng); trường tôi không đổi lấy theo máy chủ.
/// Gộp xong xếp MỘT thao tác `update` chỉ mang các trường tôi đổi, cơ sở là revision máy chủ, và ghi một dòng vào nhật ký đồng bộ.
///
/// Người dùng đã xóa bản ghi thì lệnh xóa thắng, không gộp trường.
///
/// Sự kiện và việc KHÔNG có màn gỡ xung đột nên không đường nào được để thao tác kẹt (Q394):
/// - không có bản gốc (thao tác cũ, hoặc lệnh tạo trùng mã với bản đã có): trường tôi gửi thắng, trường tôi không gửi theo máy chủ;
/// - máy chủ đã xóa hẳn: gửi thành lệnh sửa để bị từ chối và hiện cho người dùng, không lặng lẽ mất;
/// - không có bản máy chủ (trả false): [SyncEngine] đưa lại vào hàng đợi ở lượt sau để lấy bản mới.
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
    if (op == null || (op.entity != 'event' && op.entity != 'task')) return false;
    final remote = _map(op.remote);
    // Lệnh xóa đụng sửa đổi của máy khác nhưng người dùng đã hoàn tác (lệnh tạo lại xếp sau): không xóa nữa, giữ bản máy chủ và
    // các trường người dùng sửa SAU khi hoàn tác (Q391).
    if (op.kind == OutboxKind.delete && remote?['revision'] is int && await db.outbox.editsAfterRestore(op.entity, op.entityId) != null) {
      await db.transaction(() async {
        final edits = await db.outbox.editsAfterRestore(op.entity, op.entityId) ?? const <OutboxOp>[];
        final fields = op.entity == 'event' ? _eventFields : _taskFields;
        final mine = <String, Object?>{for (final e in edits) ...?_map(e.payload)};
        final effective = <String, Object?>{for (final f in fields) if (mine.containsKey(f) && jsonEncode(mine[f]) != jsonEncode(remote![f])) f: mine[f]};
        await db.outbox.removeForEntity(op.entity, op.entityId);
        final seen = remote!['revision']! as int, rev = effective.isEmpty ? seen : seen + 1, doc = {...remote, ...effective, 'id': op.entityId};
        if (op.entity == 'event') {
          await db.events.upsert(eventFromPayload(doc, revision: rev));
        } else {
          await db.tasks.upsert(taskFromPayload(doc, revision: rev));
        }
        if (effective.isNotEmpty) await recorder.record(entity: op.entity, entityId: op.entityId, kind: OutboxKind.update, payload: effective, baseRevision: seen, baseDoc: remote);
        await db.syncLog.add('auto_merged', op.entity, op.entityId, detail: 'restore', at: now());
      });
      return true;
    }
    // Người dùng đã xóa: lệnh xóa thắng, gửi lại trên revision máy chủ vừa thấy. Không có màn gỡ xung đột cho sự kiện và việc nên không để kẹt (Q377).
    if (await db.outbox.endsWithDelete(op.entity, op.entityId)) {
      final seen = remote?['revision'];
      if (seen is! int) return false;
      await db.transaction(() async {
        await db.outbox.removeForEntity(op.entity, op.entityId);
        await recorder.record(entity: op.entity, entityId: op.entityId, kind: OutboxKind.delete, payload: const {}, baseRevision: seen);
        await db.syncLog.add('auto_merged', op.entity, op.entityId, detail: 'delete', at: now());
      });
      return true;
    }
    // Lệnh xóa không còn là ý cuối (đã hoàn tác): bỏ nó, các thao tác sau tự đi.
    if (op.kind == OutboxKind.delete) {
      await db.transaction(() async {
        await db.outbox.markDone(op.opId);
        await db.syncLog.add('auto_merged', op.entity, op.entityId, detail: 'restore', at: now());
      });
      return true;
    }
    // Đọc hàng đợi và thay nó trong CÙNG giao dịch: lần sửa ghi xen giữa không bị bỏ theo.
    return db.transaction(() async {
      final base = _map(op.baseDoc);
      // Mọi lần sửa đang chờ của bản ghi, lần sau đè lần trước: thao tác đã thử gửi không được gộp thêm (Q370) nên lần sửa tiếp nằm ở thao tác riêng,
      // và chúng bị bỏ cả ở dưới đây. Chỉ lấy thao tác đầu là mất các lần sau.
      final queued = [for (final s in [OutboxStatus.conflict, OutboxStatus.pending]) ...await db.outbox.byStatus(s)].where((o) => o.entity == op.entity && o.entityId == op.entityId).toList()..sort((a, b) => a.seq.compareTo(b.seq));
      final mine = _map(op.payload);
      if (mine != null) {
        for (final o in queued) {
          mine.addAll(_map(o.payload) ?? const {});
        }
      }
      final rev = remote?['revision'];
      if (remote == null || mine == null || rev is! int) return false;
      final purged = remote['purged'] == true;
      final fields = op.entity == 'event' ? _eventFields : _taskFields;
      String j(Object? v) => jsonEncode(v);
      // Trường tôi đã đổi so với bản gốc (không có bản gốc: mọi trường tôi gửi); trường khác lấy của máy chủ.
      final changed = <String, Object?>{for (final f in fields) if (mine.containsKey(f) && (base == null || j(mine[f]) != j(base[f]))) f: mine[f]};
      final merged = <String, Object?>{'id': op.entityId, for (final f in fields) if (remote.containsKey(f)) f: remote[f], ...changed};
      // Máy chủ đã xóa hẳn: giữ nguyên mọi trường để mục bị từ chối còn đủ nội dung.
      final effective = <String, Object?>{for (final e in changed.entries) if (purged || j(remote[e.key]) != j(e.value)) e.key: e.value};
      await db.outbox.removeForEntity(op.entity, op.entityId);
      final newRev = effective.isEmpty ? rev : rev + 1;
      if (op.entity == 'event') {
        await db.events.upsert(eventFromPayload(merged, revision: newRev));
      } else {
        await db.tasks.upsert(taskFromPayload(merged, revision: newRev));
      }
      if (effective.isNotEmpty) await recorder.record(entity: op.entity, entityId: op.entityId, kind: OutboxKind.update, payload: effective, baseRevision: rev, baseDoc: remote);
      await db.syncLog.add('auto_merged', op.entity, op.entityId, detail: effective.keys.join(','), at: now());
      return true;
    });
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
