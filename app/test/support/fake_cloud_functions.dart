import 'package:best_note/core/utils/sha256.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/workspace/functions_gateway.dart';

/// Máy chủ giả của các hàm không gian chung (`functions/src`: createWorkspace, createInvite, previewInvite, acceptInvite, setMemberRole,
/// removeMember, leaveWorkspace, syncMemberProfile), chạy trên một [DocStore] DÙNG CHUNG cho mọi máy. Mỗi máy lấy một cổng [as] gắn với uid
/// của người đang đăng nhập (hàm thật đọc uid từ `request.auth`). Luật phân quyền chép từ `roles.ts`; hàm thật được kiểm riêng bằng
/// `functions/src/*.test.ts` và Emulator, ở đây chỉ để dựng hành trình hai người trong bài kiểm giao diện.
class FakeCloud {
  FakeCloud(this.store);
  final InMemoryDocStore store;

  /// Kho của người đang đăng nhập ở một máy (chặn như Rules).
  DocStore storeFor(String? Function() uid) => RulesDocStore(store, uid, offline);

  /// Người đang mất mạng: kho báo [DocUnavailable] cho họ (Functions giả không đi qua mạng nên vẫn gọi được; chỉ dùng cho việc ghi dữ liệu).
  final offline = <String>{};
  var _seq = 0;
  final calls = <(String uid, String name)>[];

  /// [uid] đọc lúc gọi (người đăng nhập có thể đổi trong lúc app chạy).
  FunctionsGateway as(String? Function() uid, {String? displayName}) => _Gateway(this, uid, displayName);

  /// Mã mời thô mỗi lần `createInvite` trả về (giao diện chỉ đưa cho người gửi, bài kiểm lấy ở đây để máy kia mở).
  final tokens = <String>[];

  /// Việc dọn của máy chủ sau hạn xóa: gỡ không gian, mọi thành viên và chỉ mục (dữ liệu con cũng mất).
  Future<void> purge(String wid) async {
    for (final sub in ['notes', 'folders', 'tags', 'events', 'tasks', 'members', 'invites']) {
      final docs = await store.list('workspaces/$wid/$sub', limit: 1000);
      if (sub == 'members') {
        await store.commit([for (final d in docs) DocWrite.delete('users/${d.id}/memberships/$wid')]);
      }
      await store.commit([for (final d in docs) DocWrite.delete(d.path)]);
    }
    await store.commit([DocWrite.delete('workspaces/$wid')]);
  }

  String _id(String prefix) => '$prefix${++_seq}';
}

const _canManage = {
  'owner': {'admin', 'editor', 'commenter', 'viewer'},
  'admin': {'editor', 'commenter', 'viewer'},
};

class _Gateway implements FunctionsGateway {
  _Gateway(this.c, this._uid, this.displayName);
  final FakeCloud c;
  final String? Function() _uid;
  String get uid => _uid() ?? '';
  final String? displayName;

  DocStore get s => c.store;
  String _ws(String wid) => 'workspaces/$wid';
  String _member(String wid, String u) => 'workspaces/$wid/members/$u';
  String _ms(String u, String wid) => 'users/$u/memberships/$wid';

  Future<String?> _role(String wid, String u) async => (await s.get(_member(wid, u)))?['role'] as String?;

  Never _no(String code, [String m = '']) => throw FunctionsFailure(code, m);

  Future<void> _count(String wid, int by) async {
    final ws = (await s.get(_ws(wid)))!;
    await s.commit([DocWrite.set(_ws(wid), {...ws, 'memberCount': ((ws['memberCount'] as int?) ?? 0) + by}, merge: false)]);
  }

  Map<String, Object?> _profile() => {if (displayName != null) 'displayName': displayName};

  @override
  Future<Map<String, Object?>> call(String name, Map<String, Object?> data) async {
    if (uid.isEmpty) _no('unauthenticated');
    c.calls.add((uid, name));
    switch (name) {
      case 'createWorkspace':
        final n = '${data['name'] ?? ''}'.trim();
        if (n.isEmpty || n.length > 80) _no('invalid-argument');
        final wid = c._id('ws');
        await s.commit([
          DocWrite.set(_ws(wid), {'name': n, 'ownerUid': uid, 'plan': 'free', 'kind': 'shared', 'memberCount': 1, 'createdAt': serverTimestamp}),
          DocWrite.set(_member(wid, uid), {'role': 'owner', 'joinedAt': serverTimestamp, ..._profile()}),
          DocWrite.set(_ms(uid, wid), {'wid': wid, 'role': 'owner', 'joinedAt': serverTimestamp}),
        ]);
        return {'workspaceId': wid};
      case 'createInvite':
        final wid = '${data['workspaceId']}';
        final role = '${data['role'] ?? 'editor'}';
        if (await s.get(_ws(wid)) == null) _no('not-found');
        final mine = await _role(wid, uid);
        if (mine != 'owner' && mine != 'admin') _no('permission-denied');
        if (role == 'admin' && mine != 'owner') _no('permission-denied');
        final secret = '${c._id('secret')}-${sha256Hex('${c._seq}$wid')}';
        final hash = sha256Hex(secret);
        final id = hash.substring(0, 16);
        final days = (data['expiresInDays'] as int?) ?? 7;
        final expires = DateTime.now().toUtc().add(Duration(days: days));
        await s.commit([
          DocWrite.set('${_ws(wid)}/invites/$id', {'tokenHash': hash, 'role': role, 'createdBy': uid, 'createdAt': serverTimestamp, 'expiresAt': expires, 'maxUses': (data['maxUses'] as int?) ?? 1, 'uses': 0}),
        ]);
        c.tokens.add('$wid.$secret');
        return {'inviteId': id, 'token': '$wid.$secret', 'expiresAt': expires.millisecondsSinceEpoch};
      case 'revokeInvite':
        final wid = '${data['workspaceId']}';
        final mine = await _role(wid, uid);
        if (mine != 'owner' && mine != 'admin') _no('permission-denied');
        await s.commit([DocWrite.set('${_ws(wid)}/invites/${data['inviteId']}', {'revokedAt': DateTime.now().toUtc()})]);
        return {'ok': true};
      case 'previewInvite':
        final (wid, inv, ws) = await _invite('${data['token']}');
        return {'workspaceName': '${ws['name']}', 'role': inv['role']};
      case 'acceptInvite':
        final token = '${data['token']}';
        final (wid, inv, ws) = await _invite(token, requireActive: false);
        final existing = await _role(wid, uid);
        if (existing != null) return {'workspaceId': wid, 'role': existing, 'alreadyMember': true};
        _activeOrThrow(inv);
        if (((ws['memberCount'] as int?) ?? 0) >= 10) _no('resource-exhausted');
        final id = '${inv['tokenHash']}'.substring(0, 16);
        await s.commit([
          DocWrite.set(_member(wid, uid), {'role': inv['role'], 'joinedAt': serverTimestamp, 'invitedBy': inv['createdBy'], 'joinedVia': 'link', ..._profile()}),
          DocWrite.set(_ms(uid, wid), {'wid': wid, 'role': inv['role'], 'joinedAt': serverTimestamp}),
          DocWrite.set('${_ws(wid)}/invites/$id', {...inv, 'uses': ((inv['uses'] as int?) ?? 0) + 1}, merge: false),
        ]);
        await _count(wid, 1);
        return {'workspaceId': wid, 'role': inv['role'], 'alreadyMember': false};
      case 'setMemberRole':
        final wid = '${data['workspaceId']}', target = '${data['targetUid']}', role = '${data['role']}';
        final mine = await _role(wid, uid);
        if (mine == null) _no('permission-denied');
        if (uid == target) _no('permission-denied');
        final theirs = await _role(wid, target);
        if (theirs == null) _no('not-found');
        if (!(_canManage[mine]?.contains(theirs) ?? false) || (mine == 'admin' && role == 'admin')) _no('permission-denied');
        await s.commit([
          DocWrite.set(_member(wid, target), {'role': role}),
          DocWrite.set(_ms(target, wid), {'role': role}),
        ]);
        return {'ok': true};
      case 'removeMember':
        final wid = '${data['workspaceId']}', target = '${data['targetUid']}';
        final mine = await _role(wid, uid);
        if (mine == null || uid == target) _no('permission-denied');
        final theirs = await _role(wid, target);
        if (theirs == null) _no('not-found');
        if (!(_canManage[mine]?.contains(theirs) ?? false)) _no('permission-denied');
        await s.commit([DocWrite.delete(_member(wid, target)), DocWrite.delete(_ms(target, wid))]);
        await _count(wid, -1);
        return {'ok': true};
      case 'leaveWorkspace':
        final wid = '${data['workspaceId']}';
        final mine = await _role(wid, uid);
        if (mine == null) _no('permission-denied');
        if (mine == 'owner') {
          final only = (((await s.get(_ws(wid)))!['memberCount'] as int?) ?? 1) <= 1;
          _no('failed-precondition', only ? 'onlyMember' : 'ownerMustTransfer');
        }
        await s.commit([DocWrite.delete(_member(wid, uid)), DocWrite.delete(_ms(uid, wid))]);
        await _count(wid, -1);
        return {'ok': true};
      case 'transferOwnership':
        final wid = '${data['workspaceId']}', target = '${data['targetUid']}';
        if (await _role(wid, uid) != 'owner') _no('permission-denied');
        final ws = await s.get(_ws(wid));
        if (ws == null) _no('not-found');
        if (ws['deleteAt'] != null) _no('failed-precondition', 'pendingDeletion');
        if (target == uid) _no('invalid-argument');
        if (await _role(wid, target) == null) _no('not-found');
        await s.commit([
          DocWrite.set(_ws(wid), {'ownerUid': target}),
          DocWrite.set(_member(wid, uid), {'role': 'admin'}),
          DocWrite.set(_member(wid, target), {'role': 'owner'}),
          DocWrite.set(_ms(uid, wid), {'role': 'admin'}),
          DocWrite.set(_ms(target, wid), {'role': 'owner'}),
        ]);
        return {'ok': true};
      case 'scheduleDeleteWorkspace':
        final wid = '${data['workspaceId']}';
        if (await _role(wid, uid) != 'owner') _no('permission-denied');
        final ws = await s.get(_ws(wid));
        if (ws == null) _no('not-found');
        if (ws['name'] != '${data['confirmName']}'.trim()) _no('failed-precondition', 'nameMismatch');
        final at = DateTime.now().toUtc().add(const Duration(days: 7));
        await s.commit([DocWrite.set(_ws(wid), {'deleteAt': at})]);
        return {'deleteAt': at.millisecondsSinceEpoch};
      case 'syncMemberProfile':
        return {'ok': true};
    }
    _no('unimplemented', name);
  }

  Future<(String, Map<String, Object?>, Map<String, Object?>)> _invite(String token, {bool requireActive = true}) async {
    final i = token.indexOf('.');
    if (i < 1) _no('not-found');
    final wid = token.substring(0, i);
    final hash = sha256Hex(token.substring(i + 1));
    final inv = await s.get('${_ws(wid)}/invites/${hash.substring(0, 16)}');
    final ws = await s.get(_ws(wid));
    if (inv == null || inv['tokenHash'] != hash || ws == null) _no('not-found');
    if (requireActive) _activeOrThrow(inv);
    return (wid, inv, ws);
  }

  void _activeOrThrow(Map<String, Object?> inv) {
    final exp = inv['expiresAt'];
    final dead = inv['revokedAt'] != null || (exp is DateTime && exp.isBefore(DateTime.now().toUtc())) || ((inv['uses'] as int?) ?? 0) >= ((inv['maxUses'] as int?) ?? 1);
    if (dead) _no('not-found');
  }
}

/// Kho của MỘT người: bọc kho chung và chặn như `firestore.rules` cho không gian chung: đọc cần là thành viên; ghi dữ liệu (ghi chú, thư mục,
/// thẻ, sự kiện, việc...) cần vai owner/admin/editor; thành viên và lời mời chỉ Functions ghi (Functions ghi thẳng vào kho chung nên không
/// qua lớp này). Không gian cá nhân `p_<uid>` và `users/<uid>` chỉ chính chủ. Bị chặn thì ném [DocPermissionDenied] như Firestore.
class RulesDocStore implements LiveDocStore, PagedDocStore {
  RulesDocStore(this._base, this._uid, this._offline);
  final InMemoryDocStore _base;
  final Set<String> _offline;
  final String? Function() _uid;

  static const _writers = {'owner', 'admin', 'editor'};
  static const _functionsOnly = {'members', 'invites', 'audit'};

  String get _me => _uid() ?? '';

  Future<void> _check(String path, {required bool write}) async {
    if (_offline.contains(_me)) throw const DocUnavailable();
    final parts = path.split('/');
    if (parts.first == 'users') {
      if (parts.length > 1 && parts[1] == _me && !(write && parts.length > 2 && (parts[2] == 'memberships' || parts[2] == 'limits'))) return;
      throw DocPermissionDenied(op: write ? 'write' : 'read', path: path);
    }
    if (parts.first != 'workspaces' || parts.length < 2) return;
    final wid = parts[1];
    if (wid.startsWith('p_')) {
      if (wid == 'p_$_me') return;
      throw DocPermissionDenied(op: write ? 'write' : 'read', path: path);
    }
    final role = (await _base.get('workspaces/$wid/members/$_me'))?['role'] as String?;
    if (role == null) throw DocPermissionDenied(op: write ? 'write' : 'read', path: path);
    if (!write) return;
    final sub = parts.length > 2 ? parts[2] : '';
    if (parts.length == 2 || _functionsOnly.contains(sub) || !_writers.contains(role)) throw DocPermissionDenied(op: 'write', path: path);
  }

  String _coll(String c) => '$c/_';

  @override
  Future<Map<String, Object?>?> get(String path) async {
    await _check(path, write: false);
    return _base.get(path);
  }

  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) async {
    await _check(_coll(collectionPath), write: false);
    return _base.where(collectionPath, field, isEqualTo);
  }

  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) async {
    await _check(_coll(collectionPath), write: false);
    return _base.pageByUpdated(collectionPath, after: after, limit: limit);
  }

  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async {
    await _check(_coll(collectionPath), write: false);
    return _base.list(collectionPath, limit: limit);
  }

  @override
  Future<List<DocSnap>> pageById(String collectionPath, {String? afterId, required int limit}) async {
    await _check(_coll(collectionPath), write: false);
    return _base.pageById(collectionPath, afterId: afterId, limit: limit);
  }

  @override
  Stream<List<DocSnap>> watch(String collectionPath, {required int limit}) async* {
    await _check(_coll(collectionPath), write: false);
    yield* _base.watch(collectionPath, limit: limit);
  }

  @override
  Future<void> commit(List<DocWrite> writes) async {
    for (final w in writes) {
      await _check(w.path, write: true);
    }
    return _base.commit(writes);
  }

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) async {
    // Ghi trong giao dịch kiểm đồng bộ: nạp trước vai của mình ở mọi không gian chung.
    final roles = <String, String>{
      for (final m in await _base.list('users/$_me/memberships', limit: 500)) m.id: '${m.data['role']}',
    };
    return _base.runTransaction((txn) => body(_Txn(this, txn, roles)));
  }

  void _checkTxnWrite(String path, Map<String, String> roles) {
    if (_offline.contains(_me)) throw const DocUnavailable();
    final parts = path.split('/');
    if (parts.first != 'workspaces' || parts.length < 3) throw DocPermissionDenied(op: 'write', path: path);
    final wid = parts[1];
    if (wid.startsWith('p_')) {
      if (wid == 'p_$_me') return;
      throw DocPermissionDenied(op: 'write', path: path);
    }
    if (!_writers.contains(roles[wid]) || _functionsOnly.contains(parts[2])) throw DocPermissionDenied(op: 'write', path: path);
  }
}

class _Txn implements DocTxn {
  _Txn(this.s, this.t, this.roles);
  final RulesDocStore s;
  final DocTxn t;
  final Map<String, String> roles;

  @override
  Future<Map<String, Object?>?> get(String path) async {
    await s._check(path, write: false);
    return t.get(path);
  }

  @override
  void set(String path, Map<String, Object?> data, {bool merge = true}) {
    s._checkTxnWrite(path, roles);
    t.set(path, data, merge: merge);
  }
}
