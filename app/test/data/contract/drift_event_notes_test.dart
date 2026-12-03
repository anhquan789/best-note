import 'dart:convert';

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'event_notes_contract.dart';

void main() {
  eventNotesContract('Drift', () => DriftEventNotesRepository(memoryDb()));

  group('Drift EventNotes + outbox', () {
    late DriftEventNotesRepository repo;
    late dynamic db;
    var seq = 0;
    setUp(() {
      db = memoryDb();
      seq = 0;
      repo = DriftEventNotesRepository(db, outbox: OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${seq++}'));
    });

    Future<List<(String, OutboxKind)>> ops() async => [for (final o in (await db.outbox.ready(DateTime.utc(2100)) as List<dynamic>)) (o.entityId as String, o.kind as OutboxKind)];

    test('gắn mới → thao tác create; gắn lại cùng khóa → update; khóa là "sự kiện|thời điểm" hoặc "sự kiện|series"', () async {
      await repo.link(link('e1', 'n1', DateTime.utc(2026, 11, 2, 2)));
      await repo.link(link('e1', 'n2', DateTime.utc(2026, 11, 2, 2)));
      await repo.link(link('e1', 'ser'));
      expect(await ops(), [('e1|${DateTime.utc(2026, 11, 2, 2).millisecondsSinceEpoch}', OutboxKind.create), ('e1|${DateTime.utc(2026, 11, 2, 2).millisecondsSinceEpoch}', OutboxKind.update), ('e1|series', OutboxKind.create)]);
    });

    test('gỡ theo sự kiện/ghi chú → một thao tác delete cho MỖI liên kết bị gỡ; không có gì để gỡ thì không ghi gì', () async {
      await repo.link(link('e1', 'a', DateTime.utc(2026, 11, 2, 2)));
      await repo.link(link('e1', 'ser'));
      await repo.link(link('e2', 'ser2'));
      final before = (await ops()).length;
      await repo.unlinkEvent('e1');
      await repo.unlinkNote('ser2');
      await repo.unlinkEvent('khong-co');
      await repo.unlinkNote('khong-co');
      final added = (await ops()).skip(before).toList();
      expect(added.map((e) => e.$2), [OutboxKind.delete, OutboxKind.delete, OutboxKind.delete]);
      expect(added.map((e) => e.$1).toSet(), {'e1|${DateTime.utc(2026, 11, 2, 2).millisecondsSinceEpoch}', 'e1|series', 'e2|series'});
    });

    test('payload mang sự kiện, thời điểm (ISO UTC hoặc null) và ghi chú', () async {
      expect(eventNotePayload(link('e1', 'n1', DateTime.utc(2026, 11, 2, 2))), {'eventId': 'e1', 'occurrenceUtc': '2026-11-02T02:00:00.000Z', 'noteId': 'n1'});
      expect(eventNotePayload(link('e1', 'n1')), {'eventId': 'e1', 'occurrenceUtc': null, 'noteId': 'n1'});
      await repo.link(link('e1', 'n1', DateTime.utc(2026, 11, 2, 2)));
      final op = (await db.outbox.ready(DateTime.utc(2100)) as List<dynamic>).single;
      expect(jsonDecode(op.payload as String), eventNotePayload(link('e1', 'n1', DateTime.utc(2026, 11, 2, 2))));
    });

    test('không có outbox thì vẫn ghi bình thường', () async {
      final plain = DriftEventNotesRepository(memoryDb());
      await plain.link(link('e1', 'n1'));
      expect(await plain.load(), hasLength(1));
    });
  });
}
