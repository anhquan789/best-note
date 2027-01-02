@Tags(['emulator'])
library;

import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Công tắc mạng: tắt thì mọi lần đẩy báo mất mạng (như thiết bị ngoại tuyến), bật thì đẩy thật lên Emulator.
class _Net implements RemoteGateway {
  _Net(this.real);
  final RemoteGateway real;
  bool online = false;
  @override
  Future<PushResult> push(OutboxOp op) => online ? real.push(op) : throw const RemoteUnavailable();
}

/// Nghiệm thu hành trình 10 của `docs/tickets/LOGIC-FIRST.md` mục 5 ("tạo ghi chú ngoại tuyến, bật mạng, thấy trên máy thứ hai") bằng hai
/// `AppDatabase` + hai cổng cùng `uid` trên Firestore Emulator (Emulator bỏ qua Rules; Rules được kiểm riêng ở firebase/rules-tests).
void main() {
  final skip = emulatorSkipReason;
  var n = 0;
  String uid() => 'jr${DateTime.now().microsecondsSinceEpoch}_${n++}';

  Future<void> rounds(List<Device> ds, [int times = 3]) async {
    for (var i = 0; i < times; i++) {
      for (final d in ds) {
        await d.sync();
        await d.pull.pull();
      }
    }
  }

  test('hành trình 10: tạo ghi chú, sự kiện, việc NGOẠI TUYẾN ở máy A; chưa có mạng thì máy B không thấy; bật mạng thì máy B thấy đủ; hàng đợi của A trống', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final net = _Net(FirestoreRemoteGateway(store: store, uid: u));
    var clock = DateTime.utc(2026, 12, 19, 9);
    final a = Device('A', store, uid: u, gatewayOverride: net), b = Device('B', store, uid: u);
    final engine = SyncEngine(db: a.db, gateway: net, now: () => clock, jitter: () => 0.5);

    final note = await a.create('Viết lúc ngoại tuyến', text: 'Nội dung ngoại tuyến');
    await a.calendar.createEvent(CalendarEvent.timed(id: 'e1', title: 'Họp', startUtc: DateTime.utc(2026, 12, 20, 2), endUtc: DateTime.utc(2026, 12, 20, 3), tz: 'Asia/Ho_Chi_Minh'));
    await a.tasks.create(DayTask.dated(id: 'k1', title: 'Gửi báo cáo', dueDate: DateTime.utc(2026, 12, 21)));
    expect((await a.db.outbox.counts()).pending, greaterThanOrEqualTo(3));

    final off = await engine.syncOnce();
    expect(off.stoppedOffline, true);
    await b.pull.pull();
    expect(await b.db.notes.byId(note.id), isNull, reason: 'chưa có mạng: máy B chưa thấy gì');
    expect((await a.db.outbox.counts()).pending, greaterThanOrEqualTo(3), reason: 'không mất thao tác nào khi mất mạng');

    net.online = true;
    clock = clock.add(const Duration(hours: 1)); // qua thời gian chờ thử lại
    final on = await engine.syncOnce();
    expect(on.stoppedOffline, false);
    expect((await a.db.outbox.counts()).pending, 0);

    await b.pull.pull();
    final got = (await b.db.notes.byId(note.id))!;
    expect((got.doc.title, got.doc.blocks.single.text), ('Viết lúc ngoại tuyến', 'Nội dung ngoại tuyến'));
    expect((await b.db.events.byId('e1'))!.title, 'Họp');
    expect((await b.db.tasks.byId('k1'))!.title, 'Gửi báo cáo');
  }, skip: skip);

  test('sửa đồng thời ở hai máy: gộp đúng (không mất chữ nào) và có dòng trong nhật ký đồng bộ', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final note = await a.notes.create(NoteDocument(id: '', title: 'Gốc', blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Một'), DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Hai')]));
    await rounds([a, b]);
    // Hai máy cùng sửa khi chưa gặp nhau: A đổi dòng 1, B đổi dòng 2 và đổi tên.
    await a.notes.save((await a.notes.load(note.id)).copyWith(blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Một (A)'), DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Hai')]));
    await b.notes.save((await b.notes.load(note.id)).copyWith(title: 'Gốc (B)', blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Một'), DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Hai (B)')]));
    await rounds([a, b]);
    for (final d in [a, b]) {
      final doc = (await d.db.notes.byId(note.id))!.doc;
      expect(doc.title, 'Gốc (B)');
      expect(doc.blocks.map((x) => x.text).toList(), ['Một (A)', 'Hai (B)'], reason: 'cả hai thay đổi được giữ');
    }
    expect((await a.db.outbox.counts()).conflict + (await b.db.outbox.counts()).conflict, 0);
    final log = [...await a.db.syncLog.recent(), ...await b.db.syncLog.recent()];
    expect(log.where((e) => e.kind == 'auto_merged' && e.entity == 'note'), isNotEmpty, reason: 'gộp tự động có ghi nhật ký');
  }, skip: skip);

  test('xóa ở máy A (thùng rác): máy B thấy ghi chú trong thùng rác; khôi phục cũng sang B', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final note = await a.create('Sẽ bỏ');
    await rounds([a, b]);
    expect((await b.db.notes.byId(note.id))!.isTrashed, false);
    await a.actions.trash(note.id);
    await rounds([a, b]);
    expect((await b.db.notes.byId(note.id))!.isTrashed, true);
    await a.trash.restore(note.id);
    await rounds([a, b]);
    expect((await b.db.notes.byId(note.id))!.isTrashed, false);
  }, skip: skip);

  test('tài khoản khác đăng nhập trên máy B không thấy dữ liệu của tài khoản A (không gian riêng p_<uid>), và dữ liệu của A không bị đổi', () async {
    final store = EmulatorDocStore();
    final ua = uid(), ub = uid();
    final a = Device('A', store, uid: ua), other = Device('X', store, uid: ub);
    final note = await a.create('Riêng của A');
    await a.calendar.createEvent(CalendarEvent.allDay(id: 'e9', title: 'Riêng', startDate: DateTime.utc(2026, 12, 25)));
    await rounds([a]);
    await other.pull.pull();
    expect(await other.db.notes.byId(note.id), isNull);
    expect(await other.db.events.all(), isEmpty);
    expect(await other.db.notes.listActive(), isEmpty);
    expect((await a.db.notes.byId(note.id))!.doc.title, 'Riêng của A');
    expect(await store.get('workspaces/p_$ub'), isNull, reason: 'kéo về không tự tạo gì ở không gian của người khác');
  }, skip: skip);
}
