import 'dart:async';

import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/local_migration_offer.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/migration/local_migration_store.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/local_migration_providers.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));
final t0 = DateTime.utc(2026, 5, 1, 9);

/// Q179 (lát M2 của MIGRATION-DESIGN): hộp hỏi "Đưa dữ liệu trên máy này vào tài khoản?" sau đăng nhập: các nhánh đưa / để sau / không đưa / ngắt giữa chừng.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  late AppDatabase source, target;
  late InMemoryLocalMigrationStore store;
  var locked = <String>{};
  var opSeq = 0;
  var failOnce = false;
  Completer<void>? gate;

  setUp(() async {
    opSeq = 0;
    locked = {};
    failOnce = false;
    gate = null;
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
        isLocked: locked.contains,
        store: store,
        batchSize: 1,
        onBatch: (_) async {
          if (failOnce) {
            failOnce = false;
            throw StateError('mất kết nối');
          }
          await gate?.future;
        },
      );

  Future<void> pump(WidgetTester tester, {LocalDataMigrator? m, bool noMigrator = false, String lang = 'vi', bool dark = false, double scale = 1}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final mig = noMigrator ? null : (m ?? migrator());
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      localMigratorProvider.overrideWith((ref) async => mig),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
        home: const Scaffold(body: LocalMigrationHost(child: Text('HOME'))),
      ),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
  }

  Future<List<OutboxOp>> pending() => target.outbox.byStatus(OutboxStatus.pending);

  group('không hỏi khi không cần', () {
    testWidgets('không có bộ chuyển (chưa đăng nhập thật / không có DB local)', (tester) async {
      await pump(tester, noMigrator: true);
      expect(find.byKey(const Key('local-mig')), findsNothing);
      expect(find.text('HOME'), findsOneWidget);
    });

    testWidgets('đã xử lý (đã chọn "Không đưa" trước đó): không hỏi', (tester) async {
      await migrator().decline();
      await pump(tester);
      expect(find.byKey(const Key('local-mig')), findsNothing);
    });
  });

  group('hộp hỏi', () {
    testWidgets('hiện số ghi chú/việc/sự kiện và lời trấn an dữ liệu trên máy không bị xóa', (tester) async {
      locked = {'n1'};
      await pump(tester);
      expect(find.byKey(const Key('local-mig')), findsOneWidget);
      expect(find.text(vi.localMigTitle), findsOneWidget);
      expect(find.text(vi.localMigCounts(2, 1, 0)), findsOneWidget);
      expect(find.text(vi.localMigKeepNote), findsOneWidget);
    });

    testWidgets('"Để sau": đóng, không đưa gì, không ghi dấu (lần mở sau vẫn hỏi), DB local nguyên vẹn', (tester) async {
      await pump(tester);
      await tapKey(tester, 'local-mig-later');
      expect(find.byKey(const Key('local-mig')), findsNothing);
      expect(await target.notes.listActive(), isEmpty);
      expect(await store.read(), isNull);
      expect(await source.notes.byId('n1'), isNotNull);
      expect(await migrator().shouldPrompt(), true);
    });

    testWidgets('"Không đưa": ghi dấu đã xử lý, không đưa gì, DB local nguyên vẹn, không hỏi lại', (tester) async {
      await pump(tester);
      await tapKey(tester, 'local-mig-never');
      expect(find.byKey(const Key('local-mig')), findsNothing);
      expect((await store.read())!.state, LocalMigrationState.declined);
      expect(await target.notes.listActive(), isEmpty);
      expect(await source.notes.byId('n1'), isNotNull);
      expect(await migrator().shouldPrompt(), false);
    });
  });

  group('đưa vào', () {
    testWidgets('đang chạy: hiện tiến độ, không có nút bấm nhầm; xong: tóm tắt đủ số liệu, ghi chú khóa ở lại máy này, không vào outbox', (tester) async {
      locked = {'n1'};
      gate = Completer<void>();
      await pump(tester);
      await tester.tap(find.byKey(const Key('local-mig-do')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      expect(find.byKey(const Key('local-mig-progress')), findsOneWidget);
      expect(find.byKey(const Key('local-mig-do')), findsNothing);
      expect(find.byKey(const Key('local-mig-never')), findsNothing);
      gate!.complete();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.byKey(const Key('local-mig-done')), findsOneWidget);
      expect(find.text(vi.localMigDoneText(1, 1, 0)), findsOneWidget);
      expect(find.text(vi.localMigLockedNote(1)), findsOneWidget);
      expect(await target.notes.byId('n1'), isNotNull, reason: 'bản sao chỉ ở máy này');
      expect(await target.notes.byId('n2'), isNotNull);
      expect([for (final o in await pending()) if (o.entity == 'note') o.entityId], ['n2']);
      expect((await store.read())!.state, LocalMigrationState.done);
      await tapKey(tester, 'local-mig-close');
      expect(find.byKey(const Key('local-mig')), findsNothing);
      expect(await source.notes.byId('n1'), isNotNull);
    });

    testWidgets('bị ngắt giữa chừng: báo "chưa xong", dữ liệu đã đưa giữ nguyên, dấu còn dở; "Thử lại" chạy tiếp tới xong, không nhân đôi', (tester) async {
      failOnce = true;
      await pump(tester);
      await tapKey(tester, 'local-mig-do');
      expect(find.byKey(const Key('local-mig-fail')), findsOneWidget);
      expect(find.text(vi.localMigFailTitle), findsOneWidget);
      expect((await store.read())!.state, LocalMigrationState.inProgress);
      await tapKey(tester, 'local-mig-retry');
      expect(find.byKey(const Key('local-mig-done')), findsOneWidget);
      expect((await target.notes.listActive()).length, 2);
      expect([for (final o in await pending()) if (o.entity == 'note' && o.kind == OutboxKind.create) o.entityId], ['n1', 'n2']);
    });

    testWidgets('lỗi rồi chọn "Đóng": đóng hộp, dấu vẫn dở nên lần mở sau hỏi tiếp', (tester) async {
      failOnce = true;
      await pump(tester);
      await tapKey(tester, 'local-mig-do');
      await tapKey(tester, 'local-mig-close');
      expect(find.byKey(const Key('local-mig')), findsNothing);
      expect(await migrator().shouldPrompt(), true);
    });
  });

  group('ngôn ngữ, cỡ chữ, giao diện sáng/tối', () {
    for (final lang in ['vi', 'en', 'ja']) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('$lang chữ ${scale * 100}%: ba trạng thái không tràn', (tester) async {
          locked = {'n1'};
          failOnce = true;
          await pump(tester, lang: lang, scale: scale);
          expect(find.byKey(const Key('local-mig')), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tapKey(tester, 'local-mig-do');
          expect(find.byKey(const Key('local-mig-fail')), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tapKey(tester, 'local-mig-retry');
          expect(find.byKey(const Key('local-mig-done')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }

    for (final dark in [false, true]) {
      testWidgets('ảnh hộp hỏi ${dark ? 'tối' : 'sáng'}', (tester) async {
        locked = {'n1'};
        await pump(tester, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/prompt_${dark ? 'dark' : 'light'}.png'));
      });
    }

    testWidgets('ảnh tóm tắt sáng', (tester) async {
      locked = {'n1'};
      await pump(tester);
      await tapKey(tester, 'local-mig-do');
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/done_light.png'));
    });
  });
}
