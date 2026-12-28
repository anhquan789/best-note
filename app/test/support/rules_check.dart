import 'dart:io';

import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';

/// Phần của `firebase/firestore.rules` mà kho giả áp được (Q393): hình dạng tài liệu, kiểu dữ liệu, `casMeta`, tài liệu đã xóa hẳn. KHÔNG áp
/// quyền theo vai và người dùng (kho không biết ai đang ghi). Danh sách trường ĐỌC THẲNG từ tệp Rules: đổi Rules là phép kiểm đổi theo; Rules
/// đổi cách viết làm không đọc được thì [load] ném, không lặng lẽ bỏ kiểm.
class RulesCheck {
  RulesCheck._(this._shapes, this._comment, this._deletionFlag, this._writers, this._commenters, this._admins, this._personalFields, this._memberFields);

  /// Bộ sưu tập con của không gian → (trường cho phép, trường bắt buộc, có `casMeta`).
  final Map<String, ({Set<String> only, Set<String> all, bool cas, Set<String> strings, Set<String> lists})> _shapes;
  final ({Set<String> create, Set<String> author, Set<String> resolve, Set<String> reattach, int body, int quote, int id}) _comment;

  final String _deletionFlag;
  final Set<String> _writers, _commenters, _admins, _personalFields, _memberFields;

  static RulesCheck load([String path = '../firebase/firestore.rules']) => parse(File(path).readAsStringSync());

  static RulesCheck parse(String rules) {
    Never broken(String what) => throw StateError('không đọc được "$what" trong firestore.rules');
    String function(String name) => RegExp('function $name\\(.*?\\n    }', dotAll: true).firstMatch(rules)?[0] ?? broken('function $name');
    Set<String> quoted(String list) => {for (final m in RegExp("'([^']+)'").allMatches(list)) m[1]!};
    Set<String> keys(String body, String method) {
      final m = RegExp('keys\\(\\)\\.$method\\(\\[([^\\]]*)\\]').firstMatch(body);
      return m == null ? {} : quoted(m[1]!);
    }

    final shapes = <String, ({Set<String> only, Set<String> all, bool cas, Set<String> strings, Set<String> lists})>{};
    for (final (collection, name) in const [('notes', 'noteShape'), ('events', 'eventShape'), ('tasks', 'taskShape'), ('tags', 'tagShape'), ('templates', 'templateShape'), ('eventNotes', 'eventNoteShape')]) {
      final block = RegExp('match /$collection/\\{id\\}|match /$collection/\\{nid\\} \\{').firstMatch(rules) ?? broken('match /$collection');
      if (!rules.substring(block.start).split('allow delete').first.contains('$name(')) broken('match /$collection dùng $name');
      final body = function(name);
      final cas = body.contains('casMeta(') || body.contains('d.lastBumps');
      final only = keys(body, 'hasOnly');
      if (only.isEmpty) broken('hasOnly của $name');
      shapes[collection] = (
        only: only,
        all: {...keys(body, 'hasAll'), if (cas) ...keys(function('casMeta'), 'hasAll'), ...keys(function('stamped'), 'hasAll')},
        cas: cas,
        strings: {for (final m in RegExp("d\\.get\\('(\\w+)', '[^']*'\\) is string").allMatches(body)) m[1]!},
        lists: {for (final m in RegExp("d\\.get\\('(\\w+)', \\[\\]\\) is list").allMatches(body)) m[1]!},
      );
    }

    final block = RegExp(r'match /notes/\{nid\}/comments/\{cid\} \{.*?\n      }', dotAll: true).firstMatch(rules)?[0] ?? broken('match comments');
    Set<String> affected(String name) => quoted(RegExp(r'changed\(\)\.hasOnly\(\[([^\]]*)\]').firstMatch(function(name))?[1] ?? broken('changed của $name'));
    int limit(String name) => int.parse(RegExp(r'size\(\) <= (\d+)').firstMatch(function(name))?[1] ?? broken('giới hạn của $name'));
    final quote = RegExp(r'quote\.size\(\) <= (\d+)').firstMatch(function('commentAnchor'))?[1] ?? broken('giới hạn quote');
    final flag = RegExp(r"data\.get\('(\w+)', null\) != null").firstMatch(function('accountDeleting'))?[1] ?? broken('cờ xóa tài khoản');
    Set<String> roles(String name) => quoted(RegExp(r'role\(wid\) in \[([^\]]*)\]').firstMatch(function(name))?[1] ?? broken('vai của $name'));
    Set<String> created(String match) => keys(RegExp('match $match \\{.*?allow (update|delete)', dotAll: true).firstMatch(rules)?[0] ?? broken('match $match'), 'hasOnly');
    final personal = created(r'/workspaces/\{wid\}'), member = created(r'/members/\{uid\}');
    if (personal.isEmpty || member.isEmpty) broken('trường không gian cá nhân');
    return RulesCheck._(shapes, (create: keys(block, 'hasOnly'), author: affected('authorEdit'), resolve: affected('resolveEdit'), reattach: affected('reattachEdit'), body: limit('commentBody'), quote: int.parse(quote), id: limit('shortId')), flag, roles('canWrite'), roles('canComment'), roles('canAdmin'), personal, member);
  }

  /// Dùng làm [InMemoryDocStore.defaultCheck].
  String? check(DocWrite w, Map<String, Object?>? before, Map<String, Object?>? after, Map<String, Object?>? Function(String path) read) {
    final p = w.path.split('/');
    if (p.first != 'workspaces') return null;
    if (p.length == 6 && p[2] == 'notes' && p[4] == 'comments') return _checkComment(w, before, after, read(p.sublist(0, 4).join('/')), p[5]);
    if (p.length != 4) return null;
    final shape = _shapes[p[2]];
    if (shape == null) return null; // thư mục và thứ khác: luật chung, không ràng buộc hình dạng
    if (after == null) return before?['purged'] == true || _accountDeleting(p[1], read) ? null : 'chỉ xóa cứng được tài liệu đã xóa hẳn';
    final extra = after.keys.toSet().difference(shape.only);
    if (extra.isNotEmpty) return 'trường ngoài danh sách: ${extra.join(', ')}';
    final missing = shape.all.difference(after.keys.toSet());
    if (missing.isNotEmpty) return 'thiếu trường: ${missing.join(', ')}';
    if (w.data['updatedAt'] is! ServerTimestamp) return 'updatedAt phải là giờ máy chủ';
    if (after['updatedBy'] is! String) return 'thiếu người ghi';
    if (after.containsKey('purged') && after['purged'] is! bool) return 'purged phải là bool';
    for (final k in shape.strings) {
      if (after.containsKey(k) && after[k] is! String) return '$k phải là chuỗi';
    }
    for (final k in shape.lists) {
      if (after.containsKey(k) && after[k] is! List) return '$k phải là mảng';
    }
    if (before == null && after['purged'] == true) return 'không tạo được tài liệu đã xóa';
    if (!shape.cas) return null;
    final revision = after['revision'], bumps = after['lastBumps'], ids = after['opIds'];
    if (revision is! int || bumps is! int || bumps < 1 || bumps > 100 || ids is! List || ids.length > 20) return 'sai casMeta (revision $revision, lastBumps $bumps)';
    if (before?['purged'] == true) return 'tài liệu đã xóa hẳn không sửa được';
    if (format(after) != null) return format(after);
    final old = before == null ? 0 : (before['revision'] as int?) ?? 0;
    return revision == old + bumps ? null : 'revision $old → $revision không khớp lastBumps $bumps';
  }

  /// `accountDeleting(wid)` của Rules: không gian cá nhân và hồ sơ chủ đã đặt cờ xóa tài khoản (không kiểm được AI đang xóa).
  bool _accountDeleting(String wid, Map<String, Object?>? Function(String path) read) =>
      wid.startsWith('p_') && read('users/${wid.substring(2)}')?[_deletionFlag] != null;

  static const _data = ['notes', 'events', 'tasks', 'tags', 'templates', 'eventNotes', 'folders'];

  String? _role(String uid, String wid, Map<String, Object?>? Function(String path) read) => read('workspaces/$wid/members/$uid')?['role'] as String?;

  bool _pendingDelete(String uid, String wid, Map<String, Object?>? Function(String path) read) =>
      wid != 'p_$uid' && (read('workspaces/$wid')?.containsKey('deleteAt') ?? false);

  /// `allow read` của Rules cho tài liệu HOẶC bộ sưu tập [path], người đọc [uid].
  bool canRead(String uid, String path, Map<String, Object?>? Function(String path) read) {
    final p = path.split('/');
    if (p.first == 'users') return p.length >= 2 && p[1] == uid && (p.length == 2 || p[2] == 'memberships');
    if (p.first != 'workspaces' || p.length < 2) return false;
    final wid = p[1], role = _role(uid, wid, read);
    if (p.length == 2) return role != null || wid == 'p_$uid';
    if (p[2] == 'invites' || p[2] == 'audit') return _admins.contains(role);
    if (p.length <= 4) return role != null && (p[2] == 'members' || _data.contains(p[2]));
    return role != null && p[2] == 'notes' && const ['updates', 'snapshots', 'comments'].contains(p[4]);
  }

  /// `allow write` của Rules theo người ghi [uid] (hình dạng tài liệu do [check] lo). [readAfter]: tài liệu sau cả lô. Trả lý do từ chối.
  String? denyWrite(String uid, DocWrite w, Map<String, Object?>? before, Map<String, Object?>? after, Map<String, Object?>? Function(String path) read, Map<String, Object?>? Function(String path) readAfter) {
    final p = w.path.split('/');
    String? allow(bool ok, String why) => ok ? null : why;
    if (p.first == 'users') return allow(p.length == 2 && p[1] == uid, 'chỉ ghi hồ sơ của mình');
    if (p.first != 'workspaces') return 'không ai ghi';
    final wid = p[1], role = _role(uid, wid, read), mine = wid == 'p_$uid';
    final writes = _writers.contains(role) && !_pendingDelete(uid, wid, read);
    final deleting = _accountDeleting(wid, read) && mine;
    bool exactly(Set<String> fields) => after!.length == fields.length && fields.every(after.containsKey);
    if (p.length == 2) {
      if (after == null) return allow(deleting, 'chỉ xóa không gian khi đang xóa tài khoản');
      if (before != null) return allow(mine && {for (final k in {...before.keys, ...after.keys}) if (before[k] != after[k]) k}.difference(const {'name'}).isEmpty, 'chỉ đổi tên không gian của mình');
      return allow(mine && exactly(_personalFields) && after['ownerUid'] == uid && after['plan'] == 'free' && after['kind'] == 'personal' && w.data['createdAt'] is ServerTimestamp && readAfter('workspaces/$wid/members/$uid') != null, 'tạo không gian sai');
    }
    if (p.length == 4 && p[2] == 'members') {
      if (after == null) return allow(deleting && p[3] == uid, 'chỉ gỡ chính mình khi xóa tài khoản');
      return allow(before == null && mine && p[3] == uid && read('workspaces/$wid') == null && readAfter('workspaces/$wid') != null && exactly(_memberFields) && after['role'] == 'owner' && w.data['joinedAt'] is ServerTimestamp, 'không tự thêm, không tự đổi vai');
    }
    if (p.length == 4 && _data.contains(p[2])) {
      if (after == null) return allow(deleting || writes, 'vai ${role ?? 'người ngoài'} không được xóa');
      if (!writes) return 'vai ${role ?? 'người ngoài'} không được ghi';
      return allow(p[2] == 'folders' || after['updatedBy'] == uid, 'updatedBy phải là người ghi');
    }
    if (p.length == 6 && p[2] == 'notes') {
      final note = 'workspaces/$wid/notes/${p[3]}';
      if (after == null) return 'không xóa cứng';
      if (p[4] == 'updates') return allow(before == null && writes, 'không được ghi updates');
      if (p[4] == 'snapshots') return allow(writes && read(note)?['purged'] != true && (before != null || after['by'] == uid), 'không được ghi phiên bản');
      if (p[4] != 'comments') return 'không ai ghi';
      if (!_commenters.contains(role) || _pendingDelete(uid, wid, read)) return 'vai ${role ?? 'người ngoài'} không được bình luận';
      if (before == null) return allow(after['by'] == uid, 'by phải là người ghi');
      if (w.data.containsKey('body') || w.data.containsKey('deleted')) return allow(before['by'] == uid, 'chỉ tác giả sửa lời');
      if (w.data.containsKey('resolvedBy')) return allow(after['resolvedBy'] == null || after['resolvedBy'] == uid, 'resolvedBy phải là người ghi');
      return null;
    }
    return 'không ai ghi';
  }

  String? format(Map<String, Object?> d) => d.containsKey('format') && d['format'] != 'blocksV1' ? 'format lạ' : null;

  String? _checkComment(DocWrite w, Map<String, Object?>? before, Map<String, Object?>? after, Map<String, Object?>? note, String id) {
    final c = _comment;
    if (after == null) return 'không xóa cứng bình luận';
    if (note?['purged'] == true) return 'ghi chú đã xóa hẳn';
    bool short(Object? v) => v is String && v.isNotEmpty && v.length <= c.id;
    bool anchor(Map<String, Object?> d) => short(d['blockId']) && d['quote'] is String && (d['quote']! as String).length <= c.quote;
    bool body(Object? v) => v is String && v.isNotEmpty && v.length <= c.body;
    if (before == null) {
      if (after.keys.toSet().difference(c.create).isNotEmpty || c.create.difference(after.keys.toSet()).isNotEmpty) return 'sai tập trường bình luận: ${after.keys.join(', ')}';
      if (w.data['at'] is! ServerTimestamp) return 'at phải là giờ máy chủ';
      return short(after['threadId']) && anchor(after) && body(after['body']) ? null : 'bình luận sai dạng';
    }
    final changed = {for (final k in {...before.keys, ...after.keys}) if (before[k] != after[k]) k};
    if (changed.difference(c.author).isEmpty && changed.isNotEmpty) {
      if (before['deleted'] == true) return 'bình luận đã xóa';
      if (w.data['editedAt'] is! ServerTimestamp) return 'editedAt phải là giờ máy chủ';
      return (after['deleted'] == true ? after['body'] == '' : body(after['body'])) ? null : 'lời sai dạng';
    }
    if (id != before['threadId']) return 'chỉ bình luận gốc mới đánh dấu hay gắn lại được';
    if (changed.difference(c.resolve).isEmpty) return null;
    if (changed.difference(c.reattach).isEmpty) return anchor(after) ? null : 'neo sai dạng';
    return 'sửa trường không được phép: ${changed.join(', ')}';
  }
}
