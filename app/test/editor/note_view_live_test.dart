import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/skeleton.dart';
import 'package:best_note/core/utils/calendar_dates.dart';
import 'package:best_note/data/daily/daily_note.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/daily_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/features/calendar/daily_note_page.dart';
import 'package:best_note/features/editor/note_find_page.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q285: màn xem ghi chú và ghi chú ngày tự cập nhật khi có bản kéo về từ máy khác.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final _day = DateTime(2026, 12, 26);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);
  late AppDatabase db;
  late ProviderContainer c;

  NoteRecord rec(String id, String text, int revision, {DateTime? deletedAt}) => NoteRecord(
        doc: NoteDocument(id: id, title: 'Ghi chú', revision: revision, blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: text)]),
        updatedAt: DateTime.utc(2026, 12, 26),
        deletedAt: deletedAt,
      );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, Widget page, NoteRecord start, {Future<void> Function()? before}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(db.close);
    c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue('u1'),
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => _day),
    ]);
    await tester.runAsync(() => db.notes.upsert(start));
    if (before != null) await tester.runAsync(before);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: InheritedGoRouter(goRouter: GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => const SizedBox())]), child: Scaffold(body: page)))));
    await settle(tester);
  }

  /// Như lượt kéo về xong: dữ liệu vào DB rồi báo "đã ghi".
  Future<void> pulled(WidgetTester tester, NoteRecord r) async {
    await tester.runAsync(() => db.notes.upsert(r));
    c.read(localWriteTickProvider.notifier).bump();
    await tester.pump();
    expect(find.byType(NotesSkeleton), findsNothing, reason: 'không nháy khung xương');
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    c.dispose(); // đồng hồ "bây giờ" của app sống theo container, không theo màn
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(seconds: 5));
    }
  }

  testWidgets('màn xem ghi chú: bản mới tự hiện; bị xóa ở máy khác thì báo không còn', (tester) async {
    await open(tester, const NoteFindPage(noteId: 'n1'), rec('n1', 'bản cũ', 1));
    expect(find.textContaining('bản cũ'), findsOneWidget);
    await pulled(tester, rec('n1', 'bản từ máy khác', 2));
    expect(find.textContaining('bản từ máy khác'), findsOneWidget);
    await pulled(tester, rec('n1', 'bản từ máy khác', 3, deletedAt: _day));
    expect(find.text('Ghi chú có thể đã bị xóa hoặc chuyển vào thùng rác.'), findsOneWidget);
    await close(tester);
  });

  String daily() => dailyNoteId(_day);
  String editor(WidgetTester tester) => tester.widget<TextField>(find.byKey(const Key('daily-editor'))).controller!.text;

  testWidgets('ghi chú ngày: bản mới tự hiện khi không đang gõ; đang gõ thì không bị đè', (tester) async {
    await open(tester, DailyNotePage(day: _day), rec(daily(), 'bản cũ', 1));
    expect(editor(tester), 'bản cũ');
    await pulled(tester, rec(daily(), 'bản từ máy khác', 2));
    expect(editor(tester), 'bản từ máy khác');
    await tester.enterText(find.byKey(const Key('daily-editor')), 'đang gõ dở');
    await pulled(tester, rec(daily(), 'bản mới hơn', 3));
    expect(editor(tester), 'đang gõ dở');
    await close(tester);
  });

  testWidgets('ghi chú ngày bị xóa ở máy khác: hiện thông báo, không còn ô soạn hay nút tạo', (tester) async {
    await open(tester, DailyNotePage(day: _day), rec(daily(), 'nội dung', 1));
    await pulled(tester, rec(daily(), 'nội dung', 2, deletedAt: _day));
    expect(find.byKey(const Key('daily-editor')), findsNothing);
    expect(find.text('Ghi chú có thể đã bị xóa hoặc chuyển vào thùng rác.'), findsOneWidget);
    await close(tester);
  });

  testWidgets('mở từ lịch ngày khi ghi chú ngày đang ở thùng rác: không hiện ô soạn (gõ vào sẽ mất chữ)', (tester) async {
    // Lịch ngày đang theo dõi provider nên giá trị null đã có sẵn trước khi mở màn.
    await open(tester, DailyNotePage(day: _day), rec(daily(), 'nội dung', 1, deletedAt: _day), before: () async {
      c.listen(dailyNoteProvider(dateKey(_day)), (_, _) {});
      await c.read(dailyNoteProvider(dateKey(_day)).future);
    });
    expect(find.byKey(const Key('daily-editor')), findsNothing);
    expect(find.text('Ghi chú có thể đã bị xóa hoặc chuyển vào thùng rác.'), findsOneWidget);
    await close(tester);
  });
}
