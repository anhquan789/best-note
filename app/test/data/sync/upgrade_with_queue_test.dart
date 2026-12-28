import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/field_conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/rules_like_store.dart';
import '../db/db_helper.dart';

/// Q391: hàng đợi do bản app TRƯỚC ghi còn nằm lại khi cập nhật (dạng payload lấy từ lịch sử `payloads.dart` và các kho `drift_*`). Bản hiện
/// tại phải gửi được: không kẹt, không bị Rules từ chối, không mất chữ.
void main() {
  late InMemoryDocStore server;
  late RulesLikeStore store;
  late AppDatabase db;
  var seq = 0;

  setUp(() async {
    server = InMemoryDocStore();
    store = RulesLikeStore(server);
    db = memoryDb();
    await FirestoreRemoteGateway(store: server, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  Future<void> old(String entity, String id, OutboxKind kind, Map<String, Object?> payload, {int base = -1, Map<String, Object?>? baseDoc, int attempts = 0}) async {
    final opId = 'cu${seq++}';
    await db.outbox.enqueue(OutboxOp(opId: opId, entity: entity, entityId: id, kind: kind, payload: jsonEncode(payload), baseRevision: base, createdAt: t0, baseDoc: baseDoc == null ? null : jsonEncode(baseDoc)));
    for (var i = 0; i < attempts; i++) {
      await db.outbox.markFailed(opId, error: 'Không kết nối được máy chủ', retryAt: t0);
    }
  }

  Future<void> sync() async {
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: () => 'moi${seq++}');
    final notes = ConflictResolver(db, recorder: rec(), now: () => t0), fields = FieldConflictResolver(db, recorder: rec(), now: () => t0);
    for (var i = 0; i < 3; i++) {
      await db.outbox.clearBackoff();
      await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5, autoMerge: (op) async => await notes.tryAutoMerge(op) || await fields.tryAutoMerge(op)).syncOnce();
      await PullEngine(db: db, store: server, uid: 'u1').pull();
    }
  }

  Future<Map<String, Object?>> doc(String path) async => (await server.get('workspaces/p_u1/$path'))!;
  Future<void> expectDrained() async {
    expect(store.refused, isEmpty);
    expect((await db.outbox.counts()).total, 0);
  }

  Map<String, Object?> event(String title) => {'id': 'e', 'startDate': '2026-03-01', 'endDate': '2026-03-01', 'startUtc': null, 'endUtc': null, 'tz': null, 'rrule': null, 'title': title, 'colorIndex': 0, 'noteId': '', 'allDay': true, 'exdates': <Object?>[], 'location': '', 'attendees': <Object?>[], 'reminders': <Object?>[]};
  Map<String, Object?> note(String text) => {'id': 'n', 'title': 'G', 'folderId': '', 'blocks': [{'id': 'b', 'kind': 'paragraph', 'text': text, 'done': false}]};

  test('ghi chú gõ lâu lúc mất mạng: một thao tác cũ gánh 250 lần sửa', () async {
    await old('note', 'n', OutboxKind.create, note('đầu'), base: 0);
    await sync();
    await old('note', 'n', OutboxKind.update, {...note('chữ gõ lâu'), '_bumps': 250}, base: 1, baseDoc: {...note('đầu'), 'revision': 1});
    await sync();
    await expectDrained();
    expect('${((await doc('notes/n'))['blocks']! as List).single['text']}', 'chữ gõ lâu');
    expect((await doc('notes/n'))['revision'], (await db.notes.byId('n'))!.doc.revision);
  });

  test('thao tác TẠO cũ gánh hơn 100 lần sửa', () async {
    await old('note', 'n', OutboxKind.create, {...note('tạo rồi gõ lâu'), '_bumps': 130}, base: 0);
    await sync();
    await expectDrained();
    expect((await doc('notes/n'))['revision'], 130);
  });

  test('hoàn tác xóa sự kiện của bản cũ (tạo cùng mã, revision > 0) xếp sau lệnh xóa chưa gửi', () async {
    await old('event', 'e', OutboxKind.create, event('Họp'), base: 0);
    await sync();
    await old('event', 'e', OutboxKind.delete, const {}, base: 1);
    await old('event', 'e', OutboxKind.create, event('Họp'), base: 1);
    await sync();
    await expectDrained();
    expect((await doc('events/e'))['purged'], false);
    expect((await db.events.byId('e'))?.title, 'Họp');
    // Số lớn hơn bản trước khi xóa: máy khác còn giữ bản đó mới thấy là đã đổi.
    expect((await doc('events/e'))['revision'], 2);
  });

  test('hoàn tác kiểu cũ của sự kiện đã sửa hơn 100 lần: vẫn trong giới hạn của Rules', () async {
    await old('event', 'e', OutboxKind.create, event('Họp'), base: 0);
    await sync();
    await old('event', 'e', OutboxKind.delete, const {}, base: 1);
    await old('event', 'e', OutboxKind.create, event('Họp'), base: 150);
    await sync();
    await expectDrained();
    expect((await db.events.byId('e'))?.title, 'Họp');
    expect((await doc('events/e'))['revision'], (await db.events.byId('e'))!.revision);
  });

  test('sửa sự kiện cũ gửi đủ trường kèm baseDoc: giữ trường máy khác vừa đổi', () async {
    await old('event', 'e', OutboxKind.create, event('Họp'), base: 0);
    await sync();
    await server.commit([DocWrite.set('workspaces/p_u1/events/e', {'location': 'Phòng 2', 'revision': 2, 'updatedAt': serverTimestamp})]);
    await old('event', 'e', OutboxKind.update, event('Họp nhóm'), base: 1, baseDoc: {...event('Họp'), 'revision': 1}, attempts: 1);
    await sync();
    await expectDrained();
    final d = await doc('events/e');
    expect([d['title'], d['location']], ['Họp nhóm', 'Phòng 2']);
  });

  test('thư mục, thẻ, mẫu, thuộc tính ghi chú dạng cũ (đủ trường, không baseDoc): gửi được hết', () async {
    await old('folder', 'f', OutboxKind.create, {'id': 'f', 'name': 'Việc', 'colorIndex': 1});
    await old('tag', 't', OutboxKind.create, {'id': 't', 'name': 'gấp', 'colorIndex': 1});
    await old('template', 'm', OutboxKind.create, {'id': 'm', 'name': 'Họp', 'description': '', 'icon': 'star', 'colorIndex': 3, 'createdBy': '', 'blocks': <Object?>[]});
    await old('note', 'n', OutboxKind.create, note('x'), base: 0);
    await sync();
    await old('folder', 'f', OutboxKind.update, {'id': 'f', 'name': 'Nhà', 'colorIndex': 1}, attempts: 2);
    await old('tag', 't', OutboxKind.update, {'id': 't', 'name': 'mới', 'colorIndex': 2});
    await old('template', 'm', OutboxKind.update, {'id': 'm', 'description': 'mô tả', 'icon': 'star', 'colorIndex': 3});
    await old('note', 'n', OutboxKind.update, {'folderId': 'f'}, base: 1);
    await old('note', 'n', OutboxKind.update, {'colorIndex': 4, 'icon': 'note'}, base: 2);
    await sync();
    await expectDrained();
    expect([(await doc('folders/f'))['name'], (await doc('tags/t'))['name'], (await doc('templates/m'))['description'], (await doc('notes/n'))['folderId'], (await doc('notes/n'))['colorIndex']], ['Nhà', 'mới', 'mô tả', 'f', 4]);
  });
}
