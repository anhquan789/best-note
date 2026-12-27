@Tags(['emulator'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_workspace_repository.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/local/local_workspace_admin_repository.dart';
import 'package:best_note/data/local/local_workspace_store.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:best_note/data/share/share_links.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:best_note/data/workspace/cloud_invites.dart';
import 'package:best_note/data/workspace/cloud_workspace_repositories.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import '../../support/emulator_functions_gateway.dart';

/// Q368: hub gặp việc xảy ra GIỮA lúc kéo, với Rules (và Functions) thật: bị gỡ thì xóa ngay trong lượt; Rules từ chối tạm thì giữ nguyên.
final _at = DateTime.utc(2026, 12, 20, 9);

/// Kho Emulator chen được một việc trước trang ghi chú thứ hai.
class _Store extends EmulatorDocStore {
  _Store({required String uid, super.project}) : super(asUid: uid);
  Future<void> Function()? beforeSecondPage;
  var _pages = 0;

  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) async {
    if (collectionPath.endsWith('/notes') && !collectionPath.startsWith('workspaces/p_') && ++_pages == 2) await beforeSecondPage?.call();
    return super.pageByUpdated(collectionPath, after: after, limit: limit);
  }
}

class _NoMembers implements MembersRepository {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

AppDatabase _db(String uid) {
  final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$uid');
  addTearDown(db.close);
  return db;
}

/// Ghi [n] ghi chú vào không gian [wid] bằng quyền quản trị Emulator (đủ để lượt kéo có nhiều trang).
Future<void> _notes(EmulatorDocStore admin, String wid, String uid, int n) async {
  for (var from = 0; from < n; from += 100) {
    await admin.commit([
      for (var i = from; i < n && i < from + 100; i++)
        DocWrite.set('workspaces/$wid/notes/n${i.toString().padLeft(4, '0')}', {'title': 'Nhóm $i', 'folderId': '', 'blocks': <Object?>[], 'revision': 1, 'lastBumps': 1, 'opIds': <Object?>[], 'format': 'blocksV1', 'purged': false, 'updatedAt': serverTimestamp, 'updatedBy': uid}, merge: false),
    ]);
  }
}

Future<int> _count(AppDatabase db, String wid) async => (await AppDatabase.view(db, wid).notes.listActive()).length;

Future<void> _unsent(AppDatabase db, String wid) => OutboxRecorder(AppDatabase.view(db, wid), now: () => _at, newOpId: () => 'chua-gui').record(entity: 'note', entityId: 'moi', kind: OutboxKind.create, payload: {'id': 'moi', 'title': 'chưa gửi', 'folderId': '', 'blocks': <Object?>[]}, baseRevision: 0);

/// Nạp Security Rules cho một project riêng của Emulator (không đụng project mà các test khác đang dùng).
Future<void> _loadRules(String project, String rules) async {
  HttpOverrides.global = null;
  final client = HttpClient();
  final req = await client.putUrl(Uri.parse('http://$emulatorHost/emulator/v1/projects/$project:securityRules'));
  req.headers.contentType = ContentType.json;
  req.write(jsonEncode({'rules': {'files': [{'content': rules}]}}));
  final res = await req.close();
  final body = await utf8.decodeStream(res);
  client.close();
  if (res.statusCode != 200) throw StateError('nạp rules: ${res.statusCode} $body');
}

const _denyAll = "rules_version = '2'; service cloud.firestore { match /databases/{database}/documents { match /{document=**} { allow read, write: if false; } } }";

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('bị gỡ (Functions thật) giữa lúc kéo: dữ liệu máy của nhóm bị xóa ngay trong lượt đó', () async {
    final run = DateTime.now().microsecondsSinceEpoch;
    final a = 'qa$run', b = 'qb$run';
    final admin = EmulatorDocStore();
    CloudWorkspaceAdminRepository repo(String uid) => CloudWorkspaceAdminRepository(
          local: LocalWorkspaceAdminRepository(const LocalWorkspaceStore(null)),
          store: EmulatorDocStore(asUid: uid),
          functions: EmulatorFunctionsGateway(uid: uid, name: 'Lan'),
          uid: uid,
          wipe: (_) async {},
          now: DateTime.now,
        );
    final wid = await repo(a).create('Nhóm Q368');
    final links = CloudShareLinkGateway(store: EmulatorDocStore(asUid: a), functions: EmulatorFunctionsGateway(uid: a), wid: wid, now: DateTime.now);
    final issued = await links.issue(kind: LinkKind.invite, targetId: 'workspace', role: WorkspaceRole.editor, ttl: const Duration(days: 1));
    await CloudInviteRepository(local: FakeWorkspaceRepository(), functions: EmulatorFunctionsGateway(uid: b, name: 'Bình'), onJoined: () async {}).acceptInvite(issued.token);
    await _notes(admin, wid, a, 450);

    final db = _db(b), store = _Store(uid: b);
    var loadedBeforeKick = 0;
    store.beforeSecondPage = () async {
      loadedBeforeKick = await _count(db, wid);
      await _unsent(db, wid);
      await CloudMembersRepository(store: EmulatorDocStore(asUid: a), functions: EmulatorFunctionsGateway(uid: a), wid: wid, local: _NoMembers()).remove(b);
    };
    final told = <String>[];
    final report = await WorkspaceSyncHub(base: db, store: store, uid: b, now: () => _at, beforePurge: told.add).syncAll();

    expect(loadedBeforeKick, 200, reason: 'đã kéo được một trang trước khi bị gỡ');
    expect(report.purged, [wid]);
    expect(told, [wid]);
    expect(report.unsentLost, 1);
    expect(report.failed, isEmpty);
    expect(await db.knownWorkspaceIds(), isNot(contains(wid)));
  }, skip: functionsEmulatorSkipReason, timeout: const Timeout(Duration(minutes: 3)));

  for (final (name, rules) in [('mọi thứ bị từ chối', _denyAll), ('chỉ nội dung không gian bị từ chối', null)]) {
    test('Rules từ chối tạm giữa lúc kéo ($name): giữ nguyên dữ liệu và thao tác chờ; hết thì kéo tiếp', () async {
      final run = DateTime.now().microsecondsSinceEpoch;
      final project = 'demo-q368-$run', uid = 'u$run', wid = 'w$run';
      final real = File('../firebase/firestore.rules').readAsStringSync();
      await _loadRules(project, real);
      final admin = EmulatorDocStore(project: project);
      await admin.commit([
        DocWrite.set('workspaces/$wid', {'name': 'Nhóm', 'ownerUid': 'chu', 'plan': 'free', 'kind': 'shared', 'memberCount': 2, 'createdAt': _at}, merge: false),
        DocWrite.set('workspaces/$wid/members/$uid', {'role': 'editor', 'joinedAt': _at}, merge: false),
        DocWrite.set('users/$uid/memberships/$wid', {'wid': wid, 'role': 'editor'}, merge: false),
      ]);
      await _notes(admin, wid, 'chu', 450);
      // Chỉ chặn nội dung: danh sách và tài liệu thành viên vẫn đọc được.
      final onlyContent = real.replaceFirst('allow read: if isMember(wid);\n        allow create: if canWrite(wid) && noteShape', 'allow read: if false;\n        allow create: if canWrite(wid) && noteShape');
      expect(onlyContent, isNot(real), reason: 'luật đọc ghi chú đã đổi chỗ: sửa lại phép thay thế');

      final db = _db(uid), store = _Store(uid: uid, project: project);
      store.beforeSecondPage = () async {
        await _unsent(db, wid);
        await _loadRules(project, rules ?? onlyContent);
      };
      WorkspaceSyncHub hub() => WorkspaceSyncHub(base: db, store: store, uid: uid, now: () => _at);
      final report = await hub().syncAll();

      expect(report.purged, isEmpty);
      expect(report.failed.keys, [wid]);
      expect(report.failed[wid], isA<DocPermissionDenied>());
      expect(await _count(db, wid), 200);
      expect((await AppDatabase.view(db, wid).outbox.counts()).pending, 1);

      await _loadRules(project, real);
      store.beforeSecondPage = null;
      final again = await hub().syncAll();
      expect(again.failed, isEmpty);
      expect(again.purged, isEmpty);
      expect(await _count(db, wid), 451, reason: '450 của nhóm và ghi chú tạo trong lúc bị từ chối');
    }, skip: emulatorSkipReason, timeout: const Timeout(Duration(minutes: 3)));
  }
}
