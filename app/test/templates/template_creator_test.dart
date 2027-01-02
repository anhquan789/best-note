import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/migration/local_migration_store.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q281: người tạo mẫu là MÃ người dùng, không phải chữ giao diện ("Bạn"/"You"/"あなた").
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<(String, Object?)> createAs(String userId) async {
    final c = ProviderContainer(overrides: [useLocalDataProvider.overrideWithValue(true), currentUserIdProvider.overrideWithValue(userId)]);
    addTearDown(c.dispose);
    final t = await c.read(templatesRepositoryProvider).create('Mẫu $userId', const [TemplateBlock(TemplateBlockKind.paragraph, 'x')]);
    final op = (await c.read(appDatabaseProvider).outbox.byStatus(OutboxStatus.pending)).single;
    return (t.createdBy, (jsonDecode(op.payload) as Map)['createdBy']);
  }

  test('đã đăng nhập: createdBy là uid, cả trong thao tác gửi đi', () async {
    expect(await createAs('uid-abc'), ('uid-abc', 'uid-abc'));
  });

  test('chưa đăng nhập (người dùng cục bộ): để rỗng', () async {
    expect(await createAs('local'), ('', ''));
  });

  test('đưa dữ liệu trên máy vào tài khoản: rỗng và chữ cũ thành uid, người khác giữ nguyên', () async {
    final source = AppDatabase(NativeDatabase.memory()), target = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(source.close);
    addTearDown(target.close);
    const creators = {'a': '', 'b': 'Bạn', 'c': 'You', 'd': 'あなた', 'e': 'local', 'f': 'u9'};
    for (final e in creators.entries) {
      await source.templates.upsert(NoteTemplate(id: e.key, name: 'M ${e.key}', description: '', icon: 'star', colorIndex: 0, blocks: const [], custom: true, createdBy: e.value));
    }
    var n = 0;
    await LocalDataMigrator(source: source, target: target, uid: 'u1', outbox: OutboxRecorder(target, now: () => DateTime.utc(2026, 12, 26), newOpId: () => 'op${n++}'), isLocked: (_) => false, store: InMemoryLocalMigrationStore()).run();
    expect({for (final t in await target.templates.all()) t.id: t.createdBy}, {'a': 'u1', 'b': 'u1', 'c': 'u1', 'd': 'u1', 'e': 'u1', 'f': 'u9'});
    final sent = {for (final op in await target.outbox.byStatus(OutboxStatus.pending)) op.entityId: (jsonDecode(op.payload) as Map)['createdBy']};
    expect(sent, {'a': 'u1', 'b': 'u1', 'c': 'u1', 'd': 'u1', 'e': 'u1', 'f': 'u9'});
  });
}
