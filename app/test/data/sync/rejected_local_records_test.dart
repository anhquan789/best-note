import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q396 (bổ sung): sau "Bỏ", bản ghi trên máy phải đúng với máy chủ, cả với mẫu, thư mục, liên kết sự kiện–ghi chú; và "Sao chép"
/// sự kiện có giờ, thao tác hỏng không ném lỗi.
void main() {
  late InMemoryDocStore store;
  late AppDatabase db;
  late RejectedResolver resolver;
  late DriftFoldersRepository folders;
  late DriftTemplatesRepository templates;
  late DriftCalendarRepository events;
  late DriftEventNotesRepository links;
  var seq = 0;
  final day = DateTime.utc(2026, 3, 1);
  final occurrence = DateTime.utc(2026, 3, 8);

  Future<void> sync() async {
    await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5).syncOnce();
    await PullEngine(db: db, store: store, uid: 'u1').pull();
  }

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
    db = memoryDb();
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
    folders = DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'f', outbox: rec());
    templates = DriftTemplatesRepository(db, newId: () => 'm', outbox: rec());
    events = DriftCalendarRepository(db, outbox: rec(), timeZone: () => 'UTC');
    links = DriftEventNotesRepository(db, outbox: rec());
    resolver = RejectedResolver(db, recorder: rec(), now: () => t0, newId: () => 'moi');
  });

  Future<String> reject({String reason = 'permission_denied'}) async {
    final ops = await db.outbox.byStatus(OutboxStatus.pending);
    for (final op in ops) {
      await db.outbox.markRejected(op.opId, reason: reason);
    }
    return ops.first.opId;
  }

  /// Sự kiện và hai ghi chú đã đồng bộ, để tạo liên kết.
  Future<void> linkEnds() async {
    final notes = DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'x', outbox: OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}'));
    await events.createEvent(CalendarEvent.allDay(id: 'e', title: 'Họp', startDate: day, rrule: 'FREQ=WEEKLY'));
    for (final id in ['n1', 'n2']) {
      await notes.create(NoteDocument(id: id, title: id, blocks: const []));
    }
    await sync();
  }

  test('lệnh TẠO mẫu, thư mục bị từ chối: bỏ thì bản ghi không còn trên máy', () async {
    await templates.create('Biên bản', const [TemplateBlock(TemplateBlockKind.paragraph, 'x')]);
    await resolver.discard(await reject());
    await folders.create('Thư mục', 1);
    await resolver.discard(await reject());

    expect((await db.templates.all()).where((t) => t.id == 'm'), isEmpty);
    expect(await db.folders.all(), isEmpty);
  });

  for (final (name, at) in [('cả chuỗi', null), ('một lần riêng', occurrence)]) {
    test('lệnh TẠO liên kết ($name) bị từ chối: bỏ thì liên kết không còn trên máy', () async {
      await linkEnds();
      await links.link(EventNoteLink(eventId: 'e', occurrenceStartUtc: at, noteId: 'n1'));

      await resolver.discard(await reject());

      expect(await db.eventNotes.find('e', at), isNull);
    });

    test('lần SỬA liên kết ($name) bị từ chối: bỏ rồi kéo thì về đúng bản máy chủ', () async {
      await linkEnds();
      await links.link(EventNoteLink(eventId: 'e', occurrenceStartUtc: at, noteId: 'n1'));
      await sync();
      await links.link(EventNoteLink(eventId: 'e', occurrenceStartUtc: at, noteId: 'n2'));

      await resolver.discard(await reject());
      await sync();

      expect((await db.eventNotes.find('e', at))?.noteId, 'n1');
    });

    test('liên kết ($name) không tìm thấy trên máy chủ: bỏ thì không còn trên máy', () async {
      await linkEnds();
      await links.link(EventNoteLink(eventId: 'e', occurrenceStartUtc: at, noteId: 'n1'));
      await sync();
      await links.link(EventNoteLink(eventId: 'e', occurrenceStartUtc: at, noteId: 'n2'));

      await resolver.discard(await reject(reason: 'event_note_not_found'));

      expect(await db.eventNotes.find('e', at), isNull);
    });
  }

  test('lần SỬA mẫu, thư mục bị từ chối: bỏ rồi kéo thì về đúng bản máy chủ', () async {
    await templates.create('Biên bản', const [TemplateBlock(TemplateBlockKind.paragraph, 'x')]);
    await folders.create('Thư mục', 1);
    await sync();
    await templates.rename('m', 'Tên mới');
    await resolver.discard(await reject());
    await folders.update('f', name: 'Tên mới', colorIndex: 2);
    await resolver.discard(await reject());
    await sync();

    expect((await db.templates.all()).singleWhere((t) => t.id == 'm').name, 'Biên bản');
    expect((await db.folders.all()).single.name, 'Thư mục');
  });

  test('mẫu, thư mục không tìm thấy trên máy chủ: bỏ thì không còn trên máy', () async {
    await templates.create('Biên bản', const []);
    await folders.create('Thư mục', 1);
    await sync();
    await templates.rename('m', 'Tên mới');
    await resolver.discard(await reject(reason: 'template_not_found'));
    await folders.update('f', name: 'Tên mới', colorIndex: 2);
    await resolver.discard(await reject(reason: 'folder_not_found'));

    expect((await db.templates.all()).where((t) => t.id == 'm'), isEmpty);
    expect(await db.folders.all(), isEmpty);
  });

  test('sao chép sự kiện CÓ GIỜ: có giờ bắt đầu và kết thúc', () async {
    await events.createEvent(CalendarEvent.timed(id: 't', title: 'Gọi khách', startUtc: DateTime(2026, 3, 1, 9).toUtc(), endUtc: DateTime(2026, 3, 1, 10, 30).toUtc(), tz: 'UTC'));

    expect(await resolver.copyText(await reject()), 'Gọi khách\n2026-03-01 09:00 – 2026-03-01 10:30');
  });

  for (final entity in ['event', 'task', 'template']) {
    test('thao tác $entity hỏng (không phải JSON): vẫn mở và bỏ được, không ném lỗi', () async {
      await db.outbox.enqueue(OutboxOp(opId: 'hong', entity: entity, entityId: 'h', kind: OutboxKind.update, payload: 'khong-phai-json', baseRevision: 1, createdAt: t0));
      await db.outbox.markRejected('hong', reason: 'bad_payload:x');

      expect(await resolver.copyText('hong'), '');
      await resolver.discard('hong');
      expect((await db.outbox.counts()).total, 0);
    });
  }
}
