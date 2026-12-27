import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/features/calendar/calendar_event_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Q333: "Tạo ghi chú" trên trang sự kiện ghi ghi chú rồi gắn. Đứt ở lần ghi sau hay lúc hoàn tất thì không được còn một nửa.
/// Chặn cả lệnh xóa ghi chú để việc "bỏ ghi chú vừa tạo" không chạy được, như khi app bị tắt giữa hai lần ghi.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);
  final start = DateTime.utc(2026, 10, 26, 7);

  /// Drift chạy ngoài đồng hồ giả của widget test: nhường thời gian thật xen với vẽ lại.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<T> real<T>(WidgetTester tester, Future<T> Function() f) async => (await tester.runAsync(f)) as T;

  Future<AppDatabase> open(WidgetTester tester, {String? rrule, bool occurrence = false}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(db.close);
    await real(tester, () => db.events.upsert(CalendarEvent.timed(id: 'ev', title: 'Họp kế hoạch', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'UTC', rrule: rrule)));
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => CalendarEventPage(eventId: 'ev', occurrenceStart: occurrence ? start : null)),
      GoRoute(path: '/notes/edit/:id', builder: (_, s) => const Scaffold(body: Text('EDITOR'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        useLocalDataProvider.overrideWithValue(true),
        currentRoleProvider.overrideWith(_Owner.new),
        currentUserIdProvider.overrideWithValue('u1'),
        clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10)),
        baseDatabaseProvider.overrideWithValue(db),
        appDatabaseProvider.overrideWithValue(db),
      ],
      child: MaterialApp.router(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, routerConfig: router),
    ));
    await settle(tester);
    return db;
  }

  Future<(int, int, int, String)> state(AppDatabase db) async => (
        (await db.raw('SELECT id FROM notes')).length,
        (await db.raw('SELECT seq FROM outbox')).length,
        (await db.raw('SELECT event_id FROM event_notes')).length,
        (await db.events.byId('ev'))!.noteId,
      );

  Future<void> expectFailsCleanly(WidgetTester tester, AppDatabase db, String button, List<String> triggers) async {
    for (final t in triggers) {
      await real(tester, () => db.customStatement(t));
    }
    await tester.tap(find.byKey(Key(button)));
    await settle(tester);
    expect(await real(tester, () => state(db)), (0, 0, 0, ''), reason: 'ghi chú, hàng đợi, liên kết, mã ghi chú của sự kiện');
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('EDITOR'), findsNothing);
    await real(tester, () async {
      for (final r in await db.raw("SELECT name FROM sqlite_master WHERE type = 'trigger' AND name LIKE 'x%'")) {
        await db.customStatement('DROP TRIGGER ${r['name']}');
      }
    });
    await tester.tap(find.byKey(Key(button)));
    await settle(tester);
    expect((await real(tester, () => state(db))).$1, 1, reason: 'bấm lại được');
    expect(find.text('EDITOR'), findsOneWidget);
  }

  const noCleanup = "CREATE TRIGGER x_del BEFORE DELETE ON notes BEGIN SELECT RAISE(ABORT, 'x'); END";
  String abort(String name, String when) => "CREATE TRIGGER $name BEFORE $when BEGIN SELECT RAISE(ABORT, 'x'); END";

  /// Khóa ngoài kiểm lúc COMMIT: mọi lần ghi đều qua, chỉ bước hoàn tất hỏng.
  Future<List<String>> failCommit(AppDatabase db) async {
    await db.customStatement('CREATE TABLE t_cha (id INTEGER PRIMARY KEY)');
    await db.customStatement('CREATE TABLE t_con (x INTEGER REFERENCES t_cha(id) DEFERRABLE INITIALLY DEFERRED)');
    return ['CREATE TRIGGER x_commit AFTER INSERT ON notes BEGIN INSERT INTO t_con VALUES (1); END'];
  }

  testWidgets('sự kiện một lần: gắn hỏng thì không còn ghi chú mồ côi', (tester) async {
    final db = await open(tester);
    await expectFailsCleanly(tester, db, 'event-note-create', [abort('x_up', 'UPDATE ON events'), abort('x_in', 'INSERT ON events'), noCleanup]);
  });

  testWidgets('sự kiện một lần: hỏng lúc hoàn tất thì không để lại gì', (tester) async {
    final db = await open(tester);
    await expectFailsCleanly(tester, db, 'event-note-create', await real(tester, () => failCommit(db)));
  });

  testWidgets('một buổi của chuỗi: gắn hỏng thì không còn ghi chú mồ côi', (tester) async {
    final db = await open(tester, rrule: 'FREQ=WEEKLY', occurrence: true);
    await expectFailsCleanly(tester, db, 'event-note-create-occ', [abort('x_link', 'INSERT ON event_notes'), noCleanup]);
  });

  testWidgets('cả chuỗi: hỏng lúc hoàn tất thì không để lại gì', (tester) async {
    final db = await open(tester, rrule: 'FREQ=WEEKLY', occurrence: true);
    await expectFailsCleanly(tester, db, 'event-note-create-series', await real(tester, () => failCommit(db)));
  });

  /// Bấm nút khi DB đang bận, rời trang, rồi mới cho DB chạy tiếp: việc ghi diễn ra sau khi trang đã đóng.
  Future<void> leaveWhileSaving(WidgetTester tester, AppDatabase db) async {
    final gate = Completer<void>();
    final busy = db.transaction(() => gate.future);
    await settle(tester);
    final router = GoRouter.of(tester.element(find.byType(CalendarEventPage)));
    await tester.tap(find.byKey(const Key('event-note-create')));
    router.go('/notes/edit/khac');
    await settle(tester);
    expect(find.byType(CalendarEventPage), findsNothing);
    gate.complete();
    await real(tester, () => busy);
    await settle(tester);
    expect(tester.takeException(), isNull);
  }

  testWidgets('rời trang trong lúc lưu: ghi chú vẫn được tạo và gắn trọn vẹn', (tester) async {
    final db = await open(tester);
    await leaveWhileSaving(tester, db);
    final s = await real(tester, () => state(db));
    expect((s.$1, s.$4.isNotEmpty), (1, true));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('rời trang rồi mới hỏng: báo ở trang đang mở, không lỗi ngầm, không để lại gì', (tester) async {
    final db = await open(tester);
    for (final t in await real(tester, () => failCommit(db))) {
      await real(tester, () => db.customStatement(t));
    }
    await leaveWhileSaving(tester, db);
    expect(find.byType(SnackBar), findsOneWidget);
    expect((await real(tester, () => state(db))).$1, 0);
  });
}
