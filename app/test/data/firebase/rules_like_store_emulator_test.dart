@Tags(['emulator'])
library;

import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import '../../support/rules_check.dart';
import '../../support/rules_user_store.dart';

/// Q393: cùng một loạt lần ghi thì kho giả (kiểm bằng [RulesCheck]) và Rules thật trên Emulator cùng cho hoặc cùng từ chối.
void main() {
  test('kho giả và Rules thật cùng cho, cùng từ chối', () async {
    final uid = 'q393${DateTime.now().microsecondsSinceEpoch}';
    final ws = 'workspaces/p_$uid';
    final admin = EmulatorDocStore();
    final real = EmulatorDocStore(asUid: uid);
    final fake = InMemoryDocStore(checked: false);
    final check = RulesCheck.load().check;
    addTearDown(() {
      admin.close();
      real.close();
    });

    Future<void> seed(List<DocWrite> writes) async {
      await admin.commit(writes);
      await fake.seed(writes);
    }

    await seed([
      DocWrite.set('users/$uid', {'name': 'Lan'}, merge: false),
      DocWrite.set(ws, {'name': 'Nhà', 'ownerUid': uid, 'plan': 'free', 'kind': 'personal'}, merge: false),
      DocWrite.set('$ws/members/$uid', {'role': 'owner'}, merge: false),
    ]);

    var allowed = 0, denied = 0;
    final differences = <String>[];
    Future<void> step(String label, DocWrite w) async {
      var realOk = true;
      try {
        await real.commit([w]);
      } on DocPermissionDenied {
        realOk = false;
      }
      final before = await fake.get(w.path);
      final after = w.isDelete
          ? null
          : <String, Object?>{if (w.merge) ...?before, for (final e in w.data.entries) e.key: e.value is ServerTimestamp ? DateTime.now().toUtc() : e.value};
      final docs = <String, Map<String, Object?>?>{
        for (final p in [w.path.split('/').take(4).join('/'), 'users/$uid']) p: await fake.get(p),
      };
      final refusal = check(w, before, after, (p) => docs[p]);
      if (realOk) {
        allowed++;
        await fake.seed([w]);
      } else {
        denied++;
      }
      if (realOk != (refusal == null)) differences.add('$label: Rules thật ${realOk ? "cho" : "từ chối"}, kho giả ${refusal ?? "cho"}');
    }

    Map<String, Object?> stamp() => {'updatedAt': serverTimestamp, 'updatedBy': uid};
    Map<String, Object?> cas(int revision, {int bumps = 1, int ids = 1}) =>
        {'revision': revision, 'lastBumps': bumps, 'opIds': [for (var i = 0; i < ids; i++) 'op$revision-$i'], 'purged': false, ...stamp()};

    // Ghi chú, sự kiện, việc: có casMeta.
    for (final (collection, base) in <(String, Map<String, Object?>)>[
      ('notes', {'title': 'n', 'blocks': <Object?>[], 'format': 'blocksV1'}),
      ('events', {'title': 'e', 'allDay': true, 'startDate': '2026-12-28'}),
      ('tasks', {'title': 't', 'done': false}),
    ]) {
      final path = '$ws/$collection/a';
      DocWrite set(Map<String, Object?> d, {bool merge = true}) => DocWrite.set(path, d, merge: merge);
      await step('$collection tạo thiếu casMeta', set({...base, ...stamp()}, merge: false));
      await step('$collection tạo ở trạng thái đã xóa', set({...base, ...cas(1), 'purged': true}, merge: false));
      await step('$collection tạo hợp lệ', set({...base, ...cas(1)}, merge: false));
      await step('$collection trường lạ', set({'la': 1, ...cas(2)}));
      await step('$collection tên không phải chuỗi', set({'title': 5, ...cas(2)}));
      await step('$collection revision nhảy', set({'title': 'x', ...cas(5)}));
      await step('$collection 101 lần sửa', set({'title': 'x', ...cas(102, bumps: 101)}));
      await step('$collection 21 mã thao tác', set({'title': 'x', ...cas(2, ids: 21)}));
      await step('$collection giờ máy khách', set({'title': 'x', ...cas(2), 'updatedAt': DateTime.utc(2026)}));
      await step('$collection người ghi khác', set({'title': 'x', ...cas(2), 'updatedBy': 1}));
      await step('$collection purged không phải bool', set({'title': 'x', ...cas(2), 'purged': 'có'}));
      await step('$collection gộp 100 lần', set({'title': 'x', ...cas(101, bumps: 100)}));
      await step('$collection xóa cứng khi chưa xóa hẳn', DocWrite.delete(path));
      await step('$collection xóa hẳn', set({...cas(102), 'purged': true}));
      await step('$collection sửa sau khi xóa hẳn', set({'title': 'lại', ...cas(103)}));
      await step('$collection xóa cứng sau khi xóa hẳn', DocWrite.delete(path));
    }
    await step('ghi chú định dạng lạ', DocWrite.set('$ws/notes/f', {'format': 'khac', ...cas(1)}, merge: false));
    await step('ghi chú blocks không phải mảng', DocWrite.set('$ws/notes/f', {'blocks': 'x', ...cas(1)}, merge: false));

    // Thẻ, mẫu, liên kết: chỉ tem.
    for (final (collection, base, text) in <(String, Map<String, Object?>, String)>[
      ('tags', {'name': 'g', 'colorIndex': 1}, 'name'),
      ('templates', {'name': 'm', 'blocks': <Object?>[]}, 'name'),
      ('eventNotes', {'eventId': 'e', 'noteId': 'n', 'occurrenceUtc': null}, 'noteId'),
    ]) {
      final path = '$ws/$collection/a';
      DocWrite set(Map<String, Object?> d, {bool merge = true}) => DocWrite.set(path, d, merge: merge);
      await step('$collection thiếu tem', set(base, merge: false));
      await step('$collection tạo hợp lệ', set({...base, 'purged': false, ...stamp()}, merge: false));
      await step('$collection trường lạ', set({'revision': 1, ...stamp()}));
      await step('$collection sai kiểu', set({text: 5, ...stamp()}));
      await step('$collection giờ máy khách', set({'updatedAt': DateTime.utc(2026), 'updatedBy': uid}));
      await step('$collection sửa hợp lệ', set({text: 'mới', ...stamp()}));
      await step('$collection xóa cứng khi chưa xóa hẳn', DocWrite.delete(path));
      await step('$collection xóa hẳn', set({'purged': true, ...stamp()}));
      await step('$collection xóa cứng sau khi xóa hẳn', DocWrite.delete(path));
    }
    await step('thư mục hình dạng tùy ý', DocWrite.set('$ws/folders/a', {'gi': 1}, merge: false));

    // Bình luận.
    await step('ghi chú cho bình luận', DocWrite.set('$ws/notes/c', {'title': 'c', ...cas(1)}, merge: false));
    final root = '$ws/notes/c/comments/r';
    final reply = '$ws/notes/c/comments/s';
    Map<String, Object?> comment() => {'threadId': 'r', 'blockId': 'b', 'quote': 'q', 'by': uid, 'body': 'lời', 'at': serverTimestamp};
    await step('bình luận thừa trường', DocWrite.set(root, {...comment(), 'la': 1}, merge: false));
    await step('bình luận rỗng', DocWrite.set(root, {...comment(), 'body': ''}, merge: false));
    await step('bình luận giờ máy khách', DocWrite.set(root, {...comment(), 'at': DateTime.utc(2026)}, merge: false));
    await step('bình luận gốc', DocWrite.set(root, comment(), merge: false));
    await step('trả lời', DocWrite.set(reply, comment(), merge: false));
    await step('sửa lời', DocWrite.set(root, {'body': 'mới', 'editedAt': serverTimestamp}));
    await step('sửa lời không có giờ', DocWrite.set(reply, {'body': 'mới'}));
    await step('sửa đoạn trích người viết', DocWrite.set(root, {'by': 'khac'}));
    await step('trả lời đánh dấu xong', DocWrite.set(reply, {'resolved': true, 'resolvedBy': uid, 'resolvedAt': serverTimestamp}));
    await step('gốc đánh dấu xong', DocWrite.set(root, {'resolved': true, 'resolvedBy': uid, 'resolvedAt': serverTimestamp}));
    await step('gắn lại khối', DocWrite.set(root, {'blockId': 'b2', 'quote': 'q2'}));
    await step('xóa mềm', DocWrite.set(reply, {'body': '', 'deleted': true, 'editedAt': serverTimestamp}));
    await step('sửa sau khi xóa mềm', DocWrite.set(reply, {'body': 'lại', 'deleted': false, 'editedAt': serverTimestamp}));
    await step('xóa cứng bình luận', DocWrite.delete(root));
    await step('xóa hẳn ghi chú', DocWrite.set('$ws/notes/c', {...cas(2), 'purged': true}));
    await step('bình luận vào ghi chú đã xóa hẳn', DocWrite.set('$ws/notes/c/comments/t', comment(), merge: false));

    // Xóa tài khoản: đặt cờ rồi mới xóa cứng được tài liệu còn sống.
    await step('tạo việc còn sống', DocWrite.set('$ws/tasks/z', {'title': 'z', ...cas(1)}, merge: false));
    await step('xóa cứng trước khi có cờ', DocWrite.delete('$ws/tasks/z'));
    await seed([DocWrite.set('users/$uid', {'deletionRequestedAt': DateTime.utc(2026)})]);
    await step('xóa cứng khi đang xóa tài khoản', DocWrite.delete('$ws/tasks/z'));

    expect(differences, isEmpty);
    expect(allowed, greaterThan(20), reason: 'bài không được rỗng: phải có nhiều lần ghi được cho');
    expect(denied, greaterThan(40));
  }, skip: emulatorSkipReason);

  test('theo vai (chủ, người sửa, người xem, người ngoài): kho giả theo người dùng và Rules thật cùng cho, cùng từ chối', () async {
    final run = 'q395${DateTime.now().microsecondsSinceEpoch}';
    final ws = 'workspaces/$run';
    final admin = EmulatorDocStore();
    final fake = InMemoryDocStore();
    final opened = <EmulatorDocStore>[];
    addTearDown(() {
      admin.close();
      for (final s in opened) {
        s.close();
      }
    });
    Future<void> seed(List<DocWrite> writes) async {
      await admin.commit(writes);
      await fake.seed(writes);
    }

    final roles = {'owner': '$run-o', 'editor': '$run-e', 'commenter': '$run-c', 'viewer': '$run-v', 'stranger': '$run-s'};
    await seed([
      DocWrite.set(ws, {'name': 'chung', 'ownerUid': roles['owner'], 'plan': 'free', 'kind': 'shared'}, merge: false),
      for (final MapEntry(key: role, value: uid) in roles.entries)
        if (role != 'stranger') DocWrite.set('$ws/members/$uid', {'role': role}, merge: false),
      DocWrite.set('users/${roles['owner']}', {'name': 'Chủ'}, merge: false),
    ]);

    var allowed = 0, denied = 0;
    final differences = <String>[];
    for (final MapEntry(key: role, value: uid) in roles.entries) {
      final real = EmulatorDocStore(asUid: uid);
      opened.add(real);
      final mine = RulesUserStore(fake, uid);
      Future<void> step(String label, Future<Object?> Function(DocStore s) call) async {
        Future<bool> ok(DocStore s) async {
          try {
            await call(s);
            return true;
          } on DocPermissionDenied {
            return false;
          }
        }

        final r = await ok(real), f = await ok(mine);
        r ? allowed++ : denied++;
        if (r != f) differences.add('$role $label: Rules thật ${r ? "cho" : "từ chối"}, kho giả ${f ? "cho" : "từ chối"}');
      }

      Map<String, Object?> cas(int revision, String by) => {'revision': revision, 'lastBumps': 1, 'opIds': <Object?>[], 'updatedAt': serverTimestamp, 'updatedBy': by, 'purged': false};
      Map<String, Object?> comment(String thread, String by) => {'threadId': thread, 'blockId': 'b', 'quote': 'q', 'by': by, 'body': 'lời', 'at': serverTimestamp};
      final note = '$ws/notes/n-$role';
      await seed([
        DocWrite.set(note, {'title': 'n', ...cas(1, 'x'), 'updatedAt': DateTime.utc(2026)}, merge: false),
        DocWrite.set('$note/comments/khac', {...comment('khac', 'x'), 'at': DateTime.utc(2026)}, merge: false),
      ]);
      await step('đọc không gian', (s) => s.get(ws));
      await step('đọc ghi chú', (s) => s.get(note));
      await step('liệt kê ghi chú', (s) => s.list('$ws/notes', limit: 10));
      await step('đọc thành viên', (s) => s.list('$ws/members', limit: 10));
      await step('đọc lời mời', (s) => s.list('$ws/invites', limit: 10));
      await step('đọc hồ sơ chủ', (s) => s.get('users/${roles['owner']}'));
      await step('sửa ghi chú', (s) => s.commit([DocWrite.set(note, {'title': 'mới', ...cas(2, uid)})]));
      await step('ghi tên người khác', (s) => s.commit([DocWrite.set('$ws/tasks/t-$role', cas(1, 'x'), merge: false)]));
      await step('tạo việc', (s) => s.commit([DocWrite.set('$ws/tasks/t-$role', cas(1, uid), merge: false)]));
      await step('tạo thẻ', (s) => s.commit([DocWrite.set('$ws/tags/g-$role', {'name': 'g', 'updatedAt': serverTimestamp, 'updatedBy': uid}, merge: false)]));
      await step('tạo thư mục', (s) => s.commit([DocWrite.set('$ws/folders/f-$role', {'name': 'f'}, merge: false)]));
      await step('bình luận', (s) => s.commit([DocWrite.set('$note/comments/$role', comment(role, uid), merge: false)]));
      await step('bình luận tên người khác', (s) => s.commit([DocWrite.set('$note/comments/$role-x', comment('$role-x', 'x'), merge: false)]));
      await step('sửa lời người khác', (s) => s.commit([DocWrite.set('$note/comments/khac', {'body': 'đổi', 'editedAt': serverTimestamp})]));
      await step('đánh dấu xong', (s) => s.commit([DocWrite.set('$note/comments/khac', {'resolvedBy': uid, 'resolvedAt': serverTimestamp})]));
      await step('đánh dấu xong hộ người khác', (s) => s.commit([DocWrite.set('$note/comments/khac', {'resolvedBy': 'x', 'resolvedAt': serverTimestamp})]));
      await step('tự đổi vai', (s) => s.commit([DocWrite.set('$ws/members/$uid', {'role': 'owner'})]));
    }

    expect(differences, isEmpty);
    expect(allowed, greaterThan(25));
    expect(denied, greaterThan(35));
  }, skip: emulatorSkipReason);
}
