import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/comments/cloud_comments_repository.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_comments_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/comments_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/sync_providers.dart' show docStoreProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/features/sync/sync_text.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Ws extends CurrentWorkspaceIdNotifier {
  _Ws(this.id);
  final String id;
  @override
  String build() => id;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> container({required String? uid, required String wid, bool release = true}) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase(NativeDatabase.memory(), workspaceId: wid);
    addTearDown(db.close);
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      releaseModeProvider.overrideWithValue(release),
      cloudAdminUidProvider.overrideWithValue(uid),
      currentWorkspaceIdProvider.overrideWith(() => _Ws(wid)),
      docStoreProvider.overrideWithValue(InMemoryDocStore()),
      appDatabaseProvider.overrideWithValue(db),
      baseDatabaseProvider.overrideWithValue(db),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  test('tài khoản thật ở không gian chung dùng cổng máy chủ', () async {
    final repo = (await container(uid: 'u1', wid: 'wabc')).read(commentsRepositoryProvider);
    expect(repo, isA<CloudCommentsRepository>().having((r) => r.wid, 'wid', 'wabc').having((r) => r.uid, 'uid', 'u1'));
  });

  test('không gian cá nhân: chưa hỗ trợ (cả local-ws lẫn p_<uid>)', () async {
    for (final wid in ['local-ws', 'p_u1']) {
      expect((await container(uid: 'u1', wid: wid)).read(commentsRepositoryProvider), isNull, reason: wid);
    }
  });

  test('không có máy chủ: release không có cổng, debug dùng bản giả', () async {
    expect((await container(uid: null, wid: 'wabc')).read(commentsRepositoryProvider), isNull);
    expect((await container(uid: null, wid: 'wabc', release: false)).read(commentsRepositoryProvider), isA<FakeCommentsRepository>());
  });

  test('Trung tâm đồng bộ: thao tác bình luận hiện đúng loại và chính lời đã viết', () {
    final l = lookupAppLocalizations(const Locale('vi'));
    final op = OutboxOp(opId: 'o', entity: 'comment', entityId: 'c', kind: OutboxKind.create, payload: '{"noteId":"n","set":{"body":"Lời bị từ chối"}}', baseRevision: -1, createdAt: DateTime.utc(2026));
    final item = describeOp(l, op);
    expect(item.title, 'Lời bị từ chối');
    expect(item.subtitle, l.syncOpCreateNoun(l.syncEntCommentLower));
    final noBody = OutboxOp(opId: 'p', entity: 'comment', entityId: 'c', kind: OutboxKind.update, payload: '{"noteId":"n","set":{"resolvedBy":"u1"}}', baseRevision: -1, createdAt: DateTime.utc(2026));
    expect(describeOp(l, noBody).title, l.syncEntComment);
  });
}
