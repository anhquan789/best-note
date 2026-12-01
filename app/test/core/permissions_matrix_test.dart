import 'dart:convert';
import 'dart:io';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Khả năng của app (getter trên [WorkspaceRole]) ↔ tên trong `firebase/permissions.json`.
/// Thêm khả năng vào JSON mà không thêm ở đây (hoặc ngược lại) thì test này đỏ.
final dartCapabilities = <String, bool Function(WorkspaceRole)>{
  'member': (_) => true,
  'canComment': (r) => r.canComment,
  'canEdit': (r) => r.canEdit,
  'canAdmin': (r) => r.canAdmin,
  'none': (_) => false,
};

const operations = {'get', 'list', 'create', 'update', 'delete'};

Map<String, dynamic> loadMatrix() => jsonDecode(File('../firebase/permissions.json').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final m = loadMatrix();
  final caps = (m['capabilities'] as Map<String, dynamic>)..remove(r'$comment');
  final collections = (m['collections'] as Map<String, dynamic>);

  test('file ma trận có phiên bản 1 và danh sách vai trò khớp enum của app (cộng người ngoài và khách)', () {
    expect(m['version'], 1);
    expect(m['roles'], [...WorkspaceRole.values.map((r) => r.name), 'stranger', 'anonymous']);
  });

  test('mọi khả năng trong ma trận có bộ kiểm tra bên Dart và ngược lại (thêm một bên mà quên bên kia là đỏ)', () {
    expect(caps.keys.toSet(), dartCapabilities.keys.toSet());
  });

  for (final e in caps.entries) {
    test('khả năng "${e.key}": tập vai trò trong ma trận khớp đúng getter của app', () {
      final fromJson = (e.value as List).cast<String>().toSet();
      final fromApp = {for (final r in WorkspaceRole.values) if (dartCapabilities[e.key]!(r)) r.name};
      expect(fromJson, fromApp);
    });
  }

  test('người ngoài và khách không bao giờ nằm trong tập khả năng nào (chỉ thành viên mới có quyền)', () {
    for (final e in caps.entries) {
      expect((e.value as List).cast<String>(), isNot(contains('stranger')), reason: e.key);
      expect((e.value as List).cast<String>(), isNot(contains('anonymous')), reason: e.key);
    }
  });

  test('phân cấp quyền đơn điệu: canAdmin ⊂ canEdit ⊂ canComment ⊂ member (không ai sửa được mà không bình luận/đọc được)', () {
    Set<String> s(String k) => (caps[k] as List).cast<String>().toSet();
    expect(s('canAdmin').difference(s('canEdit')), isEmpty);
    expect(s('canEdit').difference(s('canComment')), isEmpty);
    expect(s('canComment').difference(s('member')), isEmpty);
  });

  test('mọi thao tác của mọi bộ sưu tập thuộc tập thao tác cho phép và trỏ tới khả năng có thật', () {
    for (final c in collections.entries) {
      final spec = c.value as Map<String, dynamic>;
      expect(spec['path'], isA<String>(), reason: c.key);
      for (final op in spec.keys.where((k) => k != 'path')) {
        expect(operations, contains(op), reason: '${c.key}.$op không phải thao tác hợp lệ');
        expect(caps.keys, contains(spec[op]), reason: '${c.key}.$op trỏ tới khả năng không tồn tại');
      }
    }
  });

  test('thao tác ghi (tạo/sửa/xóa) không bao giờ rộng hơn thao tác đọc của cùng bộ sưu tập', () {
    Set<String> roles(String cap) => (caps[cap] as List).cast<String>().toSet();
    for (final c in collections.entries) {
      final spec = c.value as Map<String, dynamic>;
      if (!spec.containsKey('get')) continue;
      final read = roles(spec['get'] as String);
      for (final op in ['create', 'update', 'delete']) {
        if (!spec.containsKey(op)) continue;
        expect(roles(spec[op] as String).difference(read), isEmpty, reason: '${c.key}.$op cho phép người không đọc được');
      }
    }
  });

  test('các hàm quyền của app: bảng kiểm tra theo vai trò (canComment mới: từ Người bình luận trở lên)', () {
    final byRole = {for (final r in WorkspaceRole.values) r: (r.canComment, r.canEdit, r.canAdmin)};
    expect(byRole[WorkspaceRole.owner], (true, true, true));
    expect(byRole[WorkspaceRole.admin], (true, true, true));
    expect(byRole[WorkspaceRole.editor], (true, true, false));
    expect(byRole[WorkspaceRole.commenter], (true, false, false));
    expect(byRole[WorkspaceRole.viewer], (false, false, false));
  });
}
