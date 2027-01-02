import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/migration/local_migration_store.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/local_migration_providers.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/features/settings/local_data_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));
final t0 = DateTime.utc(2026, 5, 1, 9);

/// Q183 (lát M3): mục Cài đặt "Dữ liệu trên máy này": trạng thái, đưa vào/tiếp tục, hoàn tác 7 ngày có xác nhận, dừng vì hạn mức.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  late AppDatabase source, target;
  late InMemoryLocalMigrationStore store;
  late DateTime clock;
  var pause = false;
  var opSeq = 0;

  setUp(() async {
    opSeq = 0;
    pause = false;
    clock = t0;
    source = AppDatabase(NativeDatabase.memory());
    target = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    store = InMemoryLocalMigrationStore();
    addTearDown(source.close);
    addTearDown(target.close);
    for (final id in ['n1', 'n2']) {
      await source.notes.insert(NoteRecord(
        doc: NoteDocument(id: id, title: 'T $id', folderId: '', revision: 3, blocks: [DocBlock(id: '$id-b', kind: DocBlockKind.paragraph, text: 'x')]),
        updatedAt: t0,
        pinned: false,
        colorIndex: 0,
        icon: '',
        authorId: 'local',
        tagIds: const [],
      ));
    }
    await source.tasks.upsert(DayTask.dated(id: 'k1', title: 'Việc', dueDate: DateTime.utc(2026, 5, 2), assigneeId: 'local', revision: 3));
  });

  LocalDataMigrator migrator() => LocalDataMigrator(
        source: source,
        target: target,
        uid: 'u1',
        outbox: OutboxRecorder(target, now: () => t0, newOpId: () => 'op${++opSeq}'),
        isLocked: (_) => false,
        store: store,
        batchSize: 1,
        pauseWhen: () async => pause,
        now: () => clock,
      );

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> pump(WidgetTester tester, {bool noMigrator = false, String lang = 'vi', bool dark = false, double scale = 1}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final mig = noMigrator ? null : migrator();
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      localMigratorProvider.overrideWith((ref) async => mig),
    ]);
    addTearDown(c.dispose);
    final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => const Scaffold(body: LocalDataPage()))]);
    addTearDown(router.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      ),
    ));
    await settle(tester);
  }

  String statusText(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('local-data-status'))).data!;

  test('mục "Dữ liệu trên máy này" nằm trong nhóm Dữ liệu của Cài đặt và dẫn tới màn thật', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'local-data');
    expect(item.route, '/settings/local-data');
  });

  testWidgets('chưa đăng nhập thật / không có tệp local: chỉ giải thích, không có nút', (tester) async {
    await pump(tester, noMigrator: true);
    expect(find.byKey(const Key('local-data-none')), findsOneWidget);
    expect(find.byKey(const Key('local-data-move')), findsNothing);
    expect(find.byKey(const Key('local-data-undo')), findsNothing);
  });

  testWidgets('chưa đưa: hiện số liệu, trạng thái, nút Đưa vào tài khoản mở hộp hỏi; chưa có Hoàn tác', (tester) async {
    await pump(tester);
    expect(statusText(tester), vi.localDataStateNever);
    expect(tester.widget<Text>(find.byKey(const Key('local-data-counts'))).data, vi.localMigCounts(2, 1, 0));
    expect(find.byKey(const Key('local-data-undo')), findsNothing);
    await tester.tap(find.byKey(const Key('local-data-move')));
    await settle(tester);
    expect(find.byKey(const Key('local-mig')), findsOneWidget);
    await tester.tap(find.byKey(const Key('local-mig-do')));
    await settle(tester);
    expect(find.byKey(const Key('local-mig-done')), findsOneWidget);
    await tester.tap(find.byKey(const Key('local-mig-close')));
    await settle(tester);
    expect(statusText(tester), vi.localDataStateDone);
    expect(find.byKey(const Key('local-data-undo')), findsOneWidget);
    expect(find.byKey(const Key('local-data-move')), findsNothing, reason: 'xong rồi: không còn nút đưa');
  });

  testWidgets('hoàn tác: hỏi xác nhận; Giữ lại thì không đổi; Hoàn tác gỡ bản ghi, báo kết quả, ẩn nút', (tester) async {
    await tester.runAsync(() => migrator().run());
    clock = t0.add(const Duration(days: 2));
    await pump(tester);
    expect(find.text(vi.localDataUndoInfo(5)), findsOneWidget);
    await tester.tap(find.byKey(const Key('local-data-undo')));
    await settle(tester);
    expect(find.byKey(const Key('local-data-undo-ask')), findsOneWidget);
    await tester.tap(find.byKey(const Key('local-data-undo-cancel')));
    await settle(tester);
    expect(await tester.runAsync(() => target.notes.byId('n1')), isNotNull);

    await tester.tap(find.byKey(const Key('local-data-undo')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('local-data-undo-confirm')));
    await settle(tester);
    expect(find.byKey(const Key('local-data-undo-result')), findsOneWidget);
    expect(find.text(vi.localDataUndoResult(3)), findsOneWidget);
    expect(await tester.runAsync(() => target.notes.byId('n1')), isNull);
    expect(await tester.runAsync(() => source.notes.byId('n1')), isNotNull, reason: 'DB local không bị đụng');
    expect(find.byKey(const Key('local-data-undo')), findsNothing);
    expect(statusText(tester), vi.localDataStateNever);
  });

  testWidgets('quá 7 ngày: không còn nút Hoàn tác', (tester) async {
    await tester.runAsync(() => migrator().run());
    clock = t0.add(const Duration(days: 7, hours: 1));
    await pump(tester);
    expect(statusText(tester), vi.localDataStateDone);
    expect(find.byKey(const Key('local-data-undo')), findsNothing);
  });

  testWidgets('chạm hạn mức giữa lượt: hộp hiện "Tạm dừng", trang ghi "Đã dừng giữa chừng" và nút Tiếp tục đưa; bỏ cờ rồi tiếp thì xong, không nhân đôi', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('local-data-move')));
    await settle(tester);
    pause = true;
    await tester.tap(find.byKey(const Key('local-mig-do')));
    await settle(tester);
    expect(find.byKey(const Key('local-mig-paused')), findsOneWidget);
    expect(find.text(vi.localMigPausedTitle), findsOneWidget);
    await tester.tap(find.byKey(const Key('local-mig-close')));
    await settle(tester);
    expect(statusText(tester), vi.localDataStateInProgress);
    expect(find.text(vi.localDataResume), findsOneWidget);

    pause = false;
    await tester.tap(find.byKey(const Key('local-data-move')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('local-mig-do')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('local-mig-close')));
    await settle(tester);
    expect(statusText(tester), vi.localDataStateDone);
    expect((await tester.runAsync(() => target.notes.listActive()))!.length, 2);
  });

  for (final lang in ['vi', 'en', 'ja']) {
    testWidgets('chữ 200% ($lang), sáng/tối: không tràn', (tester) async {
      await tester.runAsync(() => migrator().run());
      for (final dark in [false, true]) {
        await pump(tester, lang: lang, dark: dark, scale: 2);
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('local-data-undo')), findsOneWidget);
      }
    });
  }

  testWidgets('ảnh chụp sáng/tối khi đã đưa và còn hoàn tác', (tester) async {
    await tester.runAsync(() => migrator().run());
    clock = t0.add(const Duration(days: 2));
    await pump(tester);
    await expectLater(find.byType(LocalDataPage), matchesGoldenFile('goldens/local_data_light.png'));
    await pump(tester, dark: true);
    await expectLater(find.byType(LocalDataPage), matchesGoldenFile('goldens/local_data_dark.png'));
  });
}
