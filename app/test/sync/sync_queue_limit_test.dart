import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/features/calendar/calendar_offline_page.dart';
import 'package:best_note/features/sync/sync_pending_page.dart';
import 'package:best_note/features/sync/sync_status_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q357: sau lượt nhập lớn hàng đợi có hàng chục nghìn thao tác; màn hình chỉ đọc phần đầu và ghi số còn lại.
Future<AppDatabase> _db(int notes, int events) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  var n = 0;
  final rec = OutboxRecorder(db, now: () => DateTime.utc(2026, 12, 20), newOpId: () => 'o${n++}');
  await rec.recordCreates('note', [for (var i = 0; i < notes; i++) (id: 'n$i', payload: {'title': 'G $i'}, baseRevision: 0)]);
  await rec.recordCreates('event', [for (var i = 0; i < events; i++) (id: 'e$i', payload: {'title': 'S $i'}, baseRevision: 0)]);
  return db;
}

Future<List<OutboxOp>> _queue(AppDatabase db) {
  final c = ProviderContainer(overrides: [
    baseDatabaseProvider.overrideWithValue(db),
    syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.pending))),
  ]);
  addTearDown(c.dispose);
  return c.read(syncQueueProvider.future);
}

void main() {
  setUpAll(loadTestFonts);

  test('chỉ đọc phần đầu hàng đợi, kèm riêng các thao tác sự kiện cho màn lịch ngoại tuyến, theo thứ tự xếp', () async {
    final ops = await _queue(await _db(1000, 30));
    expect(ops.where((o) => o.entity == 'note'), hasLength(syncQueueShown));
    expect([for (final o in ops) if (o.entity == 'note') o.entityId].first, 'n0');
    expect(ops.where((o) => o.entity == 'event'), hasLength(30), reason: 'sự kiện nằm sau 1.000 ghi chú vẫn hiện ở lịch ngoại tuyến');
    expect([for (final o in ops) o.seq], orderedEquals([for (final o in ops) o.seq]..sort()));
    final many = await _queue(await _db(0, 1000));
    expect(many, hasLength(syncQueueShown));
  });

  test('mục xung đột hay bị từ chối nằm sau 200 mục đầu vẫn tới được, số đếm là số thật', () async {
    final db = await _db(1000, 0);
    await db.outbox.markConflict('o700', remotePayload: '{}');
    await db.outbox.markRejected('o900', reason: 'x');
    final c = ProviderContainer(overrides: [baseDatabaseProvider.overrideWithValue(db), appDatabaseProvider.overrideWithValue(db), syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.pending)))]);
    addTearDown(c.dispose);
    expect(await c.read(conflictOpIdsProvider.future), ['o700']);
    expect(await c.read(rejectedOpIdsProvider.future), ['o900']);
    final counts = await db.outbox.counts();
    expect((counts.pending, counts.conflict, counts.rejected), (998, 1, 1));
    expect(await c.read(syncQueueProvider.future), hasLength(syncQueueShown));
  });

  test('số sự kiện đang chờ đếm trên cả hàng đợi', () async {
    final db = await _db(10, 450);
    final c = ProviderContainer(overrides: [baseDatabaseProvider.overrideWithValue(db), syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.pending)))]);
    addTearDown(c.dispose);
    expect(await c.read(syncPendingEventsProvider.future), 450);
  });

  testWidgets('màn lịch ngoại tuyến: danh sách bị cắt thì số đang chờ vẫn là số thật và ghi số còn lại', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 40000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final ops = [for (var i = 0; i < syncQueueShown; i++) OutboxOp(seq: i, opId: '$i', entity: 'event', entityId: 'e$i', kind: OutboxKind.create, payload: '{"title":"S $i"}', baseRevision: 0, createdAt: DateTime.utc(2026, 12, 20))];
    await tester.pumpWidget(ProviderScope(
      overrides: [
        syncQueueProvider.overrideWith((ref) async => ops),
        syncPendingEventsProvider.overrideWith((ref) async => 10000),
      ],
      child: MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const CalendarOfflinePage()),
    ));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('10000'), findsWidgets);
    final more = find.text(lookupAppLocalizations(const Locale('vi')).syncQueueMore(10000 - syncQueueShown));
    expect(more, findsOneWidget);
  });

  Future<void> pump(WidgetTester tester, Widget page, {required int pending, required int shown}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final ops = [for (var i = 0; i < shown; i++) OutboxOp(opId: '$i', entity: 'note', entityId: '$i', kind: OutboxKind.create, payload: '{"title":"G $i"}', baseRevision: 0, createdAt: DateTime.utc(2026, 12, 20))];
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        syncStatusProvider.overrideWith((ref) => Stream.value(SyncStatus(mode: SyncMode.pending, pending: pending))),
        syncQueueProvider.overrideWith((ref) async => ops),
        syncBlockProvider.overrideWithValue(SyncBlock.none),
      ],
      child: MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: page)),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  final l = lookupAppLocalizations(const Locale('vi'));

  test('số còn lại có dấu phân cách hàng nghìn', () {
    expect(l.syncQueueMore(19800), contains('19.800'));
    expect(lookupAppLocalizations(const Locale('en')).syncQueueMore(19800), contains('19,800'));
  });

  for (final (name, page) in [('trạng thái đồng bộ', const SyncStatusPage()), ('đang chờ', const SyncPendingPage())]) {
    testWidgets('màn $name: hàng đợi bị cắt thì ghi số còn lại; đủ hết thì không', (tester) async {
      await pump(tester, page, pending: 20000, shown: syncQueueShown);
      final more = find.text(l.syncQueueMore(20000 - syncQueueShown));
      await tester.scrollUntilVisible(more, 2000, scrollable: find.byType(Scrollable).first, maxScrolls: 100);
      expect(more, findsOneWidget);
      await pump(tester, page, pending: 5, shown: 5);
      expect(find.byKey(const Key('sync-queue-more')), findsNothing);
    });
  }
}
