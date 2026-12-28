import 'dart:convert';

import '../db/outbox_op.dart';
import '../sync/remote_gateway.dart';
import 'doc_store.dart';
import '../local/local_workspace_store.dart' show localWorkspaceId;

const _personalPrefix = 'p_';

/// Mã không gian cá nhân của một người: cố định theo `uid` (SYNC-DESIGN §2.3, phương án B) nên mỗi người chỉ có đúng một.
String personalWorkspaceId(String uid) => '$_personalPrefix$uid';

/// Id của không gian cá nhân **trên máy chủ** (`p_<uid>`). Dùng khi duyệt danh sách không gian đã đăng ký.
bool isPersonalCloudId(String id) => id.startsWith(_personalPrefix);

/// Không gian cá nhân: bản trên máy (chưa đăng nhập) hoặc bản cá nhân trên máy chủ. Chuỗi rỗng không tính.
bool isPersonalWorkspaceId(String id) => id == localWorkspaceId || isPersonalCloudId(id);

/// Độ dài tên không gian tối đa mà Rules cho phép, tính theo đơn vị UTF-16 (khớp `personalWorkspace.nameMaxLength`/`nameLengthUnit` trong `firebase/permissions.json`).
const personalWorkspaceNameMax = 80;

/// Cắt [s] còn tối đa [max] đơn vị UTF-16 (cùng cách đếm của `size()` trong Rules), không để lại nửa cặp thay thế ở cuối.
String truncateUtf16(String s, int max) {
  if (s.length <= max) return s;
  var end = max;
  final last = s.codeUnitAt(end - 1);
  if (last >= 0xD800 && last <= 0xDBFF) end--; // đơn vị cao của cặp thay thế bị cắt đôi
  return s.substring(0, end);
}

/// Cổng đẩy thao tác lên Firestore (không gian cá nhân `workspaces/p_<uid>`), nói chuyện qua [DocStore].
///
/// Lát 1 mới hỗ trợ **thư mục** (`folder`, và thứ tự `folders/order`): thực thể không revision, người ghi sau thắng, nên `set(merge)`
/// tự idempotent. Thực thể khác trả [PushRejected] (kèm lý do) cho tới khi lát của chúng tới; cổng chưa được nối vào app
/// (`remoteGatewayProvider` vẫn là cổng "chưa kết nối"), nên chưa thao tác thật nào bị từ chối.
///
/// Lý do của [PushRejected] là mã kỹ thuật (`unsupported_entity:<tên>`, `permission_denied`, `bad_payload:<mã>`), không phải chữ hiện cho người dùng.
///
/// Chưa có giao dịch/so sánh-và-đặt: xóa thư mục tăng `revision` của ghi chú bằng đọc-rồi-ghi (an toàn cho một người một máy);
/// lát 3 thay bằng giao dịch cùng CAS của ghi chú.
class FirestoreRemoteGateway implements RemoteGateway {
  FirestoreRemoteGateway({required this.store, required this.uid, this.isSyncExcluded, this.workspaceIdOverride});
  final DocStore store;
  final String uid;

  /// Hỏi "bản ghi này có bị loại khỏi đồng bộ không" (ghi chú đang khóa, SYNC-DESIGN §4): nếu có, thao tác được coi như đã áp dụng
  /// (để hàng đợi không kẹt) nhưng KHÔNG BAO GIỜ ghi gì lên máy chủ. Cờ cục bộ do lát cài đặt đồng bộ (lát 8) cung cấp.
  final bool Function(String entity, String id)? isSyncExcluded;

  /// Không gian đồng bộ: mặc định không gian cá nhân `p_<uid>`; không gian chung (R3) truyền mã riêng.
  final String? workspaceIdOverride;
  String get workspaceId => workspaceIdOverride ?? personalWorkspaceId(uid);
  String get _base => 'workspaces/$workspaceId';

  /// Tạo không gian cá nhân + thành viên chủ sở hữu trong một lần ghi; đã có thì không làm gì. Trả true nếu vừa tạo.
  /// Cần Rules của phương án B (lát 2): trước đó Rules hiện hành từ chối ([DocPermissionDenied]).
  Future<bool> ensurePersonalWorkspace(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError.value(name, 'name', 'empty workspace name');
    final shown = truncateUtf16(clean, personalWorkspaceNameMax);
    try {
      if (await store.get(_base) != null) return false;
      await store.commit([
        DocWrite.set(_base, {'name': shown, 'ownerUid': uid, 'plan': 'free', 'kind': 'personal', 'createdAt': serverTimestamp}, merge: false),
        DocWrite.set('$_base/members/$uid', {'role': 'owner', 'joinedAt': serverTimestamp}, merge: false),
      ]);
      return true;
    } on DocUnavailable {
      throw const RemoteUnavailable();
    }
  }

  @override
  Future<PushResult> push(OutboxOp op) async {
    try {
      switch ((op.entity, op.entityId)) {
        case ('folder', _):
          return await _folder(op);
        case ('folders', 'order'):
          return await _folderOrder(op);
        case ('note', _):
          return await _note(op);
        case ('comment', _):
          return await _comment(op);
        case ('event', _):
          return await _event(op);
        case ('task', _):
          return await _task(op);
        case ('tag', _):
          return await _tag(op);
        case ('template', _):
          return await _template(op);
        case ('event_note', _):
          return await _eventNote(op);
        default:
          return PushRejected('unsupported_entity:${op.entity}');
      }
    } on DocUnavailable {
      throw const RemoteUnavailable();
    } on DocPermissionDenied {
      return const PushRejected('permission_denied');
    } on _BadPayload catch (e) {
      return PushRejected('bad_payload:${e.why}');
    } on DocInvalid {
      return const PushRejected('invalid_data'); // gửi lại cũng bị từ chối: đưa vào mục bị từ chối, không chặn thao tác khác
    }
  }

  Map<String, Object?> _payload(OutboxOp op) {
    try {
      final v = jsonDecode(op.payload);
      if (v is Map<String, Object?>) return v;
    } catch (_) {}
    throw const _BadPayload('not_a_json_object');
  }

  Future<PushResult> _folder(OutboxOp op) async {
    final path = '$_base/folders/${op.entityId}';
    final p = _payload(op);
    switch (op.kind) {
      case OutboxKind.create:
      case OutboxKind.update:
        if (await _alreadyCreated(op, p, path)) return const PushOk(0);
        final name = p['name'], color = p['colorIndex'];
        // Sửa thư mục đã có: chỉ ghi trường có trong payload và KHÔNG đụng `purged`, để không làm sống lại thư mục máy khác vừa xóa (Q380).
        final edit = op.kind == OutboxKind.update && await store.get(path) != null;
        if ((!edit || p.containsKey('name')) && (name is! String || name.isEmpty)) throw const _BadPayload('folder_name_missing');
        await store.commit([
          DocWrite.set(path, {
            if (!edit || p.containsKey('name')) 'name': name,
            if (!edit || p.containsKey('colorIndex')) 'colorIndex': color is int ? color : 0,
            if (!edit) 'purged': false,
            'updatedAt': serverTimestamp,
            'updatedBy': uid,
          }),
        ]);
      case OutboxKind.delete:
        final existing = await store.get(path);
        if (existing != null && existing['purged'] == true) return const PushOk(0); // đã xóa: gửi lại không làm gì (không tăng revision ghi chú lần nữa)
        final toTrash = p['notesToTrash'] == true;
        // Mỗi ghi chú được ĐỌC LẠI và sửa trong giao dịch (so với bản vừa đọc ở danh sách): có người sửa/xóa/chuyển nó đúng lúc thì không đè lên (Q239).
        // Chia lô nhỏ vì Rules giới hạn số lượt đọc tài liệu mỗi lô; đứt giữa chừng thì gửi lại làm tiếp (ghi chú đã ra khỏi thư mục không còn trong danh sách,
        // nên không tăng revision lần hai). Đọc lại danh sách vài vòng để bắt ghi chú vừa được chuyển VÀO thư mục; hết vòng mà còn thì thử lại sau.
        var drained = false;
        for (var round = 0; round < _folderDeleteRounds && !drained; round++) {
          final notes = [for (final n in await store.where('$_base/notes', 'folderId', op.entityId)) if (n.data['purged'] != true) n.path];
          if (notes.isEmpty) {
            drained = true;
            break;
          }
          for (var i = 0; i < notes.length; i += _folderDeleteChunk) {
            final chunk = notes.sublist(i, i + _folderDeleteChunk > notes.length ? notes.length : i + _folderDeleteChunk);
            await store.runTransaction<void>((txn) async {
              final fresh = [for (final path in chunk) (path, await txn.get(path))];
              for (final (path, cur) in fresh) {
                if (cur == null || cur['purged'] == true || cur['folderId'] != op.entityId) continue; // đã xóa hẳn hoặc đã sang thư mục khác
                txn.set(path, {
                  'folderId': null,
                  if (toTrash) 'trashedAt': serverTimestamp,
                  // Rules: revision mới == revision cũ + lastBumps; `lastBumps` cũ có thể >1 nên đặt lại 1 (Q234).
                  'lastBumps': 1,
                  'revision': ((cur['revision'] as int?) ?? 0) + 1,
                  'updatedAt': serverTimestamp,
                  'updatedBy': uid,
                });
              }
            });
          }
        }
        if (!drained && (await store.where('$_base/notes', 'folderId', op.entityId)).any((n) => n.data['purged'] != true)) throw const DocUnavailable();
        await store.commit([DocWrite.set(path, {'purged': true, 'updatedAt': serverTimestamp, 'updatedBy': uid})]);
    }
    return const PushOk(0);
  }

  /// Xóa thư mục: số ghi chú mỗi giao dịch và số vòng đọc lại danh sách tối đa.
  static const _folderDeleteChunk = 20;
  static const _folderDeleteRounds = 3;

  /// Ghi chú lớn hơn mức này (UTF-8 của payload) không đẩy được: tài liệu Firestore tối đa 1 MiB, chừa chỗ cho trường khác.
  static const noteMaxBytes = 900 * 1024;

  /// Tối đa số mã thao tác gần nhất nhớ trong tài liệu để nhận ra gửi trùng (khớp Rules `noteSync.maxOpIds`).
  static const maxOpIds = 20;

  Future<PushResult> _note(OutboxOp op) => _revisioned(op, _Kind.note);

  /// Số lần sửa tối đa một lần ghi được gánh (Rules `casMeta`).
  static const _maxBumps = 100;

  /// Thao tác do bản trước xếp đã gộp quá [_maxBumps] lần sửa (bản nay không gộp quá): chia thành nhiều lần ghi nối tiếp, cùng nội dung. Mỗi phần có
  /// mã riêng nên gửi lại giữa chừng không tăng revision hai lần.
  Future<PushResult> _inParts(OutboxOp op, _Kind k, int bumps) async {
    var base = op.kind == OutboxKind.create || op.baseRevision < 0 ? 0 : op.baseRevision;
    PushResult result = const PushOk(0);
    for (var part = 0, left = bumps; left > 0; part++, left -= _maxBumps) {
      final last = left <= _maxBumps;
      result = await _revisioned(
        OutboxOp(opId: last ? op.opId : '${op.opId}~$part', entity: op.entity, entityId: op.entityId, kind: part == 0 ? op.kind : OutboxKind.update, payload: op.payload, baseRevision: base, createdAt: op.createdAt, baseDoc: op.baseDoc, attempts: op.attempts, lastError: op.lastError, bumps: last ? left : _maxBumps),
        k,
      );
      if (result is! PushOk) return result;
      base += _maxBumps;
    }
    return result;
  }

  /// Đẩy một bản ghi CÓ revision (ghi chú, sự kiện, việc) bằng giao dịch so sánh-và-đặt (SYNC-DESIGN §1.3–§1.5).
  Future<PushResult> _revisioned(OutboxOp op, _Kind k) async {
    var bumps = op.bumps < 1 ? 1 : op.bumps;
    if (bumps > _maxBumps) return _inParts(op, k, bumps);
    // Tạo lại của bản trước (hoàn tác xóa, revision > 0): giữ số lớn hơn bản đã xóa để máy khác còn giữ bản cũ thấy là đã đổi, nếu Rules còn nhận.
    if (op.kind == OutboxKind.create && op.baseRevision > 0 && op.baseRevision + bumps <= _maxBumps) bumps += op.baseRevision;
    if (isSyncExcluded?.call(op.entity, op.entityId) ?? false) return PushOk(op.baseRevision < 0 ? 0 : op.baseRevision + bumps);
    final path = '$_base/${k.collection}/${op.entityId}';
    final isDelete = op.kind == OutboxKind.delete;
    final p = isDelete ? const <String, Object?>{} : _payload(op);
    if (!isDelete && utf8.encode(op.payload).length > noteMaxBytes) return PushRejected('${k.name}_too_large');
    final fields = isDelete ? const <String, Object?>{} : k.fields(this, p);
    // Hoàn tác xóa (Q391): tài liệu đã xóa không cập nhật được (Rules), nên gỡ nó rồi tạo mới. Lượt gửi lại của chính lệnh này (đã áp dụng) thì thôi.
    // Bản app trước hoàn tác xóa bằng lệnh tạo mang revision cũ (> 0) và không có dấu: cũng là tạo lại.
    final restoring = op.kind == OutboxKind.create && (p['restore'] == true || op.baseRevision > 0);
    if (restoring) {
      final old = await store.get(path);
      if (old != null && old['purged'] == true && !(old['opIds'] as List? ?? const []).contains(op.opId)) await store.commit([DocWrite.delete(path)]);
    }
    return store.runTransaction<PushResult>((txn) async {
      final cur = await txn.get(path);
      final ids = [for (final e in (cur?['opIds'] as List? ?? const [])) '$e'];
      if (cur != null && ids.contains(op.opId)) return PushOk((cur['revision'] as int?) ?? 0); // gửi trùng: đã áp dụng
      // Tạo mới luôn từ revision 0 (Rules đòi revision == lastBumps).
      final base = op.kind == OutboxKind.create || op.baseRevision < 0 ? 0 : op.baseRevision;
      final next = [...ids, op.opId];
      final opIds = next.length > maxOpIds ? next.sublist(next.length - maxOpIds) : next;
      final meta = <String, Object?>{'revision': base + bumps, 'lastBumps': bumps, 'opIds': opIds, 'updatedAt': serverTimestamp, 'updatedBy': uid};
      switch (op.kind) {
        case OutboxKind.create:
          if (cur != null) return PushConflict(_remoteJson(k, op.entityId, cur));
          txn.set(path, {...k.defaults, ...fields, ...k.stamp, ...meta}, merge: false); // mặc định đứng TRƯỚC để payload gộp (create + thùng rác) không bị ghi đè
          return PushOk(base + bumps);
        case OutboxKind.update:
          if (cur == null) return PushRejected('${k.name}_not_found');
          if (cur['purged'] == true) return PushRejected('${k.name}_purged');
          if (cur['revision'] != base) return PushConflict(_remoteJson(k, op.entityId, cur));
          txn.set(path, {...fields, if (k.touchesContent(fields)) ...k.stamp, ...meta});
          return PushOk(base + bumps);
        case OutboxKind.delete:
          if (cur == null || cur['purged'] == true) return PushOk((cur?['revision'] as int?) ?? base);
          if (cur['revision'] != base) return PushConflict(_remoteJson(k, op.entityId, cur));
          // Tombstone: xóa nội dung (riêng tư, tiết kiệm chỗ) nhưng giữ tài liệu để máy ngoại tuyến lâu biết "đã xóa".
          txn.set(path, {'purged': true, ...k.scrub, ...meta});
          return PushOk(base + bumps);
      }
    });
  }

  /// Bình luận (Q202): payload `{noteId, set}`; giờ do máy chủ đặt. Rules cấm tạo đè, nên khi bị từ chối phải xem có phải lần gửi
  /// trước đã tới nơi (mất phản hồi) hay không, để không báo "bị từ chối" oan.
  Future<PushResult> _comment(OutboxOp op) async {
    final p = _payload(op);
    final noteId = p['noteId'], set = p['set'];
    if (noteId is! String || set is! Map<String, Object?>) throw const _BadPayload('comment');
    // Ghi chú bị khóa sau khi viết bình luận: trích đoạn không được rời máy; giữ lời ở mục bị từ chối thay vì bỏ lặng lẽ.
    if (isSyncExcluded?.call('note', noteId) ?? false) return const PushRejected('note_locked');
    final path = '$_base/notes/$noteId/comments/${op.entityId}';
    try {
      if (op.kind == OutboxKind.create) {
        // Gửi lại (Q370) mà tài liệu đã có: lượt đầu đã tới (mã bình luận là ngẫu nhiên), có thể đã được sửa hay xóa từ máy khác. Ghi lại là làm nó
        // sống lại hay đè; Rules từ chối việc đó và người dùng thấy mục "bị từ chối" giả (Q390).
        if ((op.attempts > 0 || op.lastError != null) && await store.get(path) != null) return const PushOk(0);
        await store.commit([DocWrite.set(path, {...set, 'at': serverTimestamp}, merge: false)]);
      } else {
        await store.commit([
          DocWrite.set(path, {
            ...set,
            if (set.containsKey('body')) 'editedAt': serverTimestamp,
            if (set.containsKey('resolvedBy')) 'resolvedAt': set['resolvedBy'] == null ? null : serverTimestamp,
          }),
        ]);
      }
    } on DocPermissionDenied {
      final cur = await store.get(path);
      final sent = op.kind == OutboxKind.create
          ? cur != null && cur['by'] == uid && cur['threadId'] == set['threadId'] && cur['body'] == set['body']
          : set['deleted'] == true && cur != null && cur['deleted'] == true;
      if (!sent) rethrow;
    }
    return const PushOk(0);
  }

  Future<PushResult> _event(OutboxOp op) => _revisioned(op, _Kind.event);
  Future<PushResult> _task(OutboxOp op) => _revisioned(op, _Kind.task);

  /// Bản ghi KHÔNG có revision (thẻ, mẫu, liên kết sự kiện–ghi chú): người ghi sau thắng, `set(merge)` tự idempotent; xóa = tombstone.
  Future<PushResult> _stamped(OutboxOp op, {required String collection, required String docId, required Map<String, Object?> Function(Map<String, Object?>) fields, required Map<String, Object?> scrub}) async {
    final path = '$_base/$collection/$docId';
    final stamp = <String, Object?>{'updatedAt': serverTimestamp, 'updatedBy': uid};
    switch (op.kind) {
      case OutboxKind.create:
      case OutboxKind.update:
        final p = _payload(op);
        if (utf8.encode(op.payload).length > noteMaxBytes) return PushRejected('${op.entity}_too_large');
        // Liên kết sự kiện–ghi chú có mã cố định (nối lại là tạo hợp lệ) nên không áp dụng.
        if (op.entity != 'event_note' && await _alreadyCreated(op, p, path)) return const PushOk(0);
        await store.commit([DocWrite.set(path, {...fields(p), if (op.kind == OutboxKind.create) 'purged': false, ...stamp})]);
      case OutboxKind.delete:
        final p = _payload(op);
        await store.commit([
          DocWrite.set(path, {'purged': true, ...scrub, if (op.entity == 'tag' && p['mergeInto'] is String) 'mergedInto': p['mergeInto'], ...stamp}),
        ]);
    }
    return const PushOk(0);
  }

  /// Lệnh tạo GỬI LẠI (đã thử hay đã đánh dấu gửi, Q370) gặp tài liệu đã có: lượt đầu đã tới nơi mà mất phản hồi, và thao tác đã gửi không được gộp
  /// thêm nên nội dung y nguyên. Không ghi gì, để không đè thay đổi hay làm sống lại thứ máy khác vừa xóa (Q384). Lệnh mang dấu `restore` (hoàn tác
  /// xóa, chuyển dữ liệu lại) vẫn hồi sinh tài liệu đã xóa. Lượt đầu không thể là gửi lại nên không đọc.
  Future<bool> _alreadyCreated(OutboxOp op, Map<String, Object?> payload, String path) async {
    if (op.kind != OutboxKind.create || (op.attempts == 0 && op.lastError == null)) return false;
    final cur = await store.get(path);
    return cur != null && !(payload['restore'] == true && cur['purged'] == true);
  }

  Future<PushResult> _tag(OutboxOp op) => _stamped(op, collection: 'tags', docId: op.entityId, scrub: const {}, fields: (p) {
        final name = p['name'];
        if (op.kind == OutboxKind.create && (name is! String || name.isEmpty)) throw const _BadPayload('tag_name');
        return {if (p.containsKey('name')) 'name': _str(p, 'name'), if (p.containsKey('colorIndex')) 'colorIndex': _int(p, 'colorIndex')};
      });

  Future<PushResult> _template(OutboxOp op) => _stamped(op, collection: 'templates', docId: op.entityId, scrub: const {}, fields: (p) {
        if (op.kind == OutboxKind.create && (p['name'] is! String || (p['name']! as String).isEmpty)) throw const _BadPayload('template_name');
        final out = <String, Object?>{};
        for (final k in const ['name', 'description', 'icon', 'createdBy']) {
          if (p.containsKey(k)) out[k] = _str(p, k);
        }
        if (p.containsKey('colorIndex')) out['colorIndex'] = _int(p, 'colorIndex');
        if (p.containsKey('index')) out['index'] = _int(p, 'index');
        if (p.containsKey('blocks')) {
          final b = p['blocks'];
          if (b is! List || b.any((e) => e is! Map)) throw const _BadPayload('blocks');
          out['blocks'] = b;
        }
        return out;
      });

  Future<PushResult> _eventNote(OutboxOp op) => _stamped(op, collection: 'eventNotes', docId: encodeEventNoteDocId(op.entityId), scrub: const {'noteId': ''}, fields: (p) {
        if (p['eventId'] is! String || p['noteId'] is! String) throw const _BadPayload('event_note');
        final occ = p['occurrenceUtc'];
        if (occ != null && occ is! String) throw const _BadPayload('occurrenceUtc');
        return {'eventId': p['eventId'], 'occurrenceUtc': occ, 'noteId': p['noteId']};
      });

  String _str(Map<String, Object?> p, String k) => p[k] is String ? p[k]! as String : throw _BadPayload(k);
  int _int(Map<String, Object?> p, String k) => p[k] is int ? p[k]! as int : throw _BadPayload(k);

  /// Trường của sự kiện/việc mà máy chủ lưu: chỉ khóa trong danh sách cho phép (khóa lạ bị bỏ, tương thích về sau), `title` bắt buộc đúng kiểu.
  Map<String, Object?> _plainFields(Map<String, Object?> p, Set<String> allowed) {
    if (p.containsKey('title') && p['title'] is! String) throw const _BadPayload('title');
    return {for (final e in p.entries) if (allowed.contains(e.key)) e.key: e.value};
  }

  /// Các trường của payload ghi chú mà máy chủ lưu. Nội dung (`title`, `folderId`, `blocks`) hoặc thuộc tính (`tagIds`, `colorIndex`, `icon`),
  /// thùng rác (`deletedAt` → `trashedAt`, `deletedBy`). Một thao tác `create` đã gộp có thể mang cả hai nhóm nên dùng chung một bộ đọc.
  Map<String, Object?> _noteFields(Map<String, Object?> p) {
    final out = <String, Object?>{};
    T? typed<T>(String k) {
      if (!p.containsKey(k)) return null;
      final v = p[k];
      if (v is T) return v;
      throw _BadPayload(k);
    }

    if (p.containsKey('title')) out['title'] = typed<String>('title');
    if (p.containsKey('folderId')) out['folderId'] = typed<String>('folderId');
    if (p.containsKey('blocks')) out['blocks'] = _storableBlocks(typed<List>('blocks')!);
    if (p.containsKey('tagIds')) {
      final t = typed<List>('tagIds')!;
      if (t.any((e) => e is! String)) throw const _BadPayload('tagIds');
      out['tagIds'] = t;
    }
    if (p.containsKey('colorIndex')) out['colorIndex'] = typed<int>('colorIndex');
    if (p.containsKey('icon')) out['icon'] = typed<String>('icon');
    if (p.containsKey('deletedBy')) out['deletedBy'] = p['deletedBy'] == null ? null : typed<String>('deletedBy');
    if (p.containsKey('deletedAt')) {
      final v = p['deletedAt'];
      if (v == null) {
        out['trashedAt'] = null;
        out['deletedBy'] = null;
      } else if (v is String && DateTime.tryParse(v) != null) {
        out['trashedAt'] = DateTime.parse(v).toUtc();
      } else {
        throw const _BadPayload('deletedAt');
      }
    }
    return out;
  }

  /// Firestore không nhận mảng lồng trực tiếp: ô của bảng (`cells`) lưu thành chuỗi JSON (`tableCellsFromJson` đọc được cả hai dạng).
  /// Đổi ở ranh giới này để thao tác đã xếp trong outbox trước đó (ô còn là mảng) cũng đẩy được.
  List<Object?> _storableBlocks(List<Object?> blocks) => [for (final b in blocks) b is Map && b['cells'] is List ? {...b, 'cells': jsonEncode(b['cells'])} : b];

  /// Bản máy chủ dạng JSON cho người dùng gộp (BẮT BUỘC có `revision`); chỉ gồm trường nội dung/thuộc tính, không lộ trường nội bộ.
  String _remoteJson(_Kind k, String id, Map<String, Object?> d) {
    if (k != _Kind.note) {
      return jsonEncode({'id': id, for (final f in k.remoteFields) if (d.containsKey(f)) f: d[f], if (d['purged'] == true) 'purged': true, 'revision': d['revision'] ?? 0});
    }
    return jsonEncode({
      'id': id,
      'title': d['title'] ?? '',
      'folderId': d['folderId'] ?? '',
      'blocks': d['blocks'] ?? const <Object?>[],
      if (d['tagIds'] != null) 'tagIds': d['tagIds'],
      if (d['colorIndex'] != null) 'colorIndex': d['colorIndex'],
      if (d['icon'] != null) 'icon': d['icon'],
      if (d['trashedAt'] is DateTime) 'deletedAt': (d['trashedAt']! as DateTime).toUtc().toIso8601String(),
      if (d['trashedAt'] is DateTime && d['deletedBy'] is String) 'deletedBy': d['deletedBy'],
      'revision': d['revision'] ?? 0,
    });
  }

  Future<PushResult> _folderOrder(OutboxOp op) async {
    final ids = _payload(op)['ids'];
    if (ids is! List || ids.any((e) => e is! String)) throw const _BadPayload('order_ids_invalid');
    final writes = <DocWrite>[];
    for (var i = 0; i < ids.length; i++) {
      final path = '$_base/folders/${ids[i]}';
      if (await store.get(path) != null) writes.add(DocWrite.set(path, {'sortIndex': i, 'updatedAt': serverTimestamp, 'updatedBy': uid}));
    }
    if (writes.isNotEmpty) await store.commit(writes);
    return const PushOk(0);
  }
}

class _BadPayload implements Exception {
  const _BadPayload(this.why);
  final String why;
}

/// Mã tài liệu Firestore từ khóa liên kết sự kiện–ghi chú ("sự kiện|mili giây UTC" hoặc "sự kiện|series"): mã hóa phần trăm
/// để không có `/`, không trùng giữa hai khóa khác nhau (`|` trong mã sự kiện cũng được mã hóa), không bắt đầu bằng `__`.
String encodeEventNoteDocId(String key) {
  final e = Uri.encodeComponent(key).replaceAll('.', '%2E').replaceAll('_', '%5F');
  return e;
}

/// Loại bản ghi có revision: bộ sưu tập, bộ đọc trường, mặc định khi tạo, trường bị xóa ở tombstone.
enum _Kind {
  note('notes'),
  event('events'),
  task('tasks');

  const _Kind(this.collection);

  /// Tên bộ sưu tập Firestore; [name] (tên của enum) trùng tên thực thể trong outbox (`note`, `event`, `task`).
  final String collection;

  static const _eventFields = {'title', 'colorIndex', 'noteId', 'allDay', 'startDate', 'endDate', 'startUtc', 'endUtc', 'tz', 'rrule', 'exdates', 'location', 'attendees', 'reminders'};
  static const _taskFields = {'title', 'done', 'dueDate', 'dueUtc', 'tz', 'assigneeId', 'noteId', 'blockId', 'remindMinutes'};

  Map<String, Object?> fields(FirestoreRemoteGateway g, Map<String, Object?> p) => switch (this) {
        _Kind.note => g._noteFields(p),
        _Kind.event => g._plainFields(p, _eventFields),
        _Kind.task => g._plainFields(p, _taskFields),
      };

  /// Mặc định khi TẠO (đứng trước trường của payload).
  Map<String, Object?> get defaults => this == _Kind.note ? const {'purged': false, 'trashedAt': null} : const {'purged': false};

  /// Trường luôn ghi khi tạo.
  Map<String, Object?> get stamp => this == _Kind.note ? const {'format': 'blocksV1'} : const {};

  bool touchesContent(Map<String, Object?> fields) => this == _Kind.note && (fields.containsKey('title') || fields.containsKey('blocks'));

  /// Trường bị xóa/ẩn đi ở tombstone.
  Map<String, Object?> get scrub => switch (this) {
        _Kind.note => const {'title': '', 'blocks': <Object?>[], 'tagIds': <Object?>[]},
        _Kind.event => const {'title': '', 'location': '', 'attendees': <Object?>[], 'noteId': ''},
        _Kind.task => const {'title': '', 'noteId': ''},
      };

  Set<String> get remoteFields => this == _Kind.event ? _eventFields : _taskFields;
}
