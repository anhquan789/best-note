import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

Member _m(String id, String name) => Member(id: id, name: name, initial: name[0], colorIndex: 1, role: WorkspaceRole.editor);

/// Danh sách thành viên trên máy chủ, trả khi test cho phép; đếm số lần đọc.
class _Server extends FakeMembersRepository {
  List<Member> members = [];
  Completer<void>? gate;
  bool down = false;
  int reads = 0;

  @override
  Future<List<Member>> load() async {
    reads++;
    await gate?.future;
    if (down) throw Exception('offline');
    return [...members];
  }
}

class _W1 extends CurrentWorkspaceIdNotifier {
  @override
  String build() => 'w1';
}

/// Không gian chung (#793): tên tác giả lấy ở máy chủ, nhưng danh sách ghi chú không được chờ máy chủ, không đọc lại ở mỗi lần ghi,
/// và khi chưa biết thì không khẳng định ai là "Thành viên cũ".
void main() {
  late AppDatabase db;
  late _Server server;
  late ProviderContainer c;

  setUp(() async {
    db = memoryDb();
    server = _Server()..members = [_m('b', 'Binh Tran')];
    await db.notes.upsert(_note('nb', 'b'));
    await db.notes.upsert(_note('nd', 'd'));
    c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      appDatabaseProvider.overrideWithValue(db),
      currentUserIdProvider.overrideWithValue('a'),
      cloudAdminUidProvider.overrideWithValue('a'),
      currentWorkspaceIdProvider.overrideWith(_W1.new),
      membersRepositoryProvider.overrideWithValue(server),
    ]);
    addTearDown(c.dispose);
    c.listen(notesProvider, (_, _) {});
  });

  Future<Map<String, NoteUser>> authors() async => {for (final n in (await c.read(notesProvider.future)).notes) n.id: n.by};
  Future<void> idle() => Future<void>.delayed(const Duration(milliseconds: 60));

  test('máy chủ chưa trả lời: danh sách vẫn mở ngay, chưa khẳng định ai là thành viên cũ; có trả lời thì tự hiện tên', () async {
    server.gate = Completer();
    var by = await authors().timeout(const Duration(seconds: 2));
    expect([by['nb']!.isUnknown, by['nd']!.isUnknown, by['nb']!.isFormer], [true, true, false]);
    server.gate!.complete();
    await idle();
    by = await authors();
    expect([by['nb']!.name, by['nd']!.isFormer], ['Binh Tran', true]);
  });

  test('ghi nhiều lần không đọc lại danh sách thành viên', () async {
    await authors();
    await idle();
    for (var i = 0; i < 5; i++) {
      c.invalidate(notesProvider);
      await authors();
      await idle();
    }
    expect(server.reads, 1);
  });

  test('thành viên mới vào viết ghi chú đầu tiên: hỏi lại máy chủ rồi hiện tên, không hiện thành viên cũ', () async {
    await authors();
    await idle();
    server.members = [...server.members, _m('e', 'Eri')];
    await db.notes.upsert(_note('ne', 'e'));
    c.invalidate(notesProvider);
    expect((await authors())['ne']!.isFormer, isFalse);
    await idle();
    expect((await authors())['ne']!.name, 'Eri');
  });

  test('mất mạng: không ai bị hiện là thành viên cũ; có mạng lại thì hiện tên', () async {
    server.down = true;
    await authors();
    await idle();
    expect((await authors())['nb']!.isUnknown, isTrue);
    server.down = false;
    c.invalidate(notesProvider);
    await authors();
    await idle();
    expect((await authors())['nb']!.name, 'Binh Tran');
  });
}

NoteRecord _note(String id, String author) => NoteRecord(doc: NoteDocument(id: id, title: id, blocks: const []), updatedAt: t0, authorId: author);
