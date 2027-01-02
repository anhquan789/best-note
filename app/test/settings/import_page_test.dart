import 'dart:convert';
import 'dart:typed_data';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/features/settings/import_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);

  Future<ProviderContainer> boot(WidgetTester tester, {PickedImport? Function()? pick, WorkspaceRole role = WorkspaceRole.owner}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(() => _Role(role)),
      if (pick != null) importPickerProvider.overrideWithValue(() async => pick()),
    ]);
    addTearDown(c.dispose);
    await tester.runAsync(() => c.read(noteDocumentsRepositoryProvider).create(const NoteDocument(id: 'cu', title: 'Có sẵn', blocks: [])));
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: ImportPage()))));
    await tester.pump();
    return c;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<List<String>> titles(WidgetTester tester, ProviderContainer c) async => (await tester.runAsync(() async => [for (final n in await c.read(appDatabaseProvider).notes.listActive()) n.doc.title]..sort()))!;

  PickedImport md() => (name: 'a.md', bytes: Uint8List.fromList(utf8.encode('# Có sẵn\n\n> thẻ: nhập\n\nnội dung\n')));

  test('mục "Nhập ghi chú" trong Cài đặt: người sửa được thấy, người chỉ xem không', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'import');
    expect(item.route, '/settings/import');
    expect(item.visibleTo(WorkspaceRole.editor, signedIn: true), isTrue);
    expect(item.visibleTo(WorkspaceRole.commenter, signedIn: true), isFalse);
    expect(item.visibleTo(WorkspaceRole.viewer, signedIn: true), isFalse);
  });

  testWidgets('chọn tệp → xem trước → nhập thành ghi chú mới (không ghi đè) → Hoàn tác xóa đúng ghi chú vừa nhập', (tester) async {
    final c = await boot(tester, pick: md);
    await tester.tap(find.byKey(const Key('import-pick')));
    await settle(tester);
    expect(find.text('1 ghi chú sẽ được nhập'), findsOneWidget);
    expect(await titles(tester, c), ['Có sẵn'], reason: 'xem trước chưa tạo gì');
    await tester.tap(find.byKey(const Key('import-confirm')));
    await settle(tester);
    expect(await titles(tester, c), ['Có sẵn', 'Có sẵn']);
    expect((await tester.runAsync(() => c.read(appDatabaseProvider).notes.byId('cu')))!.doc.blocks, isEmpty, reason: 'ghi chú cũ không đổi');
    await tester.tap(find.byKey(const Key('import-undo')));
    await settle(tester);
    final left = (await tester.runAsync(() => c.read(appDatabaseProvider).notes.listActive()))!;
    expect([for (final n in left) n.id], ['cu']);
    expect((await tester.runAsync(() => c.read(appDatabaseProvider).tags.all()))!, isEmpty, reason: 'thẻ do lượt nhập tạo cũng gỡ');
  });

  testWidgets('JSON có thư mục: xem trước nói sẽ tạo mấy thư mục, nhập xong ghi chú nằm đúng thư mục (Q290)', (tester) async {
    final json = exportJson(WorkspaceExport(workspaceName: 'Cũ', exportedAt: DateTime.utc(2026, 12, 26), folders: const [
      Folder(id: 'a', name: 'Khách hàng', count: 0, colorIndex: 4),
    ], notes: [
      NoteRecord(doc: const NoteDocument(id: 'x', title: 'Từ tệp', folderId: 'a', blocks: []), updatedAt: DateTime.utc(2026, 12, 26)),
    ]));
    final c = await boot(tester, pick: () => (name: 'du-lieu.json', bytes: Uint8List.fromList(utf8.encode(json))));
    await tester.tap(find.byKey(const Key('import-pick')));
    await settle(tester);
    expect(find.text('1 thư mục mới sẽ được tạo'), findsOneWidget);
    expect(find.textContaining('không nằm trong thư mục'), findsNothing);
    await tester.tap(find.byKey(const Key('import-confirm')));
    await settle(tester);
    final db = c.read(appDatabaseProvider);
    final made = (await tester.runAsync(db.folders.all))!.single;
    expect((await tester.runAsync(db.notes.listActive))!.firstWhere((n) => n.doc.title == 'Từ tệp').doc.folderId, made.id);
  });

  testWidgets('gói có lịch: xem trước nói đủ số sự kiện, việc, mẫu; nhập rồi Hoàn tác (Q292)', (tester) async {
    final json = exportJson(WorkspaceExport(workspaceName: 'Cũ', exportedAt: DateTime.utc(2026, 12, 26), events: [
      CalendarEvent.allDay(id: 'e', title: 'Nghỉ', startDate: DateTime.utc(2027, 1, 1)),
    ], tasks: [
      DayTask.dated(id: 'k', title: 'Việc', dueDate: DateTime.utc(2027, 1, 2)),
      DayTask.dated(id: 'k2', title: ' ', dueDate: DateTime.utc(2027, 1, 2)),
    ]));
    final c = await boot(tester, pick: () => (name: 'du-lieu.json', bytes: Uint8List.fromList(utf8.encode(json))));
    await tester.tap(find.byKey(const Key('import-pick')));
    await settle(tester);
    expect(find.text('1 sự kiện, 1 việc, 0 mẫu sẽ được nhập'), findsOneWidget);
    expect(find.text('1 sự kiện, việc hoặc mẫu không dùng được'), findsOneWidget);
    final db = c.read(appDatabaseProvider);
    await tester.tap(find.byKey(const Key('import-confirm')));
    await settle(tester);
    expect((await tester.runAsync(db.events.all))!.map((e) => e.title), contains('Nghỉ'));
    expect(find.text('Đã nhập 0 ghi chú, 1 sự kiện, 1 việc, 0 mẫu'), findsOneWidget);
    await tester.tap(find.byKey(const Key('import-undo')));
    await settle(tester);
    expect((await tester.runAsync(db.events.all))!, isEmpty);
    expect((await tester.runAsync(db.tasks.all))!, isEmpty);
  });

  testWidgets('tệp hỏng: báo rõ, không tạo gì; hủy chọn thì không đổi gì', (tester) async {
    PickedImport? next = (name: 'a.json', bytes: Uint8List.fromList(utf8.encode('{')));
    final c = await boot(tester, pick: () => next);
    await tester.tap(find.byKey(const Key('import-pick')));
    await settle(tester);
    expect(find.byKey(const Key('import-error')), findsOneWidget);
    expect(find.byKey(const Key('import-confirm')), findsNothing);
    next = null;
    await tester.tap(find.byKey(const Key('import-pick')));
    await settle(tester);
    expect(await titles(tester, c), ['Có sẵn']);
  });

  testWidgets('người chỉ xem mở thẳng đường dẫn: không có nút chọn tệp', (tester) async {
    await boot(tester, role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('import-pick')), findsNothing);
  });

  testWidgets('id trong tệp JSON không ghi đè ghi chú có sẵn', (tester) async {
    final json = jsonEncode({
      'format': 'best-note-export',
      'version': 1,
      'exportedAt': '2026-12-26T00:00:00Z',
      'notes': [
        {'id': 'cu', 'title': 'Giả mạo', 'blocks': [{'id': 'b', 'kind': 'paragraph', 'text': 'x'}], 'revision': 99, 'updatedAt': '2026-12-26T00:00:00Z'},
      ],
    });
    final c = await boot(tester, pick: () => (name: 'du-lieu.json', bytes: Uint8List.fromList(utf8.encode(json))));
    await tester.tap(find.byKey(const Key('import-pick')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('import-confirm')));
    await settle(tester);
    expect(await titles(tester, c), ['Có sẵn', 'Giả mạo']);
    final old = (await tester.runAsync(() => c.read(appDatabaseProvider).notes.byId('cu')))!;
    expect((old.doc.title, old.doc.blocks.length), ('Có sẵn', 0));
  });

  for (final edited in [false, true]) {
    testWidgets('hoàn tác nói đúng ghi chú đi đâu (đã sửa sau khi nhập: $edited)', (tester) async {
      final c = await boot(tester, pick: md);
      final l = lookupAppLocalizations(const Locale('vi'));
      await tester.tap(find.byKey(const Key('import-pick')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('import-confirm')));
      await settle(tester);
      if (edited) {
        await tester.runAsync(() async {
          final repo = c.read(noteDocumentsRepositoryProvider);
          final made = (await c.read(appDatabaseProvider).notes.listActive()).firstWhere((n) => n.id != 'cu');
          await repo.save((await repo.load(made.id)).copyWith(title: 'Tôi viết thêm'));
        });
      }
      await tester.tap(find.byKey(const Key('import-undo')));
      await settle(tester);
      final trashed = await tester.runAsync(() => c.read(appDatabaseProvider).notes.listTrashed());
      expect(trashed, hasLength(edited ? 1 : 0));
      expect(find.text(edited ? l.importUndoneTrash(1) : l.importUndoneAll), findsOneWidget);
    });
  }
}
