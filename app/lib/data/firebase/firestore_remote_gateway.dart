import 'dart:convert';

import '../db/outbox_op.dart';
import '../sync/remote_gateway.dart';
import 'doc_store.dart';

/// Mã không gian cá nhân của một người: cố định theo `uid` (SYNC-DESIGN §2.3, phương án B) nên mỗi người chỉ có đúng một.
String personalWorkspaceId(String uid) => 'p_$uid';

/// Độ dài tên không gian tối đa mà Rules cho phép (khớp `personalWorkspace.nameMaxLength` trong `firebase/permissions.json`).
const personalWorkspaceNameMax = 80;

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
  FirestoreRemoteGateway({required this.store, required this.uid});
  final DocStore store;
  final String uid;

  String get workspaceId => personalWorkspaceId(uid);
  String get _base => 'workspaces/$workspaceId';

  /// Tạo không gian cá nhân + thành viên chủ sở hữu trong một lần ghi; đã có thì không làm gì. Trả true nếu vừa tạo.
  /// Cần Rules của phương án B (lát 2): trước đó Rules hiện hành từ chối ([DocPermissionDenied]).
  Future<bool> ensurePersonalWorkspace(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError.value(name, 'name', 'empty workspace name');
    final shown = String.fromCharCodes(clean.runes.take(personalWorkspaceNameMax)); // theo ký tự Unicode, không chẻ cặp thay thế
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
        default:
          return PushRejected('unsupported_entity:${op.entity}');
      }
    } on DocUnavailable {
      throw const RemoteUnavailable();
    } on DocPermissionDenied {
      return const PushRejected('permission_denied');
    } on _BadPayload catch (e) {
      return PushRejected('bad_payload:${e.why}');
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
        final name = p['name'];
        if (name is! String || name.isEmpty) throw const _BadPayload('folder_name_missing');
        final color = p['colorIndex'];
        await store.commit([
          DocWrite.set(path, {'name': name, 'colorIndex': color is int ? color : 0, 'purged': false, 'updatedAt': serverTimestamp, 'updatedBy': uid}),
        ]);
      case OutboxKind.delete:
        final existing = await store.get(path);
        if (existing != null && existing['purged'] == true) return const PushOk(0); // đã xóa: gửi lại không làm gì (không tăng revision ghi chú lần nữa)
        final toTrash = p['notesToTrash'] == true;
        final notes = await store.where('$_base/notes', 'folderId', op.entityId);
        await store.commit([
          for (final n in notes)
            DocWrite.set(n.path, {
              'folderId': null,
              if (toTrash) 'trashedAt': serverTimestamp,
              'revision': ((n.data['revision'] as int?) ?? 0) + 1,
              'updatedAt': serverTimestamp,
              'updatedBy': uid,
            }),
          DocWrite.set(path, {'purged': true, 'updatedAt': serverTimestamp, 'updatedBy': uid}),
        ]);
    }
    return const PushOk(0);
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
