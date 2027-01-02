
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/prefs.dart' show sharedPreferencesProvider;
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/providers/workspace_guard_providers.dart';
import 'package:best_note/data/providers/workspace_peers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/db_helper.dart';

Member _m(String id, String name) => Member(id: id, name: name, initial: name.isEmpty ? '?' : name[0], colorIndex: 1, role: WorkspaceRole.editor, email: '$id@example.com');

class _Server extends FakeMembersRepository {
  List<Member> members = [];
  bool down = false;

  @override
  Future<List<Member>> load() async {
    if (down) throw Exception('offline');
    return [...members];
  }
}

class _Ws extends CurrentWorkspaceIdNotifier {
  _Ws(this.id);
  final String id;
  @override
  String build() => id;
}

NoteRecord _note(String id, String author) => NoteRecord(doc: NoteDocument(id: id, title: id, blocks: const []), updatedAt: t0, authorId: author);

/// Q385: mở app KHÔNG có mạng ở không gian chung vẫn hiện đúng tên lần cuối đã biết; mỗi không gian và mỗi tài khoản một danh sách riêng;
/// quên khi rời hoặc bị gỡ; ghi chú, bình luận, lịch sử, thùng rác dùng chung một nguồn; không lưu email.
void main() {
  late SharedPreferences prefs;
  late AppDatabase db;
  final server = _Server();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = memoryDb();
    server
      ..members = [_m('b', 'Binh Tran'), _m('c', '')]
      ..down = false;
    for (final n in [_note('nb', 'b'), _note('nc', 'c'), _note('nd', 'd')]) {
      await db.notes.upsert(n);
    }
  });

  /// Một lần mở app: cùng prefs và DB, có hay không có mạng.
  ProviderContainer session({String wid = 'w1', String uid = 'a', bool notes = true}) {
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      appDatabaseProvider.overrideWithValue(db),
      sharedPreferencesProvider.overrideWithValue(prefs),
      currentUserIdProvider.overrideWithValue(uid),
      cloudAdminUidProvider.overrideWithValue(uid),
      currentWorkspaceIdProvider.overrideWith(() => _Ws(wid)),
      membersRepositoryProvider.overrideWithValue(server),
    ]);
    addTearDown(c.dispose);
    if (notes) c.listen(notesProvider, (_, _) {});
    return c;
  }

  Future<void> idle() => Future<void>.delayed(const Duration(milliseconds: 80));
  Future<Map<String, NoteUserView>> authors(ProviderContainer c) async => {
        for (final n in (await c.read(notesProvider.future)).notes) n.id: NoteUserView(n.by.name, n.by.isUnknown, n.by.isFormer),
      };

  /// Mở app có mạng, đợi biết tên, rồi tắt app.
  Future<void> online({String wid = 'w1', String uid = 'a'}) async {
    final c = session(wid: wid, uid: uid);
    await authors(c);
    await idle();
    expect((await authors(c))['nb']!.name, 'Binh Tran', reason: 'có mạng thì biết tên');
    c.dispose();
  }

  test('lần sau mở KHÔNG có mạng: vẫn hiện tên lần cuối đã biết; người chưa từng gặp thì để trống, không bảo là thành viên cũ', () async {
    await online();
    server.down = true;
    final c = session();
    var by = await authors(c);
    await idle();
    by = await authors(c);
    expect(by['nb']!.name, 'Binh Tran');
    expect(by['nc']!.unknown, isFalse, reason: 'thành viên chưa đặt tên vẫn là thành viên đã biết');
    expect(by['nd']!.unknown, isTrue);
    expect(by['nd']!.former, isFalse);
  });

  test('mỗi không gian và mỗi tài khoản một danh sách riêng', () async {
    await online();
    server.down = true;
    expect((await authors(session(wid: 'w2'))).values.every((u) => u.unknown), isTrue, reason: 'không gian khác không dùng chung');
    expect((await authors(session(uid: 'z'))).values.every((u) => u.unknown), isTrue, reason: 'tài khoản khác không dùng chung');
  });

  test('không lưu email vào máy', () async {
    await online();
    final dump = prefs.getKeys().where((k) => k.startsWith('peers.')).map((k) => '${prefs.get(k)}').join();
    expect(dump, isNotEmpty);
    expect(dump, isNot(contains('@')));
  });

  test('bị gỡ hoặc rời: danh sách đã nhớ bị xóa', () async {
    await online();
    final c = session(notes: false); // đã bị gỡ thì không còn mở danh sách ghi chú của nơi đó
    c.read(lostWorkspaceIdsProvider.notifier).add('w1');
    await idle();
    expect(prefs.getKeys().where((k) => k.startsWith('peers.')), isEmpty);
    server.down = true;
    expect((await authors(session())).values.every((u) => u.unknown), isTrue);
  });

  test('bình luận, lịch sử, thùng rác dùng chung một nguồn: mất mạng vẫn có tên; chưa biết thì chưa khẳng định đã rời', () async {
    await online();
    server.down = true;
    final c = session();
    c.listen(authorDirectoryProvider, (_, _) {});
    await idle();
    final d = c.read(authorDirectoryProvider);
    expect(d.members['b']?.name, 'Binh Tran');
    expect(d.sure, isFalse, reason: 'danh sách đã nhớ có thể cũ: người vắng mặt chưa chắc đã rời');
    server.down = false;
    final c2 = session();
    c2.listen(authorDirectoryProvider, (_, _) {});
    await c2.read(membersProvider.future);
    await idle();
    expect(c2.read(authorDirectoryProvider).sure, isTrue, reason: 'có danh sách mới từ máy chủ thì vắng mặt nghĩa là đã rời');
  });
}

class NoteUserView {
  NoteUserView(this.name, this.unknown, this.former);
  final String name;
  final bool unknown, former;
}
