import 'dart:convert';
import 'dart:io';

import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rules_user_store.dart';

/// Q395: kho giả mở theo người dùng kiểm quyền theo vai, đúng ma trận `firebase/permissions.json` (Rules và app cùng theo tệp đó).
void main() {
  final matrix = jsonDecode(File('../firebase/permissions.json').readAsStringSync()) as Map<String, Object?>;
  final capabilities = matrix['capabilities']! as Map<String, Object?>;
  bool can(String capability, String role) => (capabilities[capability]! as List).contains(role);

  Future<bool> allowed(Future<Object?> Function() call) async {
    try {
      await call();
      return true;
    } on DocPermissionDenied {
      return false;
    }
  }

  const ws = 'workspaces/w1';
  Map<String, Object?> cas(String uid) => {'revision': 1, 'lastBumps': 1, 'opIds': <Object?>[], 'updatedAt': serverTimestamp, 'updatedBy': uid, 'purged': false};
  Map<String, Object?> comment(String uid) => {'threadId': 'c', 'blockId': 'b', 'quote': 'q', 'by': uid, 'body': 'lời', 'at': serverTimestamp};

  for (final role in ['owner', 'admin', 'editor', 'commenter', 'viewer', 'stranger']) {
    test('$role: đọc, sửa ghi chú, bình luận đúng ma trận quyền', () async {
      final store = InMemoryDocStore();
      await store.seed([
        DocWrite.set(ws, {'name': 'w1', 'kind': 'shared'}),
        if (role != 'stranger') DocWrite.set('$ws/members/u', {'role': role}),
        DocWrite.set('$ws/notes/n', {'title': 'n', ...cas('khac'), 'updatedAt': DateTime.utc(2026)}),
      ]);
      final mine = RulesUserStore(store, 'u');
      final member = can('member', role);

      expect(await allowed(() => mine.get('$ws/notes/n')), member);
      expect(await allowed(() => mine.list('$ws/notes', limit: 10)), member);
      expect(await allowed(() => mine.watch('$ws/notes/n/comments', limit: 10).first), member);
      expect(await allowed(() => mine.commit([DocWrite.set('$ws/tasks/t', {'title': 't', ...cas('u')}, merge: false)])), can('canEdit', role));
      expect(await allowed(() => mine.commit([DocWrite.set('$ws/notes/n/comments/c', comment('u'), merge: false)])), can('canComment', role));
    });
  }

  test('updatedBy và by phải là chính người ghi; không đọc hồ sơ người khác; không tự thêm mình vào không gian', () async {
    final store = InMemoryDocStore();
    await store.seed([
      DocWrite.set(ws, {'name': 'w1', 'kind': 'shared'}),
      DocWrite.set('$ws/members/u', {'role': 'owner'}),
      DocWrite.set('users/khac', {'name': 'K'}),
    ]);
    final mine = RulesUserStore(store, 'u');

    expect(await allowed(() => mine.commit([DocWrite.set('$ws/tasks/t', cas('khac'), merge: false)])), isFalse);
    expect(await allowed(() => mine.commit([DocWrite.set('$ws/notes/n/comments/c', comment('khac'), merge: false)])), isFalse);
    expect(await allowed(() => mine.get('users/khac')), isFalse);
    expect(await allowed(() => RulesUserStore(store, 'la').commit([DocWrite.set('$ws/members/la', {'role': 'owner', 'joinedAt': serverTimestamp})])), isFalse);
  });

  test('tạo không gian cá nhân của chính mình được, mang mã người khác thì không', () async {
    final store = InMemoryDocStore();
    List<DocWrite> create(String wid) => [
          DocWrite.set('workspaces/$wid', {'name': 'Nhà', 'ownerUid': 'u', 'plan': 'free', 'kind': 'personal', 'createdAt': serverTimestamp}, merge: false),
          DocWrite.set('workspaces/$wid/members/u', {'role': 'owner', 'joinedAt': serverTimestamp}, merge: false),
        ];
    expect(await allowed(() => RulesUserStore(store, 'u').commit(create('p_khac'))), isFalse);
    expect(await allowed(() => RulesUserStore(store, 'u').commit(create('p_u'))), isTrue);
  });
}
