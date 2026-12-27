import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/big_workspace_store.dart';

/// Q365: không gian chung cũng hiện dần khi kéo lần đầu, nơi đang mở kéo trước; rời hoặc bị gỡ giữa lúc kéo thì dừng và không để sót.
const _n = 900;

class _NoList extends BigWorkspaceStore {
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async => throw const DocUnavailable();
}

/// Máy chủ từ chối mọi thứ trong không gian (Rules vừa đổi hoặc hỏng, phiên hết hạn) nhưng chỉ mục của người dùng vẫn còn ghi là thành viên.
class _DeniedStore extends BigWorkspaceStore {
  var denied = false, listDown = false;
  @override
  Future<Map<String, Object?>?> get(String path) async => denied && path.startsWith('workspaces/') ? throw const DocPermissionDenied() : super.get(path);
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async => listDown ? throw const DocUnavailable() : super.list(collectionPath, limit: limit);
}

Future<BigWorkspaceStore> _store(List<String> wids, {BigWorkspaceStore? into}) async {
  final store = into ?? BigWorkspaceStore();
  await store.commit([
    for (final w in wids) ...[
      DocWrite.set('users/u1/memberships/$w', {'wid': w, 'role': 'editor'}, merge: false),
      DocWrite.set('workspaces/$w/members/u1', {'role': 'editor'}, merge: false),
    ],
  ]);
  for (final w in wids) {
    store.fill('notes', _n, (i) => {'revision': 1, 'title': '$w $i', 'blocks': <Object?>[]}, id: (i) => '$w-n${i.toString().padLeft(4, '0')}', wid: w);
  }
  return store;
}

AppDatabase _db() {
  final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
  addTearDown(db.close);
  return db;
}

Future<int> _count(AppDatabase db, String wid) async => (await AppDatabase.view(db, wid).notes.listActive()).length;

WorkspaceSyncHub _hub(AppDatabase db, BigWorkspaceStore store, {Future<void> Function()? onData, void Function(String)? beforePurge}) =>
    WorkspaceSyncHub(base: db, store: store, uid: 'u1', now: () => DateTime.utc(2026, 12, 20), onData: onData, beforePurge: beforePurge);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('báo dữ liệu dần trong lúc kéo không gian chung', () async {
    final db = _db();
    final seen = <int>[];
    await _hub(db, await _store(['wA']), onData: () async => seen.add(await _count(db, 'wA'))).syncAll();
    expect(seen.length, greaterThan(1));
    expect(seen.first, lessThan(_n));
    expect(await _count(db, 'wA'), _n);
  });

  test('nơi đang mở kéo trước, rồi mới tới việc chen giữa (không gian cá nhân), rồi các nơi còn lại', () async {
    final db = _db(), store = await _store(['wA', 'wB']);
    final order = <String>[];
    store.beforePage = (path) async {
      final wid = path.split('/')[1];
      if (order.isEmpty || order.last != wid) order.add(wid);
    };
    final report = await _hub(db, store).syncAll(first: 'wB', afterFirst: () async => order.add('cá nhân'));
    expect(order.where((x) => x != 'p_u1'), ['wB', 'cá nhân', 'wA']);
    expect(report.synced.toSet(), {'wA', 'wB'});
  });

  test('nơi "đang mở" không có trong danh sách thì việc chen giữa vẫn chạy, một lần', () async {
    var calls = 0;
    await _hub(_db(), await _store(['wA'])).syncAll(first: 'wKhong', afterFirst: () async => calls++);
    expect(calls, 1);
  });

  test('không lấy được danh sách không gian thì việc chen giữa vẫn chạy', () async {
    var calls = 0;
    final report = await _hub(_db(), _NoList()).syncAll(first: 'wA', afterFirst: () async => calls++);
    expect((report.listFailed, calls), (true, 1));
  });

  test('tự rời giữa lúc kéo (dữ liệu máy đã xóa): lượt kéo dừng, không ghi lại gì, nơi khác nguyên vẹn', () async {
    final db = _db(), store = await _store(['wA', 'wB']);
    var pages = 0;
    store.beforePage = (path) async {
      if (path == 'workspaces/wA/notes' && ++pages == 3) await db.purgeWorkspace('wA');
    };
    final report = await _hub(db, store).syncAll();
    expect(await _count(db, 'wA'), 0);
    expect(await db.knownWorkspaceIds(), isNot(contains('wA')));
    expect(pages, 3, reason: 'không kéo tiếp trang nào');
    expect(await _count(db, 'wB'), _n);
    expect(report.failed, isEmpty);
    expect(report.synced, ['wB']);
  });

  test('vào lại sau khi đã rời thì kéo về được bình thường', () async {
    final db = _db(), store = await _store(['wA']);
    await db.purgeWorkspace('wA');
    await _hub(db, store).syncAll();
    expect(await _count(db, 'wA'), _n);
  });

  test('bị gỡ giữa lúc kéo: xóa ngay trong lượt này, không đợi lượt sau, và báo cho màn đang mở', () async {
    final db = _db(), store = await _store(['wA', 'wB']);
    var pages = 0;
    store.beforePage = (path) async {
      if (path == 'workspaces/wA/notes' && ++pages == 3) {
        await store.commit([DocWrite.delete('workspaces/wA/members/u1'), DocWrite.delete('users/u1/memberships/wA')]);
        throw const DocPermissionDenied();
      }
    };
    final told = <String>[];
    final report = await _hub(db, store, beforePurge: told.add).syncAll();
    expect(report.purged, ['wA']);
    expect(told, ['wA']);
    expect(await _count(db, 'wA'), 0);
    expect(await db.knownWorkspaceIds(), isNot(contains('wA')));
    expect(await _count(db, 'wB'), _n);
  });

  test('bị từ chối một lúc mà vẫn còn là thành viên thì không xóa gì', () async {
    final db = _db(), store = await _store(['wA']);
    var pages = 0;
    store.beforePage = (path) async {
      if (path == 'workspaces/wA/notes' && ++pages == 3) throw const DocPermissionDenied();
    };
    final report = await _hub(db, store).syncAll();
    expect(report.purged, isEmpty);
    expect(report.failed.keys, ['wA']);
    expect(await _count(db, 'wA'), 400);
  });

  for (final listDown in [false, true]) {
    test('máy chủ từ chối cả tài liệu thành viên ${listDown ? 'và không đọc lại được danh sách' : 'nhưng danh sách vẫn còn không gian'}: không xóa gì trên máy', () async {
      final db = _db(), store = _DeniedStore();
      await _store(['wA'], into: store);
      var pages = 0;
      store.beforePage = (path) async {
        if (path == 'workspaces/wA/notes' && ++pages == 3) {
          store
            ..denied = true
            ..listDown = listDown;
          throw const DocPermissionDenied();
        }
      };
      final report = await _hub(db, store).syncAll();
      expect(report.purged, isEmpty);
      expect(report.failed.keys, ['wA']);
      expect(await _count(db, 'wA'), 400);
    });
  }

  test('nơi đang mở vừa bị gỡ, rồi việc chen giữa lỗi: vẫn báo nơi đã xóa, các nơi khác vẫn kéo, lỗi không mất', () async {
    final db = _db(), store = await _store(['wA', 'wB']);
    store.beforePage = (path) async {
      if (path == 'workspaces/wA/notes') {
        await store.commit([DocWrite.delete('workspaces/wA/members/u1'), DocWrite.delete('users/u1/memberships/wA')]);
        throw const DocPermissionDenied();
      }
    };
    final report = await _hub(db, store).syncAll(first: 'wA', afterFirst: () async => throw const DocUnavailable());
    expect(report.purged, ['wA']);
    expect(await _count(db, 'wB'), _n);
    expect(report.afterFirstError?.error, isA<DocUnavailable>());
  });
}
