import 'dart:convert';

import 'package:drift/drift.dart' show BooleanExpressionOperators;

import '../errors/err_code.dart';
import '../db/app_database.dart';
import '../db/note_record.dart';
import '../db/outbox_op.dart';
import '../models/note_document.dart';
import 'note_merge.dart';
import 'three_way_merge.dart';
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
    // Máy không còn ghi chú (đã xóa hẳn) và thao tác không mang nội dung (chỉ đổi thuộc tính) thì tôi không đổi nội dung gì: lấy của máy chủ,
    // không dựng bản rỗng (gộp ba bên sẽ coi là tôi đã xóa tiêu đề, Q377).
    final mineMap = mineJson is Map<String, Object?> ? mineJson : const <String, Object?>{};
    final mine = local?.doc ?? (mineMap.containsKey('title') || mineMap.containsKey('blocks') ? documentFromPayload(mineMap, revision: op.baseRevision) : theirs);
    // Có bản gốc chung (lưu lúc sửa) thì gộp ba bên: biết ai sửa, ai xóa. Thao tác cũ không có bản gốc thì gộp hai bên như trước.
    final gathered = await _gather(op.entityId);
    final base = gathered.baseDoc == null ? _baseOf(op) : _decodeBase(gathered.baseDoc!, op.baseRevision);
    return NoteConflict(op, base == null ? mergeDocuments(mine, theirs) : mergeThreeWay(base, mine, theirs));
  }

  NoteDocument? _baseOf(OutboxOp op) {
    final raw = op.baseDoc;
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, Object?> ? documentFromPayload(decoded, revision: op.baseRevision) : null;
    } catch (_) {
      return null;
    }
  }

  /// Tự gộp khi KHÔNG còn chỗ trùng nào. Thao tác chỉ đổi thuộc tính (thẻ, màu, biểu tượng, thư mục, thùng rác) luôn tự gộp theo trường (bản đẩy sau thắng,
  /// riêng thùng rác thì "đã xóa" thắng). Thao tác có nội dung chỉ tự gộp khi có bản gốc và không có chỗ trùng (hai bên sửa khối khác nhau, một bên xóa bên kia không đụng...).
  /// Còn lại trả false: người dùng gộp ở màn xung đột. Gộp xong xếp bản gộp để gửi, ghi nhật ký đồng bộ (chỉ mã, không nội dung) và trả true.
  Future<bool> tryAutoMerge(String opId) async {
    final c = await load(opId);
    if (c == null) return false;
    // Lệnh xóa hẳn đang xếp sau (hay chính nó xung đột) thì bỏ: máy kia vừa viết chữ mà người xóa chưa thấy, giữ trong thùng rác để xóa lại được (Q377).
    final g = await _gather(c.op.entityId);
    if (g.content && (g.baseDoc == null || c.merge.conflictCount != 0)) return false;
    await resolve(opId);
    await db.syncLog.add('auto_merged', 'note', c.op.entityId, detail: [if (g.content) 'content', ...g.attrs.keys.where((k) => k != 'deletedBy')].join(','), at: now());
    return true;
  }

  static const _attrKeys = {'tagIds', 'colorIndex', 'icon', 'folderId', 'deletedAt', 'deletedBy'};

  /// Thay đổi của tôi đang chờ gửi cho một ghi chú: có sửa nội dung không, thuộc tính nào đã đổi (bản sau thắng), và bản gốc chung (chỉ của lần sửa nội dung đầu).
  Future<_Mine> _gather(String id) async {
    final ops = [for (final s in [OutboxStatus.pending, OutboxStatus.conflict]) ...await db.outbox.byStatus(s)].where((o) => o.entity == 'note' && o.entityId == id).toList()..sort((a, b) => a.seq.compareTo(b.seq));
    var content = false;
    String? base, folder;
    final attrs = <String, Object?>{};
    for (final o in ops) {
      Map<String, Object?> p = const {};
      try {
        final d = jsonDecode(o.payload);
        if (d is Map<String, Object?>) p = d;
      } catch (_) {}
      final isContent = o.kind == OutboxKind.create || p.containsKey('title') || p.containsKey('blocks');
      if (isContent) {
        // Chỉ bản gốc của lần sửa nội dung ĐẦU, kể cả khi nó không có (lần sửa gộp vào thao tác chuyển thư mục): bản gốc của lần SAU đã chứa
        // chữ của lần trước, lấy làm gốc chung thì chữ đó bị coi là máy kia đã xóa (Q370). Không có gốc thì gộp hai bên, giữ cả hai.
        if (!content) base = o.baseDoc;
        content = true;
      }
      if (p['folderId'] case final String f) folder = f;
      for (final e in p.entries) {
        if (_attrKeys.contains(e.key) && !(isContent && e.key == 'folderId')) attrs[e.key] = e.value;
      }
    }
    return _Mine(content: content, attrs: attrs, baseDoc: base, folder: folder);
  }

  Future<NoteConflict> _require(String opId) async => await load(opId) ?? (throw StateError(ErrCode.conflictNoLonger.msg));

  /// Gộp theo lựa chọn của người dùng (xem [applyMerge]) rồi xếp một thao tác lưu bản gộp.
  Future<void> resolve(String opId, {Map<String, MergeChoice> choices = const {}, MergeChoice title = MergeChoice.both}) async {
    final c = await _require(opId);
    final g = await _gather(c.op.entityId);
    await _apply(c, g.content ? applyMerge(c.merge, choices, title: title) : c.merge.theirsDoc, enqueue: true, mine: g);
  }

  /// Mọi chỗ trùng lấy bản của tôi (khối mới của máy chủ vẫn được giữ).
  Future<void> keepMine(String opId) async {
    final c = await _require(opId);
    final choices = {for (final s in c.merge.segments.whereType<ConflictBlock>()) s.blockId: MergeChoice.mine};
    await _apply(c, applyMerge(c.merge, choices, title: MergeChoice.mine), enqueue: true, mine: await _gather(c.op.entityId));
  }

  /// Bỏ thay đổi của tôi, dùng nguyên bản máy chủ (không gửi gì). Phần bỏ đi vẫn còn trong lịch sử phiên bản của máy chủ.
  Future<void> keepTheirs(String opId) async {
    final c = await _require(opId);
    await _apply(c, c.merge.theirsDoc, enqueue: false, mine: const _Mine(content: false, attrs: {}, baseDoc: null));
  }

  Future<void> _apply(NoteConflict c, NoteDocument merged, {required bool enqueue, required _Mine mine}) => db.transaction(() async {
        final id = c.op.entityId;
        final remote = _remoteMap(c.op) ?? const <String, Object?>{};
        final rev = c.merge.theirsDoc.revision;
        await db.outbox.removeForEntity('note', id);
        final local = await db.notes.byId(id);

        // Thuộc tính: mặc định theo máy chủ; trường tôi đã đổi thắng (bản đẩy sau thắng), riêng thùng rác thì "đã xóa" thắng.
        final remoteTrashed = remote['deletedAt'] is String;
        final fin = <String, Object?>{
          'tagIds': remote['tagIds'] ?? const <Object?>[],
          'colorIndex': remote['colorIndex'] ?? 0,
          'icon': remote['icon'] ?? '',
          'folderId': remote['folderId'] ?? '',
          'deletedAt': remote['deletedAt'],
          'deletedBy': remote['deletedBy'],
        };
        final attrs = {...mine.attrs};
        if (enqueue && mine.content) {
          // Nội dung tôi sửa luôn mang theo thư mục; chỉ coi là "tôi đổi thư mục" khi khác bản gốc. Không có bản gốc thì theo máy chủ.
          final base = mine.baseDoc == null ? null : _decodeBase(mine.baseDoc!, rev);
          final folder = mine.folder;
          if (folder != null && base != null && folder != base.folderId) attrs['folderId'] = folder;
        }
        if (enqueue) {
          for (final e in attrs.entries) {
            if (e.key == 'deletedBy') continue;
            if (e.key == 'deletedAt') {
              if (e.value == null) {
                if (!remoteTrashed) fin['deletedAt'] = null; // khôi phục: chỉ khi máy chủ chưa xóa (đã xóa thắng)
              } else {
                fin['deletedAt'] = e.value;
                fin['deletedBy'] = attrs['deletedBy'];
              }
            } else {
              fin[e.key] = e.value;
            }
          }
        }
        String j(Object? v) => jsonEncode(v);
        final payload = <String, Object?>{};
        if (enqueue && mine.content) payload.addAll(documentPayload(merged.copyWith(folderId: fin['folderId']! as String)));
        if (enqueue) {
          for (final k in const ['tagIds', 'colorIndex', 'icon']) {
            if (j(fin[k]) != j(remote[k] ?? (k == 'tagIds' ? const <Object?>[] : (k == 'icon' ? '' : 0)))) payload[k] = fin[k];
          }
          if (!mine.content && j(fin['folderId']) != j(remote['folderId'] ?? '')) payload['folderId'] = fin['folderId'];
          if (j(fin['deletedAt']) != j(remote['deletedAt'])) {
            payload['deletedAt'] = fin['deletedAt'];
            if (fin['deletedBy'] != null) payload['deletedBy'] = fin['deletedBy'];
          }
        }
        final send = enqueue && payload.isNotEmpty;

        // Bản cục bộ = đúng thứ máy chủ sẽ có sau khi gửi xong (revision = máy chủ, +1 nếu còn gì để gửi).
        final folderId = fin['folderId']! as String;
        final folderOk = folderId.isEmpty || await (db.select(db.folderRows)..where((t) => t.id.equals(folderId) & t.workspaceId.equals(db.workspaceId))).getSingleOrNull() != null;
        final wantTags = [for (final t in (fin['tagIds'] as List)) if (t is String) t];
        final haveTags = wantTags.isEmpty ? const <String>{} : {for (final r in await (db.select(db.tagRows)..where((t) => t.id.isIn(wantTags) & t.workspaceId.equals(db.workspaceId))).get()) r.id};
        final doc = merged.copyWith(folderId: folderOk ? folderId : '', revision: send ? rev + 1 : rev);
        final at = now().toUtc();
        final base = local ?? NoteRecord(doc: doc, updatedAt: at);
        final trashed = fin['deletedAt'] is String ? DateTime.tryParse(fin['deletedAt']! as String)?.toUtc() : null;
        await db.notes.upsert(base.copyWith(
          doc: doc,
          updatedAt: at,
          colorIndex: fin['colorIndex'] is int ? fin['colorIndex']! as int : 0,
          icon: fin['icon'] is String ? fin['icon']! as String : '',
          tagIds: [for (final t in wantTags) if (haveTags.contains(t)) t],
          deletedAt: trashed,
          deletedBy: trashed == null ? '' : '${fin['deletedBy'] ?? ''}',
          clearDeleted: trashed == null,
        ));
        // Bản máy chủ thường có thẻ, thư mục mà máy này chưa kéo (đẩy trước, kéo sau): nhớ để tải lại, không thì cùng revision nên bị bỏ qua (Q370).
        if (!folderOk || wantTags.any((t) => !haveTags.contains(t))) await db.syncDeferred.add(SyncDeferredDao.noteRefs, id);
        // Bản gốc của lần gửi sau là bản MÁY CHỦ vừa thấy (nguyên văn), để lần xung đột sau gộp ba bên đúng.
        if (send) await recorder.record(entity: 'note', entityId: id, kind: OutboxKind.update, payload: payload, baseRevision: rev, baseDoc: remote.isEmpty ? null : remote);
      });

  NoteDocument? _decodeBase(String raw, int revision) {
    try {
      final d = jsonDecode(raw);
      return d is Map<String, Object?> ? documentFromPayload(d, revision: revision) : null;
    } catch (_) {
      return null;
    }
  }

  Map<String, Object?>? _remoteMap(OutboxOp op) {
    try {
      final d = jsonDecode(op.remote ?? '');
      return d is Map<String, Object?> ? d : null;
    } catch (_) {
      return null;
    }
  }
}

/// Những gì tôi đã đổi và chưa gửi cho một ghi chú (xem [ConflictResolver._gather]).
class _Mine {
  const _Mine({required this.content, required this.attrs, required this.baseDoc, this.folder});
  final bool content;
  final Map<String, Object?> attrs;
  final String? baseDoc;

  /// Thư mục trong lần ghi cuối của tôi (thao tác nội dung nào cũng mang theo, kể cả khi tôi không chuyển).
  final String? folder;
}
