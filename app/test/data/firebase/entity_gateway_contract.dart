import 'dart:convert';

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import 'firestore_remote_gateway_contract.dart' show op;

/// Hợp đồng đẩy SỰ KIỆN, VIỆC (có revision, CAS + bumps như ghi chú) và THẺ, MẪU, LIÊN KẾT SỰ KIỆN–GHI CHÚ (không revision, người ghi sau thắng)
/// của [FirestoreRemoteGateway] trên một [DocStore] bất kỳ (bộ nhớ và Emulator).
void entityGatewayContract(String name, Future<DocStore> Function() fresh, {Object? skip}) {
  group('thực thể — $name', () => _entityTests(name, fresh), skip: skip);
}

void _entityTests(String name, Future<DocStore> Function() fresh) {
  late DocStore store;
  late FirestoreRemoteGateway gw;
  late String uid, base;
  var n = 0;
  setUp(() async {
    store = await fresh();
    uid = 'u${DateTime.now().microsecondsSinceEpoch}_${n++}';
    gw = FirestoreRemoteGateway(store: store, uid: uid);
    base = 'workspaces/p_$uid';
  });
  int rev(PushResult r) => (r as PushOk).revision;

  // ---- Có revision: sự kiện và việc ----
  final samples = <String, ({String coll, Map<String, Object?> Function(String id, {String title}) payload, String field})>{
    'event': (
      coll: 'events',
      payload: (id, {title = 'Họp'}) => eventPayload(CalendarEvent.timed(id: id, title: title, startUtc: DateTime.utc(2026, 12, 20, 2), endUtc: DateTime.utc(2026, 12, 20, 3), tz: 'Asia/Ho_Chi_Minh', rrule: 'FREQ=WEEKLY', exdates: [DateTime.utc(2026, 12, 27, 2)], location: 'Phòng A', attendees: ['lan'], reminders: [10])),
      field: 'location',
    ),
    'task': (
      coll: 'tasks',
      payload: (id, {title = 'Gửi báo cáo'}) => taskPayload(DayTask.dated(id: id, title: title, dueDate: DateTime.utc(2026, 12, 21), remindMinutes: 30, noteId: 'n1')),
      field: 'dueDate',
    ),
  };

  for (final e in samples.entries) {
    final entity = e.key, coll = e.value.coll;
    group('FirestoreRemoteGateway $entity — $name', () {
      Future<Map<String, Object?>?> doc(String id) => store.get('$base/$coll/$id');
      Future<PushResult> create(String id, {int bumps = 1, String? opId, Map<String, Object?>? payload}) =>
          gw.push(op(entity, id, OutboxKind.create, payload ?? e.value.payload(id), base: 0, bumps: bumps, opId: opId ?? 'c-$id'));
      Future<PushResult> update(String id, Map<String, Object?> payload, {required int base, int bumps = 1, String? opId}) =>
          gw.push(op(entity, id, OutboxKind.update, payload, base: base, bumps: bumps, opId: opId ?? 'u-$id-$base-${payload.keys.join()}'));

      test('tạo: lưu đủ trường của payload (trừ id), revision = base + bumps, lastBumps, opIds, người ghi, giờ máy chủ', () async {
        expect(rev(await create('x1', opId: 'c1')), 1);
        final d = (await doc('x1'))!;
        final p = e.value.payload('x1');
        for (final k in p.keys.where((k) => k != 'id')) {
          expect(d[k], p[k], reason: 'trường $k');
        }
        expect(d.containsKey('id'), false);
        expect(d['opIds'], ['c1']);
        expect((d['revision'], d['lastBumps'], d['updatedBy'], d['purged']), (1, 1, uid, false));
        expect(d['updatedAt'], isA<DateTime>());
      });

      test('tạo gộp (bumps 3): revision 3; sửa gộp nhảy đúng bumps', () async {
        expect(rev(await create('x1', bumps: 3)), 3);
        expect(rev(await update('x1', {'title': 'Mới'}, base: 3, bumps: 2)), 5);
        expect((await doc('x1'))!['lastBumps'], 2);
      });

      test('gửi trùng cùng opId: PushOk cùng revision, chỉ áp dụng một lần', () async {
        await create('x1', opId: 'c1');
        final u = op(entity, 'x1', OutboxKind.update, {'title': 'Sửa'}, base: 1, opId: 'u1');
        expect(rev(await gw.push(u)), 2);
        expect(rev(await gw.push(u)), 2);
        expect(rev(await create('x1', opId: 'c1')), 2);
        expect((await doc('x1'))!['opIds'], ['c1', 'u1']);
      });

      test('sửa một phần: chỉ đổi trường có trong payload, giữ trường khác', () async {
        await create('x1');
        await update('x1', {'title': 'Tên mới'}, base: 1);
        final d = (await doc('x1'))!;
        expect(d['title'], 'Tên mới');
        expect(d[e.value.field], e.value.payload('x1')[e.value.field]);
      });

      test('hai máy sửa từ cùng revision: máy sau nhận PushConflict kèm bản máy chủ có revision, không lộ trường nội bộ', () async {
        await create('x1');
        final other = FirestoreRemoteGateway(store: store, uid: uid);
        expect(rev(await update('x1', {'title': 'A'}, base: 1)), 2);
        final r = await other.push(op(entity, 'x1', OutboxKind.update, {'title': 'B'}, base: 1, opId: 'b1'));
        expect(r, isA<PushConflict>());
        final remote = jsonDecode((r as PushConflict).remotePayload) as Map<String, Object?>;
        expect((remote['revision'], remote['title'], remote['id']), (2, 'A', 'x1'));
        expect(remote.containsKey('opIds'), false);
        expect(remote.containsKey('updatedBy'), false);
        expect((await doc('x1'))!['title'], 'A');
      });

      test('lùi và vượt revision đều xung đột; tạo khi đã có (mã thao tác khác) xung đột', () async {
        await create('x1', opId: 'c1');
        await update('x1', {'title': 'a'}, base: 1);
        expect(await update('x1', {'title': 'x'}, base: 1, opId: 'lui'), isA<PushConflict>());
        expect(await update('x1', {'title': 'x'}, base: 9, opId: 'vuot'), isA<PushConflict>());
        expect(await create('x1', opId: 'khac'), isA<PushConflict>());
      });

      test('xóa = tombstone: purged, xóa tiêu đề; gửi lại không đổi; sửa sau đó bị từ chối ${entity}_purged', () async {
        await create('x1', payload: e.value.payload('x1', title: 'Bí mật lương'));
        final del = op(entity, 'x1', OutboxKind.delete, {}, base: 1, opId: 'd1');
        expect(rev(await gw.push(del)), 2);
        final d = (await doc('x1'))!;
        expect((d['purged'], d['title'], d['revision']), (true, '', 2));
        expect(rev(await gw.push(del)), 2);
        final r = await update('x1', {'title': 'x'}, base: 2);
        expect((r as PushRejected).reason, '${entity}_purged');
        expect(await gw.push(op(entity, 'khong-co', OutboxKind.delete, {}, base: 1)), isA<PushOk>());
        expect(await doc('khong-co'), isNull);
      });

      test('sửa bản ghi không có: PushRejected ${entity}_not_found', () async {
        expect(((await update('khong-co', {'title': 'x'}, base: 1)) as PushRejected).reason, '${entity}_not_found');
      });

      test('opIds giữ 20 mã gần nhất', () async {
        await create('x1', opId: 'c');
        for (var i = 1; i <= 24; i++) {
          expect(rev(await gw.push(op(entity, 'x1', OutboxKind.update, {'title': 't$i'}, base: i, opId: 'o$i'))), i + 1);
        }
        final ids = ((await doc('x1'))!['opIds'] as List).cast<String>();
        expect((ids.length, ids.first, ids.last), (20, 'o5', 'o24'));
      });

      test('payload sai kiểu: PushRejected bad_payload; quá 900 KB: ${entity}_too_large; không lộ nội dung', () async {
        final bad = await gw.push(op(entity, 'x1', OutboxKind.create, {...e.value.payload('x1'), 'title': 5}, base: 0));
        expect((bad as PushRejected).reason, startsWith('bad_payload:'));
        final big = await create('x2', payload: {...e.value.payload('x2'), 'title': 'Lương của Lan ${'x' * (901 * 1024)}'});
        expect((big as PushRejected).reason, '${entity}_too_large');
        expect(await doc('x1'), isNull);
        expect(await doc('x2'), isNull);
      });
    });
  }

  // ---- Không revision: thẻ, mẫu, liên kết sự kiện–ghi chú ----
  group('FirestoreRemoteGateway thẻ — $name', () {
    Future<Map<String, Object?>?> doc(String id) => store.get('$base/tags/$id');
    Future<PushResult> push(OutboxKind k, String id, Map<String, Object?> p) => gw.push(op('tag', id, k, p, opId: 'tag-$id-${k.name}-${p.hashCode}'));

    test('tạo, sửa (người ghi sau thắng), idempotent khi gửi trùng', () async {
      final c = op('tag', 't1', OutboxKind.create, tagPayload(const Tag(id: 't1', name: 'kế-hoạch', colorIndex: 3, count: 0)), opId: 'c1');
      expect(await gw.push(c), isA<PushOk>());
      expect(await gw.push(c), isA<PushOk>());
      await push(OutboxKind.update, 't1', tagPayload(const Tag(id: 't1', name: 'retro', colorIndex: 1, count: 0)));
      final d = (await doc('t1'))!;
      expect((d['name'], d['colorIndex'], d['purged'], d['updatedBy']), ('retro', 1, false, uid));
      expect(d['updatedAt'], isA<DateTime>());
      expect(d.containsKey('revision'), false);
    });

    test('xóa = tombstone; tạo lại cùng id sống lại', () async {
      await push(OutboxKind.create, 't1', {'id': 't1', 'name': 'a', 'colorIndex': 0});
      await push(OutboxKind.delete, 't1', {});
      expect((await doc('t1'))!['purged'], true);
      await push(OutboxKind.create, 't1', {'id': 't1', 'name': 'a2', 'colorIndex': 0});
      expect(((await doc('t1'))!['purged'], (await doc('t1'))!['name']), (false, 'a2'));
    });

    test('gộp thẻ: xóa thẻ nguồn ghi mergedInto đích', () async {
      await push(OutboxKind.create, 'a', {'id': 'a', 'name': 'a', 'colorIndex': 0});
      await push(OutboxKind.delete, 'a', {'mergeInto': 'b'});
      final d = (await doc('a'))!;
      expect((d['purged'], d['mergedInto']), (true, 'b'));
    });

    test('payload sai: PushRejected bad_payload', () async {
      expect(await push(OutboxKind.create, 't1', {'id': 't1', 'colorIndex': 0}), isA<PushRejected>());
      expect(await doc('t1'), isNull);
    });
  });

  group('FirestoreRemoteGateway mẫu — $name', () {
    Future<Map<String, Object?>?> doc(String id) => store.get('$base/templates/$id');
    const t = NoteTemplate(id: 'm1', name: 'Họp 1-1', description: 'Mô tả', icon: 'doc', colorIndex: 2, blocks: [TemplateBlock(TemplateBlockKind.heading, 'Mục tiêu'), TemplateBlock(TemplateBlockKind.task, 'Chốt')], custom: true, createdBy: 'Quân');

    test('tạo đủ trường và khối; đổi tên chỉ đổi tên; xóa = tombstone; khôi phục mang vị trí cũ', () async {
      await gw.push(op('template', 'm1', OutboxKind.create, templatePayload(t), opId: 'c1'));
      var d = (await doc('m1'))!;
      expect((d['name'], d['icon'], d['createdBy'], (d['blocks'] as List).length), ('Họp 1-1', 'doc', 'Quân', 2));
      await gw.push(op('template', 'm1', OutboxKind.update, {'id': 'm1', 'name': 'Họp 1-1 (mới)'}, opId: 'u1'));
      d = (await doc('m1'))!;
      expect((d['name'], d['description'], (d['blocks'] as List).length), ('Họp 1-1 (mới)', 'Mô tả', 2), reason: 'không mất khối khi chỉ đổi tên');
      await gw.push(op('template', 'm1', OutboxKind.delete, {}, opId: 'd1'));
      expect((await doc('m1'))!['purged'], true);
      await gw.push(op('template', 'm1', OutboxKind.create, templatePayload(t, index: 0), opId: 'c2'));
      d = (await doc('m1'))!;
      expect((d['purged'], d['index']), (false, 0));
    });

    test('payload sai (khối không phải mảng): PushRejected', () async {
      final r = await gw.push(op('template', 'm1', OutboxKind.create, {'id': 'm1', 'name': 'x', 'blocks': 'sai'}));
      expect(r, isA<PushRejected>());
    });
  });

  group('FirestoreRemoteGateway liên kết sự kiện–ghi chú — $name', () {
    final link = EventNoteLink(eventId: 'e1', occurrenceStartUtc: DateTime.utc(2026, 12, 20, 2), noteId: 'n1');
    const series = EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'n2');
    String docId(EventNoteLink l) => encodeEventNoteDocId(eventNoteKey(l));

    test('mã tài liệu từ khóa "sự kiện|thời điểm" an toàn cho Firestore và không trùng giữa hai khóa', () {
      final a = docId(link), b = docId(series);
      expect(a, isNot(b));
      for (final id in [a, b]) {
        expect(id, isNot(contains('/')));
        expect(id.startsWith('__'), false);
        expect(id == '.' || id == '..', false);
      }
      expect(docId(const EventNoteLink(eventId: 'a|b', occurrenceStartUtc: null, noteId: 'x')), isNot(docId(const EventNoteLink(eventId: 'a', occurrenceStartUtc: null, noteId: 'x'))));
    });

    test('gắn mới, gắn lại cùng khóa (người ghi sau thắng), gỡ = tombstone, gắn lại sau khi gỡ', () async {
      Future<Map<String, Object?>?> doc(EventNoteLink l) => store.get('$base/eventNotes/${docId(l)}');
      await gw.push(op('event_note', eventNoteKey(link), OutboxKind.create, eventNotePayload(link), base: 0, opId: 'c1'));
      var d = (await doc(link))!;
      expect((d['eventId'], d['noteId'], d['occurrenceUtc'], d['purged']), ('e1', 'n1', '2026-12-20T02:00:00.000Z', false));
      await gw.push(op('event_note', eventNoteKey(link), OutboxKind.update, eventNotePayload(EventNoteLink(eventId: 'e1', occurrenceStartUtc: link.occurrenceStartUtc, noteId: 'n9')), base: 0, opId: 'u1'));
      expect((await doc(link))!['noteId'], 'n9');
      await gw.push(op('event_note', eventNoteKey(link), OutboxKind.delete, {}, base: 0, opId: 'd1'));
      d = (await doc(link))!;
      expect((d['purged'], d['noteId']), (true, ''));
      await gw.push(op('event_note', eventNoteKey(link), OutboxKind.create, eventNotePayload(link), base: 0, opId: 'c2'));
      expect(((await doc(link))!['purged'], (await doc(link))!['noteId']), (false, 'n1'));
      await gw.push(op('event_note', eventNoteKey(series), OutboxKind.create, eventNotePayload(series), base: 0, opId: 'c3'));
      final s = (await doc(series))!;
      expect(s['occurrenceUtc'], isNull);
      expect(s['noteId'], 'n2');
    });

    test('payload sai: PushRejected', () async {
      expect(await gw.push(op('event_note', 'e1|series', OutboxKind.create, {'eventId': 5}, base: 0)), isA<PushRejected>());
    });
  });
}
