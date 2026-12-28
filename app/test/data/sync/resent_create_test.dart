import 'dart:async';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/migration/local_migration_store.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q384: lệnh tạo gửi lại (mất phản hồi) sau khi máy khác đã xóa thì không được làm mục sống lại. Tạo lại CÓ CHỦ Ý (hoàn tác xóa mẫu, chuyển
/// dữ liệu dùng thử lại sau khi hoàn tác) thì vẫn hồi sinh.
class _LoseReply implements RemoteGateway {
  _LoseReply(this.real);
  final RemoteGateway real;
  var lose = false;

  /// Máy chủ đã nhận nhưng app bị tắt trước khi có phản hồi: lượt gửi không bao giờ trả về.
  var killed = false;

  @override
  Future<PushResult> push(OutboxOp op) async {
    final r = await real.push(op);
    if (killed) await Completer<void>().future;
    if (lose) {
      lose = false;
      throw const RemoteUnavailable();
    }
    return r;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Device {
  _Device(InMemoryDocStore store) : this.on(memoryDb(), store);

  /// Mở lại app trên cùng cơ sở dữ liệu.
  _Device.on(this.db, InMemoryDocStore store) {
    net = _LoseReply(FirestoreRemoteGateway(store: store, uid: 'u1'));
    pull = PullEngine(db: db, store: store, uid: 'u1');
  }
  static var _n = 0;
  final AppDatabase db;
  late final _LoseReply net;
  late final PullEngine pull;

  String id() => 'x${_n++}';
  OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: id);
  DriftFoldersRepository get folders => DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1', newId: id, outbox: rec());
  DriftTagsRepository get tags => DriftTagsRepository(db, newId: id, outbox: rec());
  DriftTemplatesRepository get templates => DriftTemplatesRepository(db, newId: id, outbox: rec());

  Future<void> send() async {
    await db.outbox.clearBackoff();
    await SyncEngine(db: db, gateway: net, now: () => t0, jitter: () => 0.5).syncOnce();
  }

  Future<void> sync() async {
    await send();
    await pull.pull();
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late InMemoryDocStore store;

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  Future<Object?> purged(String collection, String id) async => (await store.get('workspaces/p_u1/$collection/$id'))?['purged'];

  final kinds = <String, (Future<String> Function(_Device), Future<void> Function(_Device, String), Future<void> Function(_Device, String), Future<List<String>> Function(_Device))>{
    'folders': ((d) async => (await d.folders.create('Việc', 1)).id, (d, id) => d.folders.delete(id, notesToTrash: false), (d, id) => d.folders.update(id, name: 'Mới', colorIndex: 1), (d) async => [for (final f in await d.db.folders.all()) f.id]),
    'tags': ((d) async => (await d.tags.create('gấp', 1)).id, (d, id) => d.tags.delete(id), (d, id) => d.tags.update(id, name: 'mới', colorIndex: 1), (d) async => [for (final t in await d.db.tags.all()) t.id]),
    'templates': ((d) async => (await d.templates.create('Họp', const [])).id, (d, id) => d.templates.delete(id), (d, id) => d.templates.rename(id, 'Mới'), (d) async => [for (final t in await d.db.templates.all()) t.id]),
  };

  for (final MapEntry(key: collection, value: (create, delete, rename, ids)) in kinds.entries) {
    for (final edited in [false, true]) {
      test('$collection: gửi lại lệnh tạo${edited ? ' (đã sửa tiếp)' : ''} sau khi máy khác xóa thì vẫn là đã xóa', () async {
        final one = _Device(store), two = _Device(store);
        final id = await create(one);
        one.net.lose = true;
        await one.send();
        if (edited) await rename(one, id);
        await two.pull.pull();
        await delete(two, id);
        await two.send();

        await one.sync();
        await one.sync();
        await two.sync();

        expect(await purged(collection, id), true);
        for (final d in [one, two]) {
          expect(await ids(d), isNot(contains(id)));
          expect((await d.db.outbox.counts()).total, 0);
        }
      });
    }
  }

  for (final MapEntry(key: collection, value: (create, _, rename, _)) in kinds.entries) {
    test('$collection: gửi lại lệnh tạo không đè thay đổi máy khác vừa làm', () async {
      final one = _Device(store), two = _Device(store);
      final id = await create(one);
      one.net.lose = true;
      await one.send();
      await two.pull.pull();
      await rename(two, id);
      await two.send();
      final edited = (await store.get('workspaces/p_u1/$collection/$id'))!['name'];

      await one.sync();
      await one.sync();

      expect((await store.get('workspaces/p_u1/$collection/$id'))!['name'], edited);
      expect((await one.db.outbox.counts()).total, 0);
    });
  }

  // Khác ca mất phản hồi: chưa có lỗi hay số lần thử nào được ghi, chỉ có dấu ghi ngay trước khi gửi (Q370).
  for (final MapEntry(key: collection, value: (create, delete, rename, ids)) in kinds.entries) {
    for (final gone in [true, false]) {
      test('$collection: app bị tắt giữa lúc gửi lệnh tạo, máy khác đã ${gone ? 'xóa' : 'sửa'}: mở lại không ${gone ? 'làm sống lại' : 'đè'}', () async {
        final one = _Device(store), two = _Device(store);
        final id = await create(one);
        one.net.killed = true;
        unawaited(SyncEngine(db: one.db, gateway: one.net, now: () => t0, jitter: () => 0.5).syncOnce());
        for (var i = 0; i < 100 && await store.get('workspaces/p_u1/$collection/$id') == null; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        expect((await one.db.select(one.db.outboxRows).getSingle()).attempts, 0, reason: 'app chết trước khi ghi nhận được lỗi');
        await two.pull.pull();
        await (gone ? delete(two, id) : rename(two, id));
        await two.send();
        final name = (await store.get('workspaces/p_u1/$collection/$id'))!['name'];

        final reopened = _Device.on(one.db, store);
        await reopened.sync();
        await reopened.sync();

        final doc = (await store.get('workspaces/p_u1/$collection/$id'))!;
        expect(doc['purged'], gone);
        expect(doc['name'], name);
        expect(await ids(reopened), gone ? isNot(contains(id)) : contains(id));
        expect((await one.db.outbox.counts()).total, 0);
      });
    }
  }

  test('mẫu: hoàn tác xóa vẫn hồi sinh, kể cả lượt gửi đầu mất phản hồi và đã đổi tên tiếp', () async {
    final d = _Device(store);
    final t = await d.templates.create('Họp', const []);
    await d.sync();
    await d.templates.delete(t.id);
    await d.sync();
    await d.templates.restore(t, index: 0);
    await d.templates.rename(t.id, 'Họp tuần');
    d.net.lose = true;
    await d.send();
    await d.sync();
    expect(await purged('templates', t.id), false);
    expect((await store.get('workspaces/p_u1/templates/${t.id}'))!['name'], 'Họp tuần');
    expect([for (final x in await d.db.templates.all()) x.id], contains(t.id));
  });

  test('chuyển dữ liệu dùng thử lại sau khi hoàn tác: thư mục, thẻ, mẫu cùng mã sống lại trên máy chủ', () async {
    final source = memoryDb();
    final d = _Device(store);
    final seed = _Device(store);
    final folder = (await DriftFoldersRepository(source, now: () => t0, actorId: () => 'local', newId: seed.id).create('Việc', 1)).id;
    final tag = (await DriftTagsRepository(source, newId: seed.id).create('gấp', 1)).id;
    final template = (await DriftTemplatesRepository(source, newId: seed.id).create('Họp', const [])).id;
    final migrator = LocalDataMigrator(source: source, target: d.db, uid: 'u1', outbox: d.rec(), isLocked: (_) => false, store: InMemoryLocalMigrationStore(), batchSize: 50, now: () => t0);

    await migrator.run();
    await d.sync();
    await migrator.undo();
    await d.sync();
    expect([await purged('folders', folder), await purged('tags', tag), await purged('templates', template)], [true, true, true]);

    await migrator.run();
    await d.sync();
    await d.sync();
    expect([await purged('folders', folder), await purged('tags', tag), await purged('templates', template)], [false, false, false]);
    expect([for (final f in await d.db.folders.all()) f.id], contains(folder));
    expect([for (final t in await d.db.tags.all()) t.id], contains(tag));
    expect([for (final t in await d.db.templates.all()) t.id], contains(template));
  });
}
