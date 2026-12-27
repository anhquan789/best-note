@Tags(['emulator'])
library;

import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/note_importer.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';

/// Q364: một lượt nhập đủ mọi loại (khoảng 300 mục) gửi lên qua Rules THẬT, đứt giữa chừng cả lúc gửi lẫn lúc kéo, máy thứ hai kéo lần
/// đầu khớp hoàn toàn; không gian chung có người chỉ xem.
const _folders = 5, _tags = 6, _templates = 5, _notes = 100, _events = 80, _tasks = 60, _links = 40;
final _at = DateTime.utc(2026, 12, 20, 9);

ImportPreview _preview(String uid) {
  ({String name, int colorIndex}) folder(int i) => (name: 'Thư mục $i', colorIndex: i % 8);
  ({String name, int colorIndex}) tag(int i) => (name: 'thẻ$i', colorIndex: i % 8);
  return ImportPreview(
    folders: [for (var i = 0; i < _folders + 1; i++) folder(i)], // thư mục cuối để trống
    tags: [for (var i = 0; i < _tags + 1; i++) tag(i)],
    templates: [
      for (var i = 0; i < _templates; i++)
        NoteTemplate(id: 'm$i', name: 'Mẫu $i', description: 'Mô tả $i', icon: i.isEven ? 'calendar' : 'flag', colorIndex: i % 8, custom: true, blocks: const [TemplateBlock(TemplateBlockKind.heading, 'Đầu'), TemplateBlock(TemplateBlockKind.task, 'Việc')]),
    ],
    notes: [
      for (var i = 0; i < _notes; i++)
        ImportNote(
          sourceId: 's$i',
          title: 'Ghi chú $i 会議',
          colorIndex: i % 8,
          icon: i % 3 == 0 ? 'star' : '',
          pinned: i < 3,
          updatedAt: DateTime.utc(2025, 1, 1 + i % 28),
          folder: i % 4 == 0 ? null : folder(i % _folders),
          tags: [if (i % 5 != 0) tag(i % _tags), if (i % 7 == 0) tag((i + 1) % _tags)],
          blocks: [
            DocBlock(id: 'h', kind: DocBlockKind.heading, text: 'Mục $i'),
            DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Nội dung $i "trích" \\ 😀', highlight: i % 3),
            DocBlock(id: 'k', kind: DocBlockKind.task, text: 'Việc $i', done: i.isEven),
            if (i % 20 == 0) const DocBlock(id: 't', kind: DocBlockKind.table, cells: [['a', 'b'], ['c', '|']]),
          ],
        ),
    ],
    events: [
      for (var i = 0; i < _events; i++)
        i % 3 == 0
            ? CalendarEvent.allDay(id: 'e$i', title: 'Sự kiện $i', startDate: DateTime.utc(2026, 1 + i % 12, 1 + i % 28), colorIndex: i % 8, noteId: 's$i', rrule: i % 12 == 0 ? 'FREQ=WEEKLY' : null, exdates: i % 12 == 0 ? [DateTime.utc(2026, 12, 7)] : const [], location: 'Phòng $i', reminders: i % 6 == 0 ? const [10] : const [])
            : CalendarEvent.timed(id: 'e$i', title: 'Họp $i', startUtc: DateTime.utc(2026, 1 + i % 12, 1 + i % 28, i % 20), endUtc: DateTime.utc(2026, 1 + i % 12, 1 + i % 28, i % 20, 30), tz: 'Asia/Tokyo', colorIndex: i % 8, noteId: 's$i', attendees: [uid]),
    ],
    tasks: [
      for (var i = 0; i < _tasks; i++)
        i % 2 == 0
            ? DayTask.timed(id: 'v$i', title: 'Hẹn $i', dueUtc: DateTime.utc(2026, 12, 1 + i % 28, i % 24), tz: 'Asia/Ho_Chi_Minh', done: i % 3 == 0, assigneeId: uid, noteId: 's$i', blockId: 'k', remindMinutes: 5)
            : DayTask.dated(id: 'v$i', title: 'Việc $i', dueDate: DateTime.utc(2026, 12, 1 + i % 28), noteId: 's$i', blockId: 'k'),
    ],
    links: [for (var i = 0; i < _links; i++) EventNoteLink(eventId: 'e$i', occurrenceStartUtc: i % 2 == 0 ? null : DateTime.utc(2026, 12, 7, 1), noteId: 's$i')],
  );
}

/// Kho Emulator giả đứt mạng: ở giao dịch hay lượt ghi thứ N (trước khi gửi, hoặc sau khi máy chủ đã nhận), và ở trang kéo thứ N.
class _Store extends EmulatorDocStore {
  _Store({super.asUid});
  var sends = 0, pages = 0;
  final cutBefore = <int>{}, loseReply = <int>{}, cutPage = <int>{};

  Future<T> _send<T>(Future<T> Function() f) async {
    final n = ++sends;
    if (cutBefore.contains(n)) throw const DocUnavailable();
    final out = await f();
    if (loseReply.contains(n)) throw const DocUnavailable();
    return out;
  }

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) => _send(() => super.runTransaction(body));
  @override
  Future<void> commit(List<DocWrite> writes) => _send(() => super.commit(writes));
  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) {
    if (cutPage.contains(++pages)) throw const DocUnavailable();
    return super.pageByUpdated(collectionPath, after: after, limit: limit);
  }
}

AppDatabase _db(String uid) {
  final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$uid');
  addTearDown(db.close);
  return db;
}

/// Nhập [preview] vào [db] (hoặc khung nhìn không gian chung) bằng đúng các kho của app.
Future<void> _import(AppDatabase db, String uid, ImportPreview preview, {required String prefix}) async {
  var op = 0, id = 0;
  String newId() => '$prefix-${id++}';
  final rec = OutboxRecorder(db, now: () => _at, newOpId: () => '$prefix-op${op++}');
  await NoteImporter(
    db: db,
    documents: DriftNoteDocumentsRepository(db, now: () => _at, actorId: () => uid, newId: newId, outbox: rec),
    actions: DriftNoteActionsRepository(db, newId: newId, now: () => _at, actorId: () => uid, outbox: rec),
    tags: DriftTagsRepository(db, outbox: rec, newId: newId),
    folders: DriftFoldersRepository(db, now: () => _at, actorId: () => uid, newId: newId, outbox: rec),
    calendar: DriftCalendarRepository(db, outbox: rec, timeZone: () => 'Asia/Ho_Chi_Minh'),
    tasks: DriftTasksRepository(db, outbox: rec, timeZone: () => 'Asia/Ho_Chi_Minh'),
    templates: DriftTemplatesRepository(db, outbox: rec, newId: newId),
    eventNotes: DriftEventNotesRepository(db, outbox: rec),
    newId: newId,
    now: () => _at,
  ).run(preview, members: {uid});
}

/// Mọi thứ người dùng thấy, đưa về chuỗi đã sắp. [local]: ghim và ngày sửa chỉ ở máy nhập nên không so giữa hai máy.
Future<List<String>> _shape(AppDatabase db) async {
  final folders = {for (final f in await db.folders.all()) f.id: '${f.name}/${f.colorIndex}'};
  final tags = {for (final t in await db.tags.all()) t.id: '${t.name}/${t.colorIndex}'};
  return [
    for (final n in await db.notes.listActive()) 'G ${n.id} ${jsonEncode(documentPayload(n.doc))} ${folders[n.doc.folderId]} ${[for (final t in n.tagIds) tags[t]]..sort()} ${n.colorIndex} ${n.icon}',
    for (final f in folders.entries) 'F ${f.key} ${f.value}',
    for (final t in tags.entries) 'T ${t.key} ${t.value}',
    for (final m in await db.templates.all()) 'M ${jsonEncode(templatePayload(m)..remove('createdBy'))}',
    for (final e in await db.events.all()) 'E ${jsonEncode(eventPayload(e))}',
    for (final t in await db.tasks.all()) 'V ${jsonEncode(taskPayload(t))}',
    for (final l in await db.eventNotes.all()) 'L ${jsonEncode(eventNotePayload(l))}',
  ]..sort();
}

Map<String, int> _counts(List<String> shape) => {for (final k in ['F', 'T', 'M', 'G', 'E', 'V', 'L']) k: shape.where((s) => s.startsWith('$k ')).length};
const _want = {'F': _folders + 1, 'T': _tags + 1, 'M': _templates, 'G': _notes, 'E': _events, 'V': _tasks, 'L': _links};

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final skip = emulatorSkipReason;

  test('nhập đủ mọi loại, đứt mạng khi gửi và khi kéo: gửi hết không mục nào bị từ chối, máy thứ hai khớp hoàn toàn', () async {
    final u = 'bulk${DateTime.now().microsecondsSinceEpoch}';
    final store = _Store(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = _db(u), b = _db(u);
    await _import(a, u, _preview(u), prefix: u);
    expect(_counts(await _shape(a)), _want);
    final total = (await a.outbox.counts()).pending;

    store
      ..sends = 0
      ..cutBefore.addAll([40, 180])
      ..loseReply.addAll([90, 250]);
    final engine = SyncEngine(db: a, gateway: FirestoreRemoteGateway(store: store, uid: u), now: () => _at, jitter: () => 0.5);
    var passes = 0;
    while ((await a.outbox.counts()).pending > 0) {
      expect(++passes, lessThan(20), reason: 'hàng đợi không vơi');
      final r = await engine.syncOnce();
      expect((r.rejected, r.conflicts), (0, 0), reason: '${r.error}');
      await a.outbox.clearBackoff();
    }
    expect(passes, greaterThan(3), reason: 'đã thật sự đứt giữa chừng');
    expect(await a.outbox.byStatus(OutboxStatus.rejected), isEmpty);
    expect(store.sends, lessThanOrEqualTo(total + 8), reason: 'gửi tiếp chứ không gửi lại từ đầu (tổng $total thao tác)');

    store
      ..pages = 0
      ..cutPage.add(5);
    final pull = PullEngine(db: b, store: store, uid: u, pageSize: 50);
    await expectLater(pull.pull(), throwsA(isA<RemoteUnavailable>()));
    final report = await pull.pull();
    expect(report.skipped, 0);
    final got = await _shape(b);
    expect(_counts(got), _want);
    expect(got, await _shape(a));

    // Kéo về chính máy nhập không đổi gì, ghim và ngày sửa vẫn còn.
    final before = await _shape(a);
    await PullEngine(db: a, store: store, uid: u).pull();
    expect(await _shape(a), before);
    expect((await a.notes.listActive()).where((n) => n.pinned), hasLength(3));
  }, skip: skip, timeout: const Timeout(Duration(minutes: 5)));

  test('không gian chung: chủ nhập rồi gửi, người chỉ xem kéo về khớp; người xem nhập vào đó thì máy chủ không nhận gì', () async {
    final run = DateTime.now().microsecondsSinceEpoch;
    final w = 'wq364$run', owner = 'o$run', viewer = 'v$run';
    final admin = EmulatorDocStore();
    await admin.commit([
      DocWrite.set('workspaces/$w', {'name': 'Nhóm', 'ownerUid': owner, 'plan': 'free', 'kind': 'shared', 'memberCount': 2, 'createdAt': _at}, merge: false),
      for (final e in {owner: 'owner', viewer: 'viewer'}.entries) ...[
        DocWrite.set('workspaces/$w/members/${e.key}', {'role': e.value, 'joinedAt': _at}, merge: false),
        DocWrite.set('users/${e.key}/memberships/$w', {'wid': w, 'role': e.value}, merge: false),
      ],
    ]);
    final od = _db(owner), vd = _db(viewer);
    WorkspaceSyncHub hub(AppDatabase db, String uid) => WorkspaceSyncHub(base: db, store: EmulatorDocStore(asUid: uid), uid: uid, now: () => _at, jitter: () => 0.5);

    await _import(AppDatabase.view(od, w), owner, _preview(owner), prefix: owner);
    expect((await hub(od, owner).syncAll()).synced, [w]);
    final ownerView = AppDatabase.view(od, w);
    expect(await ownerView.outbox.byStatus(OutboxStatus.rejected), isEmpty);
    expect((await ownerView.outbox.counts()).pending, 0);

    expect((await hub(vd, viewer).syncAll()).synced, [w]);
    final viewerView = AppDatabase.view(vd, w);
    final got = await _shape(viewerView);
    expect(_counts(got), _want);
    expect(got, await _shape(ownerView));

    Future<int> onServer() async {
      var n = 0;
      for (final c in PullEngine.collections) {
        n += (await admin.pageByUpdated('workspaces/$w/$c', limit: 1000)).length;
      }
      return n;
    }

    final before = await onServer();
    await _import(viewerView, viewer, _preview(viewer), prefix: viewer);
    await hub(vd, viewer).syncAll();
    expect(await onServer(), before, reason: 'Rules từ chối mọi ghi của người xem');
    expect(await viewerView.outbox.byStatus(OutboxStatus.rejected), isNotEmpty);
  }, skip: skip, timeout: const Timeout(Duration(minutes: 5)));
}
