import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/features/calendar/widgets/day_tasks.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q296: việc sinh từ khối khi khối hay ghi chú không còn.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final l = lookupAppLocalizations(const Locale('vi'));
final _day = DateTime(2026, 12, 26);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);
  late AppDatabase db;

  NoteRecord note(String id, {List<String> blocks = const ['k'], DateTime? deletedAt}) => NoteRecord(
        doc: NoteDocument(id: id, title: 'Ghi chú', blocks: [for (final b in blocks) DocBlock(id: b, kind: DocBlockKind.task, text: 'làm')]),
        updatedAt: DateTime.utc(2026, 12, 26),
        deletedAt: deletedAt,
      );
  DayTask task(String id, {String noteId = '', String blockId = ''}) => DayTask.dated(id: id, title: 'Việc $id', dueDate: _day, noteId: noteId, blockId: blockId, revision: 1);

  AppDatabase open() {
    final d = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(d.close);
    return d;
  }

  test('ghi chú ở thùng rác: việc của nó không hiện (nên không nhắc), khôi phục thì hiện lại; xóa hẳn hay chưa kéo về thì việc còn', () async {
    db = open();
    await db.notes.upsert(note('n1'));
    for (final t in [task('tu-do'), task('cua-n1', noteId: 'n1', blockId: 'k'), task('mo-coi', noteId: 'khong-co', blockId: 'k')]) {
      await db.tasks.upsert(t);
    }
    Future<List<String>> visible() async => [for (final t in await db.tasks.visible()) t.id]..sort();
    expect(await visible(), ['cua-n1', 'mo-coi', 'tu-do']);
    await db.notes.softDelete('n1', by: 'u2', at: _day);
    expect(await visible(), ['mo-coi', 'tu-do']);
    expect((await db.tasks.all()).length, 3, reason: 'không xóa việc của người dùng');
    await db.notes.restore('n1');
    expect(await visible(), ['cua-n1', 'mo-coi', 'tu-do']);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  late ProviderContainer c;
  Future<void> boot(WidgetTester tester, {NoteRecord? linked}) async {
    await tester.binding.setSurfaceSize(const Size(402, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    db = open();
    c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue('u1'),
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => _day),
    ]);
    await tester.runAsync(() async {
      if (linked != null) await db.notes.upsert(linked);
      await db.tasks.upsert(task('v', noteId: 'n1', blockId: 'k'));
    });
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        theme: buildTheme(Brightness.light),
        routerConfig: GoRouter(routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(body: Consumer(builder: (context, ref, _) {
              final data = ref.watch(tasksProvider).asData?.value;
              return ListView(children: [for (final t in data?.tasks ?? const <DayTask>[]) TaskLine(key: ValueKey(t.id), task: t, labels: ref.watch(calendarLabelsProvider), canEdit: true)]);
            })),
          ),
        ]),
      ),
    ));
    await settle(tester);
    await tester.tap(find.byKey(const Key('task-open-v')));
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    c.dispose();
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(seconds: 5));
    }
  }

  Future<void> rename(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('task-title-field')), 'Tên mới');
    await tester.tap(find.byKey(const Key('task-save')));
    await settle(tester);
    expect((await tester.runAsync(() => db.tasks.byId('v')))!.title, 'Tên mới');
  }

  testWidgets('khối còn: tên sửa ở ghi chú như cũ', (tester) async {
    await boot(tester, linked: note('n1'));
    expect(find.text(l.dayTaskFromNote), findsOneWidget);
    expect(find.byKey(const Key('task-title-field')), findsNothing);
    await close(tester);
  });

  testWidgets('khối đã bị xóa: nói rõ, đổi được tên, vẫn mở được ghi chú', (tester) async {
    await boot(tester, linked: note('n1', blocks: const ['khac']));
    expect(find.text(l.dayTaskBlockGone), findsOneWidget);
    expect(find.byKey(const Key('task-open-note')), findsOneWidget);
    await rename(tester);
    await close(tester);
  });

  testWidgets('ghi chú không còn: không có lối mở dẫn tới trang lỗi, đổi được tên', (tester) async {
    await boot(tester);
    expect(find.text(l.dayTaskNoteGone), findsOneWidget);
    expect(find.byKey(const Key('task-open-note')), findsNothing);
    await rename(tester);
    await close(tester);
  });
}
