import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q388: máy chủ có tài liệu do bản app MỚI HƠN ghi (trường lạ, giá trị lạ, thiếu trường tùy chọn). Bản này kéo về không lỗi, không chặn mục khác,
/// sửa một trường rồi đẩy lên không xóa trường lạ. Sự kiện, việc: xem `newer_app_events_test.dart`.
void main() {
  late InMemoryDocStore store;
  late AppDatabase db;
  var seq = 0;

  setUp(() async {
    store = InMemoryDocStore(checked: false); // tài liệu của app MỚI hơn có trường mà Rules hiện tại chưa liệt kê (Rules đi cùng bản mới sẽ cho)
    db = memoryDb();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
  Future<void> put(String path, Map<String, Object?> data) => store.commit([DocWrite.set('workspaces/p_u1/$path', {...data, 'updatedAt': serverTimestamp}, merge: false)]);
  Future<Map<String, Object?>> server(String path) async => {...(await store.get('workspaces/p_u1/$path'))!}..removeWhere((k, _) => k == 'updatedAt' || k == 'updatedBy' || k == 'opIds' || k == 'lastBumps');
  Future<void> pull() async => PullEngine(db: db, store: store, uid: 'u1').pull();
  Future<void> push() async {
    final r = await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5).syncOnce();
    expect((r.rejected, r.conflicts), (0, 0), reason: '${r.error}');
    expect((await db.outbox.counts()).total, 0, reason: '${r.error}');
  }

  test('sửa thư mục, thẻ, mẫu, màu ghi chú: trường lạ còn nguyên, không thêm mặc định', () async {
    final docs = <String, Map<String, Object?>>{
      'folders/f': {'name': 'Việc', 'purged': false, 'shared': {'with': 'x'}},
      'tags/t': {'name': 'gấp', 'purged': false, 'group': 'a'},
      'templates/m': {'name': 'Họp', 'purged': false, 'category': 'work'},
      'notes/n': {'title': 'G', 'revision': 1, 'purged': false, 'blocks': <Object?>[], 'pinnedBy': ['u9']},
    };
    for (final e in docs.entries) {
      await put(e.key, e.value);
    }
    await pull();
    await DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1', outbox: rec()).update('f', name: 'Nhà', colorIndex: 0);
    await DriftTagsRepository(db, outbox: rec()).update('t', name: 'mới', colorIndex: 0);
    await DriftTemplatesRepository(db, outbox: rec()).rename('m', 'Họp tuần');
    await DriftNoteActionsRepository(db, newId: () => 'x', now: () => t0, actorId: () => 'u1', outbox: rec()).setStyle('n', colorIndex: 3, icon: 'note');
    await push();
    expect(await server('folders/f'), {...docs['folders/f']!, 'name': 'Nhà'});
    expect(await server('tags/t'), {...docs['tags/t']!, 'name': 'mới'});
    expect(await server('templates/m'), {...docs['templates/m']!, 'name': 'Họp tuần'});
    final note = await server('notes/n');
    expect([note['pinnedBy'], note['colorIndex'], note['title']], [['u9'], 3, 'G']);
  });

  test('tài liệu có kiểu lạ không chặn các mục khác', () async {
    await put('events/hong', {'title': 5, 'revision': 1});
    await put('events/e', {'title': 'Họp', 'allDay': true, 'startDate': '2026-03-02', 'endDate': '2026-03-02', 'revision': 1, 'rrule': 'FREQ=HOURLY;INTERVAL=2', 'reminders': [10, {'kind': 'email'}], 'colorIndex': 'teal', 'exdates': 'none', 'location': 7});
    await put('tasks/hong', {'title': 'x', 'revision': 'a'});
    await put('tasks/k', {'title': 'Việc', 'revision': 1, 'done': 'maybe', 'remindMinutes': '5'});
    await put('folders/hong', {'name': 3});
    await put('folders/f', {'name': 'Việc', 'colorIndex': 'teal'});
    await put('templates/m', {'name': 'Họp', 'blocks': [{'kind': 'checklist', 'text': 'x'}, 'rác']});
    await pull();
    expect([(await db.events.byId('e'))?.title, (await db.tasks.byId('k'))?.title, (await db.folders.all()).map((f) => f.id), (await db.templates.all()).map((t) => t.id)], ['Họp', 'Việc', contains('f'), contains('m')]);
    final e = (await db.events.byId('e'))!;
    expect(e.occurrencesBetween(DateTime(2026, 3, 1), DateTime(2026, 3, 31), viewerTz: 'UTC'), isNotEmpty);
  });
}
