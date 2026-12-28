import 'dart:convert';

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'pull_engine_test.dart' show Device;

/// Q161 (SYNC-DESIGN §3.2): hai máy sửa cùng bản ghi khi ngoại tuyến rồi đồng bộ lại. Mọi ca kết thúc bằng đẩy + kéo qua vài vòng
/// và kiểm hai DB giống nhau; không bao giờ mất chữ của người dùng.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late InMemoryDocStore store;
  setUp(() => store = InMemoryDocStore());

  Future<void> rounds(List<Device> ds, [int n = 3]) async {
    for (var i = 0; i < n; i++) {
      for (final d in ds) {
        await d.sync();
        await d.pull.pull();
      }
    }
  }

  Future<String> shape(Device d, String id) async {
    final n = (await d.db.notes.byId(id))!;
    return '${n.doc.title}|${n.doc.blocks.map((b) => b.text).join('/')}|${n.doc.folderId}|c${n.colorIndex}|${n.icon}|${n.tagIds.join(',')}|${n.isTrashed}|r${n.doc.revision}';
  }

  Future<(Device, Device, String)> synced({String folder = ''}) async {
    final a = Device('A', store), b = Device('B', store);
    await a.tags(['t1', 't2']);
    await b.tags(['t1', 't2']); // thẻ chưa được kéo về (lát sau) nên dựng sẵn ở cả hai máy
    final n = await a.notes.create(NoteDocument(id: '', title: 'Gốc', folderId: folder, blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Một'), DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Hai')]));
    await rounds([a, b]);
    return (a, b, n.id);
  }

  group('ghi chú: thuộc tính gộp theo trường', () {
    test('hai máy đổi THUỘC TÍNH KHÁC NHAU (màu và thẻ): cả hai được giữ, hai DB giống nhau', () async {
      final (a, b, id) = await synced();
      await a.actions.setStyle(id, colorIndex: 3, icon: 'star');
      await b.actions.setTags(id, ['t1']);
      await rounds([a, b]);
      final s = await shape(a, id);
      expect(s, await shape(b, id));
      final n = (await a.db.notes.byId(id))!;
      expect((n.colorIndex, n.icon), (3, 'star'));
      expect(n.tagIds, ['t1']);
    });

    test('hai máy đổi CÙNG thuộc tính: bản đẩy sau thắng, hai DB giống nhau, không xung đột chờ người dùng', () async {
      final (a, b, id) = await synced();
      await a.actions.setStyle(id, colorIndex: 2, icon: 'a');
      await b.actions.setStyle(id, colorIndex: 5, icon: 'b');
      await a.sync();
      final r = await b.sync();
      expect(r.autoMerged, 1);
      expect((await b.db.outbox.counts()).conflict, 0);
      await rounds([a, b]);
      expect(await shape(a, id), await shape(b, id));
      expect((await a.db.notes.byId(id))!.colorIndex, 5);
    });

    test('A sửa nội dung, B đổi thẻ: giữ cả chữ của A lẫn thẻ của B', () async {
      final (a, b, id) = await synced();
      await a.notes.save((await a.notes.load(id)).copyWith(title: 'A sửa tiêu đề'));
      await b.actions.setTags(id, ['t2']);
      await rounds([a, b]);
      expect(await shape(a, id), await shape(b, id));
      final n = (await b.db.notes.byId(id))!;
      expect(n.doc.title, 'A sửa tiêu đề');
      expect(n.tagIds, ['t2']);
    });

    test('A đổi thư mục, B đổi màu: giữ cả hai', () async {
      final a = Device('A', store), b = Device('B', store);
      final f = await a.folders.create('F', 0);
      final n = await a.create('Gốc');
      await rounds([a, b]);
      await a.actions.moveToFolder(n.id, f.id);
      await b.actions.setStyle(n.id, colorIndex: 4, icon: '');
      await rounds([a, b]);
      expect(await shape(a, n.id), await shape(b, n.id));
      final x = (await a.db.notes.byId(n.id))!;
      expect((x.doc.folderId, x.colorIndex), (f.id, 4));
    });
  });

  group('ghi chú: thùng rác — "đã xóa" thắng', () {
    test('A bỏ vào thùng rác, B đổi màu: ghi chú ở thùng rác và mang màu của B, hai DB giống nhau', () async {
      final (a, b, id) = await synced();
      await a.actions.trash(id);
      await b.actions.setStyle(id, colorIndex: 6, icon: '');
      await rounds([a, b]);
      expect(await shape(a, id), await shape(b, id));
      final n = (await b.db.notes.byId(id))!;
      expect((n.isTrashed, n.colorIndex), (true, 6));
    });

    test('A đang khôi phục nhưng máy chủ đã bỏ lại vào thùng rác: khôi phục thua, hai DB giống nhau và đều ở thùng rác', () async {
      final (a, b, id) = await synced();
      await a.actions.trash(id);
      await rounds([a, b]);
      await b.trash.restore(id); // B khôi phục khi ngoại tuyến
      await a.trash.restore(id);
      await a.sync();
      await a.actions.trash(id); // A khôi phục rồi lại bỏ vào thùng rác
      await rounds([a, b]);
      expect(await shape(a, id), await shape(b, id));
      expect((await b.db.notes.byId(id))!.isTrashed, true);
    });

    test('A bỏ vào thùng rác, B sửa nội dung: giữ chữ của B và vẫn ở thùng rác (không mất chữ)', () async {
      final (a, b, id) = await synced();
      await a.actions.trash(id);
      await b.notes.save((await b.notes.load(id)).copyWith(title: 'B sửa khi A xóa'));
      await rounds([a, b]);
      expect(await shape(a, id), await shape(b, id));
      final n = (await a.db.notes.byId(id))!;
      expect((n.doc.title, n.isTrashed), ('B sửa khi A xóa', true));
    });
  });

  group('ghi chú: nội dung (gộp ba bên có sẵn)', () {
    test('hai máy sửa KHÁC khối: tự gộp, cả hai chữ còn, hai DB giống nhau', () async {
      final (a, b, id) = await synced();
      await a.notes.save((await a.notes.load(id)).copyWith(blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Một (A)'), DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Hai')]));
      await b.notes.save((await b.notes.load(id)).copyWith(blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Một'), DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Hai (B)')]));
      await rounds([a, b]);
      expect(await shape(a, id), await shape(b, id));
      expect((await a.db.notes.byId(id))!.doc.blocks.map((x) => x.text), ['Một (A)', 'Hai (B)']);
    });

    test('hai máy sửa CÙNG khối: không tự gộp, thành xung đột chờ người dùng; chữ của cả hai còn nguyên (một bên ở máy chủ, một bên ở máy)', () async {
      final (a, b, id) = await synced();
      await a.notes.save((await a.notes.load(id)).copyWith(blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Một do A'), DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Hai')]));
      await b.notes.save((await b.notes.load(id)).copyWith(blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Một do B'), DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Hai')]));
      await a.sync();
      final r = await b.sync();
      expect(r.conflicts, 1);
      expect((await b.db.outbox.counts()).conflict, 1);
      expect((await b.db.notes.byId(id))!.doc.blocks.first.text, 'Một do B', reason: 'chữ của B còn ở máy B');
      expect(((await store.get('workspaces/p_u1/notes/$id'))!['blocks'] as List).first['text'], 'Một do A', reason: 'chữ của A còn ở máy chủ');
      final c = (await b.conflicts.load((await b.db.outbox.byStatus(OutboxStatus.conflict)).single.opId))!;
      expect(c.merge.conflictCount, 1);
    });

    test('A sửa chữ, B xóa một khối khác: tự gộp, chữ của A còn', () async {
      final (a, b, id) = await synced();
      await a.notes.save((await a.notes.load(id)).copyWith(blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Một (A)'), DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Hai')]));
      await b.notes.save((await b.notes.load(id)).copyWith(blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Một')]));
      await rounds([a, b]);
      expect(await shape(a, id), await shape(b, id));
      expect((await a.db.notes.byId(id))!.doc.blocks.map((x) => x.text), ['Một (A)']);
    });
  });

  group('xóa hẳn so với sửa', () {
    test('A xóa hẳn (tombstone), B sửa: thao tác của B bị từ chối nhưng chữ của B vẫn còn ở máy B (không tự xóa)', () async {
      final (a, b, id) = await synced();
      await a.actions.trash(id);
      await a.trash.purge(id);
      await b.notes.save((await b.notes.load(id)).copyWith(title: 'B sửa'));
      await a.sync();
      final r = await b.sync();
      expect(r.rejected, 1);
      expect((await b.db.notes.byId(id))!.doc.title, 'B sửa');
      expect((await b.db.outbox.counts()).rejected, 1);
    });
  });

  group('sự kiện và việc: gộp theo trường (ba bên)', () {
    // Dùng cổng giả (hợp đồng revision/xung đột chung): đẩy sự kiện/việc lên Firestore là Q160 (#473), chưa vào staging.
    late FakeRemoteGateway fake;
    setUp(() => fake = FakeRemoteGateway());
    Map<String, Object?> serverOf(String entity, String id) {
      final last = fake.applied.lastWhere((o) => o.entity == entity && o.entityId == id);
      return jsonDecode(last.payload) as Map<String, Object?>;
    }

    Future<(Device, Device, String)> eventPair() async {
      final a = Device('A', store, gatewayOverride: fake), b = Device('B', store, gatewayOverride: fake);
      final e = await a.calendar.createEvent(CalendarEvent.timed(id: 'e1', title: 'Họp', startUtc: DateTime.utc(2026, 12, 20, 2), endUtc: DateTime.utc(2026, 12, 20, 3), tz: 'Asia/Ho_Chi_Minh', location: 'Phòng A'));
      await a.sync();
      await b.db.events.upsert(e); // máy B có cùng bản đã đồng bộ (kéo sự kiện làm ở lát sau)
      return (a, b, e.id);
    }

    test('A đổi tiêu đề, B đổi địa điểm: cả hai được giữ trên máy chủ và máy B', () async {
      final (a, b, id) = await eventPair();
      await a.calendar.updateEvent((await a.db.events.byId(id))!.copyWith(title: 'Họp tuần'));
      await b.calendar.updateEvent((await b.db.events.byId(id))!.copyWith(location: 'Phòng B'));
      await a.sync();
      final r = await b.sync();
      expect(r.autoMerged, 1);
      await b.sync();
      final server = serverOf('event', id);
      expect(server['location'], 'Phòng B');
      final local = (await b.db.events.byId(id))!;
      expect((local.title, local.location), ('Họp tuần', 'Phòng B'));
      expect(local.revision, fake.revisionOf('event', id));
    });

    test('cùng một trường: bản đẩy sau thắng, trường khác của máy chủ vẫn giữ', () async {
      final (a, b, id) = await eventPair();
      await a.calendar.updateEvent((await a.db.events.byId(id))!.copyWith(title: 'A', colorIndex: 2));
      await b.calendar.updateEvent((await b.db.events.byId(id))!.copyWith(title: 'B'));
      await a.sync();
      await b.sync();
      await b.sync();
      final local = (await b.db.events.byId(id))!;
      expect((local.title, local.colorIndex), ('B', 2));
      expect(local.revision, fake.revisionOf('event', id));
    });

    test('việc: A đánh dấu xong, B đổi tiêu đề: cả hai được giữ', () async {
      final a = Device('A', store, gatewayOverride: fake), b = Device('B', store, gatewayOverride: fake);
      final t = await a.tasks.create(DayTask.dated(id: 'k1', title: 'Gửi báo cáo', dueDate: DateTime.utc(2026, 12, 21)));
      await a.sync();
      await b.db.tasks.upsert(t);
      await a.tasks.update((await a.db.tasks.byId('k1'))!.copyWith(done: true));
      await b.tasks.update((await b.db.tasks.byId('k1'))!.copyWith(title: 'Gửi báo cáo quý'));
      await a.sync();
      expect((await b.sync()).autoMerged, 1);
      await b.sync();
      final local = (await b.db.tasks.byId('k1'))!;
      expect((local.done, local.title), (true, 'Gửi báo cáo quý'));
      expect(local.revision, fake.revisionOf('task', 'k1'));
    });

    test('máy chủ từ chối (đã xóa) trong khi máy này sửa: thao tác chờ người dùng, bản cục bộ còn nguyên', () async {
      final (a, b, id) = await eventPair();
      fake.revokeAccess('event', id);
      await b.calendar.updateEvent((await b.db.events.byId(id))!.copyWith(title: 'B sửa'));
      final r = await b.sync();
      expect(r.rejected, 1);
      expect((await b.db.events.byId(id))!.title, 'B sửa');
      expect(a.name, 'A');
    });

    test('thao tác sự kiện không có bản gốc (thao tác cũ): trường tôi gửi thắng, không kẹt vì không có màn gỡ (Q394)', () async {
      final (a, b, id) = await eventPair();
      await a.calendar.updateEvent((await a.db.events.byId(id))!.copyWith(title: 'A'));
      await a.sync();
      final eb = (await b.db.events.byId(id))!;
      await b.db.events.upsert(eb.copyWith(title: 'B', revision: eb.revision + 1));
      await b.db.outbox.enqueue(OutboxOp(opId: 'cu', entity: 'event', entityId: id, kind: OutboxKind.update, payload: '{"id":"e1","title":"B"}', baseRevision: eb.revision, createdAt: DateTime.utc(2026)));
      final r = await b.sync();
      expect(r.autoMerged, 1);
      expect((await b.db.outbox.counts()).total, 0);
      expect((await b.db.events.byId(id))!.title, 'B');
      expect(serverOf('event', id)['title'], 'B', reason: 'sửa đổi của tôi tới được máy chủ');
    });
  });

  group('nhật ký đồng bộ', () {
    test('mỗi lần tự gộp ghi một dòng chỉ có loại, thực thể và mã (không có nội dung người dùng)', () async {
      final (a, b, id) = await synced();
      await a.actions.setStyle(id, colorIndex: 2, icon: 'a');
      await b.actions.setStyle(id, colorIndex: 5, icon: 'b');
      await a.sync();
      await b.sync();
      final log = await b.db.syncLog.recent();
      expect(log, hasLength(1));
      expect((log.single.kind, log.single.entity, log.single.entityId), ('auto_merged', 'note', id));
      final text = '${log.single.kind} ${log.single.entity} ${log.single.entityId} ${log.single.detail}';
      expect(text, isNot(contains('Gốc')));
      expect(text, isNot(contains('Một')));
    });

    test('nhật ký giữ tối đa 200 dòng gần nhất, mới nhất trước', () async {
      final db = memoryDb();
      for (var i = 0; i < 230; i++) {
        await db.syncLog.add('auto_merged', 'note', 'n$i');
      }
      final log = await db.syncLog.recent(limit: 1000);
      expect(log.length, 200);
      expect(log.first.entityId, 'n229');
      expect(log.last.entityId, 'n30');
    });
  });
}

extension on Device {
  /// Tạo sẵn vài thẻ (đã đồng bộ) để ghi chú có thể gắn.
  Future<void> tags(List<String> ids) async {
    for (final id in ids) {
      await db.tags.insert(Tag(id: id, name: id, colorIndex: 0, count: 0));
    }
  }
}
