@Tags(['emulator'])
library;

import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import '../db/db_helper.dart';
import 'pull_engine_test.dart' show Device;

/// Q391, Rules thật: tài liệu đã xóa không cập nhật được, nên hoàn tác phải gỡ rồi tạo mới.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('hoàn tác xóa sự kiện sau khi đã đồng bộ, qua Rules thật', () async {
    final u = 'undo${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    var seq = 0;
    final events = DriftCalendarRepository(a.db, outbox: OutboxRecorder(a.db, now: () => t0, newOpId: () => '$u-${seq++}'), timeZone: () => 'UTC');

    Future<void> send() async {
      await a.db.outbox.clearBackoff();
      final r = await a.sync();
      expect((r.conflicts, r.rejected), (0, 0), reason: '${r.error}');
      expect((await a.db.outbox.counts()).total, 0, reason: '${r.error}');
    }

    final id = '$u-e';
    final event = await events.createEvent(CalendarEvent.allDay(id: id, title: 'Họp', startDate: DateTime.utc(2026, 3, 1)));
    await send();
    await events.deleteEvent(id, revision: event.revision);
    await send();
    await events.createEvent(event);
    await send();
    await events.updateEvent((await a.db.events.byId(id))!.copyWith(title: 'Sau'));
    await send();
    await b.pull.pull();
    expect((await b.db.events.byId(id))!.title, 'Sau');
    expect((await store.get('workspaces/p_$u/events/$id'))!['purged'], false);
  }, skip: emulatorSkipReason);
}
