import 'dart:convert';

import '../errors/err_code.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;


import '../db/app_database.dart';
import '../drift/attachment_cleanup.dart';
import '../firebase/firestore_remote_gateway.dart' show encodeEventNoteDocId;
import '../db/note_record.dart';
import '../db/outbox_op.dart';
import '../models/note_document.dart';
import 'note_merge.dart';
import 'outbox_recorder.dart';
import 'payloads.dart';

/// Một thay đổi bị máy chủ từ chối (mất quyền, ghi chú đã bị xóa...), dựng sẵn để hiển thị.
class RejectedChange {
  const RejectedChange({required this.opId, required this.title, required this.reason, required this.lines, required this.canKeepAsNote, this.isComment = false, this.canRetry = false});
  final String opId, title, reason;

  /// Nội dung người dùng đã nhập (mỗi khối một dòng; việc có "☐/☑" đầu dòng; bình luận là chính lời đã viết). Rỗng với loại khác.
  final List<String> lines;

  /// Chỉ ghi chú mới có thể "giữ bản của tôi" thành ghi chú mới.
  final bool canKeepAsNote;

  /// Bình luận không có tiêu đề: màn gọi nó là "Bình luận".
  final bool isComment;

  /// Gửi lại có thể thành công: nguyên nhân (quyền, app cũ, lỗi bất ngờ) có thể đã hết. Đã xóa hẳn, không tìm thấy, quá lớn, đang khóa thì không.
  final bool canRetry;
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
        // Thao tác sửa chỉ mang trường đã đổi (Q376, Q388): không đổi tên thì lấy tên trên máy.
        if (raw is! String) title = await db.outbox.labelOf(opId) ?? '';
        // Bình luận: lời nằm ở `set.body`; không hiện ra thì người dùng mất chữ khi bấm Bỏ.
        final set = v is Map ? v['set'] : null;
        final body = op.entity == 'comment' && set is Map ? set['body'] : null;
        if (body is String && body.trim().isNotEmpty) lines = body.split('\n');
      } catch (_) {}
      lines = [...lines, ...await _typedLines(op)];
    }
    return RejectedChange(
      opId: opId,
      title: title.trim(),
      reason: op.lastError ?? '',
      lines: lines,
      canKeepAsNote: doc != null,
      isComment: op.entity == 'comment',
      canRetry: !_hopeless(op.lastError ?? ''),
    );
  }

  /// Những gì người dùng đã nhập cho sự kiện, việc, mẫu (Q396), gộp mọi thao tác của bản ghi vì "Bỏ" bỏ tất cả: ngày giờ, địa điểm,
  /// mô tả, chữ trong các khối. Tên đã là tiêu đề.
  Future<List<String>> _typedLines(OutboxOp op) async {
    if (op.entity != 'event' && op.entity != 'task' && op.entity != 'template') return const [];
    final queued = [for (final s in OutboxStatus.values) ...await db.outbox.byStatus(s)].where((o) => o.entity == op.entity && o.entityId == op.entityId).toList()..sort((a, b) => a.seq.compareTo(b.seq));
    final p = <String, Object?>{};
    for (final o in queued) {
      try {
        final v = jsonDecode(o.payload);
        if (v is Map<String, Object?>) p.addAll(v);
      } catch (_) {}
    }
    String? day(Object? v) => v is String && v.length >= 10 ? v.substring(0, 10) : null;
    String? time(Object? v) {
      final t = v is String ? DateTime.tryParse(v)?.toLocal() : null;
      if (t == null) return null;
      String two(int n) => '$n'.padLeft(2, '0');
      return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
    }

    String range(String? from, String? to) => from == null ? (to ?? '') : (to == null || to == from ? from : '$from – $to');
    final blocks = p['blocks'];
    return [
      if (op.entity == 'event') range(time(p['startUtc']) ?? day(p['startDate']), time(p['endUtc']) ?? day(p['endDate'])),
      if (op.entity == 'task') time(p['dueUtc']) ?? day(p['dueDate']) ?? '',
      for (final key in ['location', 'description'])
        if (p[key] case final String s) s,
      if (op.entity == 'template' && blocks is List)
        for (final b in blocks)
          if (b is Map && b['text'] is String) b['text']! as String,
    ].where((l) => l.trim().isNotEmpty).toList();
  }

  static bool _hopeless(String reason) => reason == 'note_locked' || reason.endsWith('_purged') || reason.endsWith('_not_found') || reason.endsWith('_too_large');

  /// Đưa mục về hàng đợi để gửi lại; các lần sửa sau của bản ghi đi theo sau nó như cũ.
  Future<void> retry(String opId) => db.outbox.retryRejected(opId);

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
      if (_serverKeeps(op)) await _rollBackNote(op);
      await db.outbox.removeForEntity('note', op.entityId);
      final record = NoteRecord(doc: fresh, updatedAt: now().toUtc(), authorId: old?.authorId ?? '', colorIndex: old?.colorIndex ?? 0, icon: old?.icon ?? '', tagIds: old?.tagIds ?? const [], pinned: old?.pinned ?? false);
      await db.notes.insert(record);
      // Chuyển đính kèm TRƯỚC khi gỡ ghi chú cũ: khóa ngoài xóa theo sẽ cuốn mất hàng đính kèm.
      await _moveAttachments(op.entityId, fresh.id);
      await _leaveOriginal(op);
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
      final record = NoteRecord(doc: fresh, updatedAt: now().toUtc(), authorId: old?.authorId ?? '', colorIndex: old?.colorIndex ?? 0, icon: old?.icon ?? '', pinned: old?.pinned ?? false);
      await home.notes.insert(record);
      await home.attachments.moveToNote(op.entityId, fresh.id);
      await homeRecorder.record(entity: 'note', entityId: fresh.id, kind: OutboxKind.create, payload: noteCreatePayload(record), baseRevision: 0);
    });
    await db.transaction(() async {
      if (_serverKeeps(op)) await _rollBackNote(op);
      await db.outbox.removeForEntity('note', op.entityId);
      await _leaveOriginal(op);
    });
    return fresh.id;
  }

  /// Ghi chú gốc sau khi nội dung đã được giữ riêng: máy chủ còn thì ở lại máy, không thì gỡ; bản máy chủ về ở lượt kéo sau.
  Future<void> _leaveOriginal(OutboxOp op) async {
    if (!_serverKeeps(op)) await db.notes.purge(op.entityId);
    if (op.kind != OutboxKind.create) await db.syncDeferred.add('notes', op.entityId);
  }

  /// Loại có đường kéo về → bộ sưu tập trên máy chủ.
  static const _collections = {'note': 'notes', 'event': 'events', 'task': 'tasks', 'tag': 'tags', 'template': 'templates', 'folder': 'folders', 'event_note': 'eventNotes'};

  /// Bỏ THAY ĐỔI chứ không bỏ bản của máy chủ (Q396): ghi chú, và bản máy chủ không có (tạo mới bị từ chối, không tìm thấy), thì gỡ khỏi máy;
  /// rồi nhớ đọc lại để lượt kéo sau đưa bản máy chủ (nếu có) về, kể cả khi con trỏ đã đi qua nó.
  Future<void> _backToServer(OutboxOp op) async {
    final collection = _collections[op.entity];
    if (collection == null) return;
    final id = op.entityId;
    if ((op.entity == 'note' && !_serverKeeps(op)) || op.kind == OutboxKind.create || (op.lastError?.endsWith('_not_found') ?? false)) {
      switch (op.entity) {
        case 'note':
          await db.notes.purge(id);
        case 'event':
          await db.events.delete(id);
          await db.eventNotes.deleteForEvent(id);
        case 'task':
          await db.tasks.delete(id);
        case 'tag':
          await db.tags.delete(id);
        case 'template':
          await db.templates.delete(id);
        case 'folder':
          await db.folders.delete(id);
        case 'event_note':
          final [eventId, occurrence] = id.split('|');
          await db.eventNotes.deleteLink(eventId, occurrence == 'series' ? null : DateTime.fromMillisecondsSinceEpoch(int.parse(occurrence), isUtc: true));
      }
    }
    await db.syncDeferred.add(collection, op.entity == 'event_note' ? encodeEventNoteDocId(id) : id);
  }

  /// Lần SỬA ghi chú bị từ chối mà ghi chú vẫn còn trên máy chủ (Q400): ghi chú ở lại máy.
  bool _serverKeeps(OutboxOp op) {
    final reason = op.lastError ?? '';
    return op.entity == 'note' && op.kind == OutboxKind.update && !reason.endsWith('_not_found') && !reason.endsWith('_purged');
  }

  /// Gỡ phần sửa nội dung khỏi bản ở máy, TRƯỚC khi xóa hàng đợi: tiêu đề, khối, thư mục về bản gốc của lần sửa nội dung đầu chưa đồng bộ,
  /// để lần sửa tiếp (trước khi kéo về) không gửi lại phần đã bỏ. Tệp, ghim, màu, thẻ giữ nguyên; lượt kéo sau đưa bản máy chủ về.
  /// Thao tác của bản app cũ không có bản gốc thì giữ nội dung đang có (không xóa gì của người dùng), lượt kéo sau thay.
  Future<void> _rollBackNote(OutboxOp op) async {
    final local = await db.notes.byId(op.entityId);
    if (local == null) return;
    final queued = [for (final s in OutboxStatus.values) ...await db.outbox.byStatus(s)].where((o) => o.entity == 'note' && o.entityId == op.entityId).toList()..sort((a, b) => a.seq.compareTo(b.seq));
    for (final o in queued) {
      try {
        final payload = jsonDecode(o.payload), base = o.baseDoc == null ? null : jsonDecode(o.baseDoc!);
        if (payload is! Map || !(payload.containsKey('title') || payload.containsKey('blocks') || payload.containsKey('folderId'))) continue;
        if (base is Map<String, Object?>) {
          final doc = documentFromPayload({...base, 'id': op.entityId}, revision: o.baseRevision < 0 ? local.doc.revision : o.baseRevision);
          await db.notes.upsert(local.copyWith(doc: doc));
        }
        return;
      } catch (_) {
        return; // bản gốc hỏng: như thao tác không có bản gốc
      }
    }
  }

  /// Bỏ thay đổi: xóa mọi thao tác chờ của bản ghi (kể cả các thao tác bị chặn phía sau) và, với ghi chú, xóa bản cục bộ.
  Future<void> discard(String opId) async {
    final op = await _op(opId);
    if (op == null) throw StateError(ErrCode.notRejectedAnymore.msg);
    final files = await db.transaction(() async {
      final keep = _serverKeeps(op);
      if (keep) await _rollBackNote(op);
      final dropped = op.entity == 'note' && !keep ? await AttachmentCleanup(db, recorder).dropForNote(op.entityId) : const <String>[];
      await db.outbox.removeForEntity(op.entity, op.entityId);
      await _backToServer(op);
      return dropped;
    });
    await AttachmentCleanup.removeAfterCommit(removeFiles, files);
  }
}
