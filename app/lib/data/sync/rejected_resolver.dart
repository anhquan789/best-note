import 'dart:convert';

import '../errors/err_code.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;


import '../db/app_database.dart';
import '../drift/attachment_cleanup.dart';
import '../db/note_record.dart';
import '../db/outbox_op.dart';
import '../models/note_document.dart';
import 'note_merge.dart';
import 'outbox_recorder.dart';
import 'payloads.dart';

/// Một thay đổi bị máy chủ từ chối (mất quyền, ghi chú đã bị xóa...), dựng sẵn để hiển thị.
class RejectedChange {
  const RejectedChange({required this.opId, required this.title, required this.reason, required this.lines, required this.canKeepAsNote, this.isComment = false});
  final String opId, title, reason;

  /// Nội dung người dùng đã nhập (mỗi khối một dòng; việc có "☐/☑" đầu dòng; bình luận là chính lời đã viết). Rỗng với loại khác.
  final List<String> lines;

  /// Chỉ ghi chú mới có thể "giữ bản của tôi" thành ghi chú mới.
  final bool canKeepAsNote;

  /// Bình luận không có tiêu đề: màn gọi nó là "Bình luận".
  final bool isComment;
}

/// Xử lý thay đổi bị từ chối: không bao giờ tự xóa chữ người dùng đã gõ; người dùng chọn giữ thành ghi chú mới, sao chép hoặc bỏ.
/// "Bản của tôi" luôn là ghi chú cục bộ HIỆN TẠI (đã chứa mọi lần sửa, kể cả các thao tác bị chặn phía sau).
class RejectedResolver {
  RejectedResolver(this.db, {required this.recorder, required this.now, required this.newId, this.removeFiles, this.personal, this.personalRecorder});

  /// DB và hàng đợi của không gian CÁ NHÂN (Q207); [db] là không gian đang mở.
  final AppDatabase? personal;
  final OutboxRecorder? personalRecorder;
  final AppDatabase db;
  final OutboxRecorder recorder;
  final DateTime Function() now;
  final String Function() newId;

  /// Xóa tệp đính kèm cục bộ của ghi chú bị bỏ (null = không xóa tệp).
  final LocalFileRemover? removeFiles;

  Future<OutboxOp?> _op(String opId) async => (await db.outbox.byStatus(OutboxStatus.rejected)).where((o) => o.opId == opId).firstOrNull;

  Future<NoteDocument?> _noteDoc(OutboxOp op) async {
    if (op.entity != 'note') return null;
    final local = await db.notes.byId(op.entityId);
    if (local != null) return local.doc;
    try {
      final v = jsonDecode(op.payload);
      return v is Map<String, Object?> && v['blocks'] is List ? documentFromPayload(v, revision: op.baseRevision) : null;
    } catch (_) {
      return null;
    }
  }

  /// Một dòng của bản nháp: việc có ☑/☐, bảng thì các ô (tab giữa ô), còn lại là chữ.
  @visibleForTesting
  static String lineOf(DocBlock b) => b.kind == DocBlockKind.task ? '${b.done ? '☑' : '☐'} ${b.text}' : b.plainText;

  Future<RejectedChange?> load(String opId) async {
    final op = await _op(opId);
    if (op == null) return null;
    final doc = await _noteDoc(op);
    var title = doc?.title ?? '';
    var lines = [for (final b in doc?.blocks ?? const <DocBlock>[]) lineOf(b)];
    if (doc == null) {
      try {
        final v = jsonDecode(op.payload);
        final raw = v is Map ? (v['title'] ?? v['name']) : null;
        if (raw is String) title = raw;
        // Chỉ đổi màu thẻ thì thao tác không mang tên (Q376).
        if (raw is! String && op.entity == 'tag') title = (await db.tags.all()).where((t) => t.id == op.entityId).firstOrNull?.name ?? '';
        // Bình luận: lời nằm ở `set.body`; không hiện ra thì người dùng mất chữ khi bấm Bỏ.
        final set = v is Map ? v['set'] : null;
        final body = op.entity == 'comment' && set is Map ? set['body'] : null;
        if (body is String && body.trim().isNotEmpty) lines = body.split('\n');
      } catch (_) {}
    }
    return RejectedChange(
      opId: opId,
      title: title.trim(),
      reason: op.lastError ?? '',
      lines: lines,
      canKeepAsNote: doc != null,
      isComment: op.entity == 'comment',
    );
  }

  /// Văn bản thuần để dán đi nơi khác: tiêu đề rồi từng dòng. null khi thao tác không còn bị từ chối.
  Future<String?> copyText(String opId) async {
    final r = await load(opId);
    return r == null ? null : [if (r.title.isNotEmpty || r.lines.isEmpty) r.title, ...r.lines].join('\n');
  }

  /// Tạo ghi chú MỚI (id mới, revision 1, ngoài mọi thư mục) từ nội dung hiện tại, bỏ ghi chú cũ và hàng đợi của nó khỏi máy.
  /// Trả về id ghi chú mới, hoặc null nếu không áp dụng được. Nguyên tử: lỗi giữa chừng thì không đổi gì.
  Future<String?> keepAsNewNote(String opId) async {
    final op = await _op(opId);
    if (op == null) return null;
    final doc = await _noteDoc(op);
    if (doc == null) return null;
    return db.transaction(() async {
      final old = await db.notes.byId(op.entityId);
      final fresh = NoteDocument(id: newId(), title: doc.title, blocks: doc.blocks, revision: 1);
      await db.outbox.removeForEntity('note', op.entityId);
      final record = NoteRecord(doc: fresh, updatedAt: now().toUtc(), authorId: old?.authorId ?? '', colorIndex: old?.colorIndex ?? 0, icon: old?.icon ?? '', tagIds: old?.tagIds ?? const []);
      await db.notes.insert(record);
      // Chuyển đính kèm TRƯỚC khi gỡ ghi chú cũ: khóa ngoài xóa theo sẽ cuốn mất hàng đính kèm.
      await _moveAttachments(op.entityId, fresh.id);
      await db.notes.purge(op.entityId);
      await recorder.record(entity: 'note', entityId: fresh.id, kind: OutboxKind.create, payload: noteCreatePayload(record), baseRevision: 0);
      return fresh.id;
    });
  }

  /// Đính kèm đi theo ghi chú mới, tệp trên máy giữ nguyên; thao tác đang chờ của tệp được thay bằng thao tác trỏ sang [to].
  Future<void> _moveAttachments(String from, String to) async {
    await db.attachments.moveToNote(from, to);
    for (final a in await db.attachments.forNote(to)) {
      final unsent = await db.outbox.hasUnsentCreate('attachment', a.id);
      await db.outbox.removeForEntity('attachment', a.id);
      await recorder.record(entity: 'attachment', entityId: a.id, kind: unsent ? OutboxKind.create : OutboxKind.update, payload: attachmentPayload(a), baseRevision: -1);
    }
  }

  /// Không còn quyền sửa ở không gian đang mở: tạo ghi chú MỚI ở không gian cá nhân (tệp đính kèm đi theo), rồi mới gỡ bản ở đây.
  /// Hai giao dịch riêng, ghi trước gỡ sau: đứt giữa chừng thì cùng lắm thành hai bản, không mất chữ. Ghi chú đã có trên máy chủ được
  /// xếp kéo lại để vẫn đọc được bản của nhóm.
  Future<String?> keepAsPersonalNote(String opId) async {
    final home = personal, homeRecorder = personalRecorder;
    final op = await _op(opId);
    if (home == null || homeRecorder == null || op == null) return null;
    final doc = await _noteDoc(op);
    if (doc == null) return null;
    final old = await db.notes.byId(op.entityId);
    final fresh = NoteDocument(id: newId(), title: doc.title, blocks: doc.blocks, revision: 1);
    await home.transaction(() async {
      final record = NoteRecord(doc: fresh, updatedAt: now().toUtc(), authorId: old?.authorId ?? '', colorIndex: old?.colorIndex ?? 0, icon: old?.icon ?? '');
      await home.notes.insert(record);
      await home.attachments.moveToNote(op.entityId, fresh.id);
      await homeRecorder.record(entity: 'note', entityId: fresh.id, kind: OutboxKind.create, payload: noteCreatePayload(record), baseRevision: 0);
    });
    await db.transaction(() async {
      await db.outbox.removeForEntity('note', op.entityId);
      await db.notes.purge(op.entityId);
      if (op.kind != OutboxKind.create) await db.syncDeferred.add('notes', op.entityId);
    });
    return fresh.id;
  }

  /// Bỏ thay đổi: xóa mọi thao tác chờ của bản ghi (kể cả các thao tác bị chặn phía sau) và, với ghi chú, xóa bản cục bộ.
  Future<void> discard(String opId) async {
    final op = await _op(opId);
    if (op == null) throw StateError(ErrCode.notRejectedAnymore.msg);
    final files = await db.transaction(() async {
      final dropped = op.entity == 'note' ? await AttachmentCleanup(db, recorder).dropForNote(op.entityId) : const <String>[];
      await db.outbox.removeForEntity(op.entity, op.entityId);
      if (op.entity == 'note') await db.notes.purge(op.entityId);
      return dropped;
    });
    await AttachmentCleanup.removeAfterCommit(removeFiles, files);
  }
}
