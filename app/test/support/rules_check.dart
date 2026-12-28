import 'dart:io';

import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';

/// Phần của `firebase/firestore.rules` mà kho giả áp được (Q393): hình dạng tài liệu, kiểu dữ liệu, `casMeta`, tài liệu đã xóa hẳn. KHÔNG áp
/// quyền theo vai và người dùng (kho không biết ai đang ghi). Danh sách trường ĐỌC THẲNG từ tệp Rules: đổi Rules là phép kiểm đổi theo; Rules
/// đổi cách viết làm không đọc được thì [load] ném, không lặng lẽ bỏ kiểm.
class RulesCheck {
  RulesCheck._(this._shapes, this._comment, this._deletionFlag);

  /// Bộ sưu tập con của không gian → (trường cho phép, trường bắt buộc, có `casMeta`).
  final Map<String, ({Set<String> only, Set<String> all, bool cas, Set<String> strings, Set<String> lists})> _shapes;
  final ({Set<String> create, Set<String> author, Set<String> resolve, Set<String> reattach, int body, int quote, int id}) _comment;

  final String _deletionFlag;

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
    return RulesCheck._(shapes, (create: keys(block, 'hasOnly'), author: affected('authorEdit'), resolve: affected('resolveEdit'), reattach: affected('reattachEdit'), body: limit('commentBody'), quote: int.parse(quote), id: limit('shortId')), flag);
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
