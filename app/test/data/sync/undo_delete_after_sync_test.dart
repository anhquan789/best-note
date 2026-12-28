import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/sync/field_conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

class _LoseReply implements RemoteGateway {
  _LoseReply(this.real);
  final RemoteGateway real;
  var lose = false, offline = false;

  @override
  Future<PushResult> push(OutboxOp op) async {
    if (offline) throw const RemoteUnavailable();
    final r = await real.push(op);
    if (lose) {
      lose = false;
      throw const RemoteUnavailable();
    }
    return r;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

/// Q391: xóa sự kiện, lệnh xóa đã lên máy chủ, rồi bấm Hoàn tác (tạo lại cùng mã). Sự kiện phải sống lại ở mọi máy, không kẹt hàng đợi.
void main() {
  late InMemoryDocStore store;
  var seq = 0;

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  ({AppDatabase db, DriftCalendarRepository events, _LoseReply net, Future<void> Function() sync}) device() {
    final db = memoryDb();
    final net = _LoseReply(FirestoreRemoteGateway(store: store, uid: 'u1'));
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
    return (
      db: db,
      events: DriftCalendarRepository(db, outbox: rec(), timeZone: () => 'UTC'),
      net: net,
      sync: () async {
        await db.outbox.clearBackoff();
        final fields = FieldConflictResolver(db, recorder: rec(), now: () => t0);
        await SyncEngine(db: db, gateway: net, now: () => t0, jitter: () => 0.5, autoMerge: fields.tryAutoMerge).syncOnce();
        await PullEngine(db: db, store: store, uid: 'u1').pull();
      },
    );
  }

  test('hoàn tác xóa sự kiện sau khi đã đồng bộ: sống lại ở mọi máy, hàng đợi rỗng', () async {
    final one = device(), two = device();
    final event = await one.events.createEvent(CalendarEvent.allDay(id: 'e', title: 'Họp', startDate: DateTime.utc(2026, 3, 1)));
    await one.sync();
    await two.sync();
    await one.events.deleteEvent('e', revision: event.revision);
    await one.sync();
    await two.sync();

    await one.events.createEvent(event); // Hoàn tác (xem CalendarNotifier.restore)
    await one.sync();
    await one.sync();
    await two.sync();

    expect((await one.db.outbox.counts()).total, 0);
    expect([(await one.db.events.byId('e'))?.title, (await two.db.events.byId('e'))?.title], ['Họp', 'Họp']);
  });

  Future<({dynamic one, dynamic two, CalendarEvent event})> both() async {
    final one = device(), two = device();
    final event = await one.events.createEvent(CalendarEvent.allDay(id: 'e', title: 'Họp', startDate: DateTime.utc(2026, 3, 1)));
    await one.sync();
    await two.sync();
    return (one: one, two: two, event: event);
  }

  Future<void> expectBack(dynamic one, dynamic two, String title) async {
    await one.sync();
    await one.sync();
    await two.sync();
    for (final d in [one, two]) {
      expect((await (d.db as AppDatabase).outbox.counts()).total, 0);
      expect((await (d.db as AppDatabase).events.byId('e'))?.title, title);
    }
    // Sửa tiếp được và lên máy chủ.
    final cur = (await (one.db as AppDatabase).events.byId('e'))!;
    await (one.events as DriftCalendarRepository).updateEvent(cur.copyWith(title: 'Sau'));
    await one.sync();
    await two.sync();
    expect((await (two.db as AppDatabase).events.byId('e'))?.title, 'Sau');
  }

  test('hoàn tác trước khi lệnh xóa được gửi', () async {
    final s = await both();
    await (s.one.events as DriftCalendarRepository).deleteEvent('e', revision: s.event.revision);
    await (s.one.events as DriftCalendarRepository).createEvent(s.event);
    await expectBack(s.one, s.two, 'Họp');
  });

  test('lệnh xóa tới máy chủ mà mất phản hồi rồi hoàn tác', () async {
    final s = await both();
    await (s.one.events as DriftCalendarRepository).deleteEvent('e', revision: s.event.revision);
    s.one.net.lose = true;
    await s.one.sync();
    await (s.one.events as DriftCalendarRepository).createEvent(s.event);
    await expectBack(s.one, s.two, 'Họp');
  });

  test('lệnh xóa đụng sửa đổi của máy khác, người dùng đã hoàn tác: sự kiện còn, giữ sửa đổi kia', () async {
    final s = await both();
    await (s.one.events as DriftCalendarRepository).deleteEvent('e', revision: s.event.revision);
    s.one.net.offline = true;
    await s.one.sync();
    s.one.net.offline = false;
    await (s.two.events as DriftCalendarRepository).updateEvent((await (s.two.db as AppDatabase).events.byId('e'))!.copyWith(title: 'Máy kia'));
    await s.two.sync();
    await (s.one.events as DriftCalendarRepository).createEvent(s.event);
    await expectBack(s.one, s.two, 'Máy kia');
  });

  test('máy khác mất mạng suốt, còn giữ bản đầu: vẫn nhận nội dung sau khi hoàn tác', () async {
    final s = await both();
    final edited = await (s.one.events as DriftCalendarRepository).updateEvent(s.event.copyWith(title: 'Họp mới'));
    await s.one.sync();
    await (s.one.events as DriftCalendarRepository).deleteEvent('e', revision: edited.revision);
    await s.one.sync();
    await (s.one.events as DriftCalendarRepository).createEvent(edited);
    await expectBack(s.one, s.two, 'Họp mới');
  });

  test('lệnh xóa đụng sửa đổi của máy khác, hoàn tác rồi sửa tiếp: còn cả hai sửa đổi', () async {
    final s = await both();
    await (s.one.events as DriftCalendarRepository).deleteEvent('e', revision: s.event.revision);
    s.one.net.offline = true;
    await s.one.sync();
    s.one.net.offline = false;
    await (s.two.events as DriftCalendarRepository).updateEvent((await (s.two.db as AppDatabase).events.byId('e'))!.copyWith(title: 'Máy kia'));
    await s.two.sync();
    final back = await (s.one.events as DriftCalendarRepository).createEvent(s.event);
    await (s.one.events as DriftCalendarRepository).updateEvent(back.copyWith(location: 'Phòng 2'));
    await s.one.sync();
    await s.one.sync();
    await s.two.sync();
    for (final AppDatabase db in [s.one.db, s.two.db]) {
      final e = (await db.events.byId('e'))!;
      expect([e.title, e.location], ['Máy kia', 'Phòng 2']);
      expect((await db.outbox.counts()).total, 0);
    }
  });

  test('sự kiện đã sửa rất nhiều lần: vẫn hoàn tác được trong giới hạn của Rules', () async {
    final s = await both();
    final many = s.event.copyWith(revision: 250);
    await (s.one.db as AppDatabase).events.upsert(many);
    await (s.one.db as AppDatabase).events.delete('e');
    final saved = await (s.one.events as DriftCalendarRepository).createEvent(many);
    final op = (await (s.one.db as AppDatabase).outbox.byStatus(OutboxStatus.pending)).single;
    expect((op.baseRevision, op.bumps), (0, saved.revision));
    expect(op.bumps, inInclusiveRange(1, 100));
  });
}
