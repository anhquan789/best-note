import 'dart:convert';
import 'dart:io';

import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

/// `firebase/permissions.json` mục `personalWorkspace` là nguồn chung của Rules (phương án B) và app: mã không gian, các trường được phép.
void main() {
  final p = (jsonDecode(File('../firebase/permissions.json').readAsStringSync()) as Map<String, dynamic>)['personalWorkspace'] as Map<String, dynamic>;

  test('tiền tố mã không gian của app khớp tệp ma trận', () {
    expect(personalWorkspaceId('abc'), '${p['idPrefix']}abc');
  });

  test('trường tài liệu app ghi khi tạo không gian cá nhân đúng bằng danh sách trường được Rules cho phép', () async {
    final store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
    final ws = (await store.get('workspaces/p_u1'))!, m = (await store.get('workspaces/p_u1/members/u1'))!;
    expect(ws.keys.toSet(), (p['workspaceFields'] as List).toSet());
    expect(m.keys.toSet(), (p['memberFields'] as List).toSet());
    expect(ws['plan'], p['plan']);
    expect(ws['kind'], p['kind']);
    expect(m['role'], p['memberRole']);
  });

  test('tên dài bị cắt đúng giới hạn của Rules; tên rỗng/toàn khoảng trắng bị từ chối trước khi gửi', () async {
    final max = p['nameMaxLength'] as int;
    final store = InMemoryDocStore();
    final gw = FirestoreRemoteGateway(store: store, uid: 'u1');
    await gw.ensurePersonalWorkspace('  ${'x' * (max + 20)}  ');
    expect(((await store.get('workspaces/p_u1'))!['name'] as String).length, max);
    await expectLater(FirestoreRemoteGateway(store: InMemoryDocStore(), uid: 'u2').ensurePersonalWorkspace('   '), throwsArgumentError);
  });

  test('cắt theo đơn vị UTF-16 như Rules `size()`, không chẻ đôi cặp thay thế (emoji)', () async {
    final max = p['nameMaxLength'] as int;
    final store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('😀' * (max + 5));
    final name = (await store.get('workspaces/p_u1'))!['name'] as String;
    expect(name.length, max, reason: 'Rules size() đếm đơn vị UTF-16: 40 emoji = 80');
    expect(name.runes.length, max ~/ 2);
    expect(name.runes.every((r) => r == 0x1F600), true);
    // Tên lẻ đơn vị: không để lại nửa cặp thay thế ở cuối.
    final odd = InMemoryDocStore();
    await FirestoreRemoteGateway(store: odd, uid: 'u2').ensurePersonalWorkspace('a${'😀' * max}');
    final oddName = (await odd.get('workspaces/p_u2'))!['name'] as String;
    expect(oddName.length, max - 1);
    expect(oddName.runes.last, 0x1F600);
  });
}
