import 'dart:convert';

import '../db/app_database.dart';
import '../db/note_record.dart';
import '../db/outbox_op.dart';
import '../models/note_document.dart';
import 'note_merge.dart';
import 'outbox_recorder.dart';
import 'payloads.dart';

/// Một xung đột ghi chú đã dựng sẵn để người dùng gộp: thao tác bị chặn và kết quả so khớp bản của tôi với bản máy chủ.
class NoteConflict {
  const NoteConflict(this.op, this.merge);
  final OutboxOp op;
  final MergeResult merge;
}

/// Xử lý xung đột revision của ghi chú (thao tác ở trạng thái `conflict` trong outbox).
/// "Bản của tôi" luôn là ghi chú cục bộ HIỆN TẠI (đã chứa mọi lần sửa của tôi, kể cả các thao tác bị chặn phía sau);
/// "bản máy chủ" lấy từ `remote` của thao tác (JSON kèm `revision`, xem hợp đồng `RemoteGateway`).
/// Sau khi xử lý, các bản chụp cũ của ghi chú trong hàng đợi bị bỏ và (nếu cần) chỉ còn MỘT thao tác `update` mang bản gộp, cơ sở là revision máy chủ.
class ConflictResolver {
  ConflictResolver(this.db, {required this.recorder, required this.now});
  final AppDatabase db;
  final OutboxRecorder recorder;
  final DateTime Function() now;

  Future<NoteConflict?> load(String opId) async {
    final op = (await db.outbox.byStatus(OutboxStatus.conflict)).where((o) => o.opId == opId).firstOrNull;
    if (op == null || op.entity != 'note' || op.remote == null) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(op.remote!);
    } catch (_) {
      return null;
    }
    if (decoded is! Map<String, Object?>) return null;
    final rev = decoded['revision'];
    if (rev is! int) return null;
    final theirs = documentFromPayload(decoded, revision: rev);
    final local = await db.notes.byId(op.entityId);
    final Object? mineJson = local == null ? jsonDecode(op.payload) : null;
    final mine = local?.doc ?? documentFromPayload(mineJson is Map<String, Object?> ? mineJson : const {}, revision: op.baseRevision);
    return NoteConflict(op, mergeDocuments(mine, theirs));
  }

  Future<NoteConflict> _require(String opId) async => await load(opId) ?? (throw StateError('Xung đột này không còn cần xử lý.'));

  /// Gộp theo lựa chọn của người dùng (xem [applyMerge]) rồi xếp một thao tác lưu bản gộp.
  Future<void> resolve(String opId, {Map<String, MergeChoice> choices = const {}, MergeChoice title = MergeChoice.both}) async {
    final c = await _require(opId);
    await _apply(c, applyMerge(c.merge, choices, title: title), enqueue: true);
  }

  /// Mọi chỗ trùng lấy bản của tôi (khối mới của máy chủ vẫn được giữ).
  Future<void> keepMine(String opId) async {
    final c = await _require(opId);
    final choices = {for (final s in c.merge.segments.whereType<ConflictBlock>()) s.blockId: MergeChoice.mine};
    await _apply(c, applyMerge(c.merge, choices, title: MergeChoice.mine), enqueue: true);
  }

  /// Bỏ thay đổi của tôi, dùng nguyên bản máy chủ (không gửi gì). Phần bỏ đi vẫn còn trong lịch sử phiên bản của máy chủ.
  Future<void> keepTheirs(String opId) async {
    final c = await _require(opId);
    await _apply(c, c.merge.theirsDoc, enqueue: false);
  }

  Future<void> _apply(NoteConflict c, NoteDocument merged, {required bool enqueue}) => db.transaction(() async {
        final id = c.op.entityId;
        await db.outbox.removeForEntity('note', id);
        final saved = merged.copyWith(revision: enqueue ? merged.revision + 1 : merged.revision);
        final local = await db.notes.byId(id);
        await db.notes.upsert(local?.copyWith(doc: saved, updatedAt: now().toUtc()) ?? NoteRecord(doc: saved, updatedAt: now().toUtc()));
        if (enqueue) await recorder.record(entity: 'note', entityId: id, kind: OutboxKind.update, payload: documentPayload(merged), baseRevision: merged.revision);
      });
}
