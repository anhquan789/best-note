import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/daily/daily_note.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/features/calendar/daily_note_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q338: gõ ghi chú ngày rồi rời trang trước khi hẹn giờ tự lưu chạy: trang lưu nốt lúc đã đóng.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final l = lookupAppLocalizations(const Locale('vi'));
final _day = DateTime(2026, 12, 26);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<(AppDatabase, GoRouter)> open(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(db.close);
    // Ghi chú ngày đã có sẵn, chưa ai bấm "Tạo ghi chú" trong lần mở này.
    await tester.runAsync(() => db.notes.upsert(NoteRecord(
          doc: NoteDocument(id: dailyNoteId(_day), title: 'Ghi chú ngày', revision: 1, blocks: const [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: '')]),
          updatedAt: DateTime.utc(2026, 12, 26),
        )));
    final router = GoRouter(initialLocation: '/home', routes: [
      GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
      GoRoute(path: '/page', builder: (_, _) => Scaffold(body: DailyNotePage(day: _day))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        useLocalDataProvider.overrideWithValue(true),
        currentRoleProvider.overrideWith(_Owner.new),
        currentUserIdProvider.overrideWithValue('u1'),
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => _day),
      ],
      child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
    ));
    router.push('/page');
    await settle(tester);
    return (db, router);
  }

  Future<void> typeAndLeave(WidgetTester tester, GoRouter router) async {
    await tester.enterText(find.byKey(const Key('daily-editor')), 'mua sữa');
    router.go('/home'); // chưa tới hẹn giờ 600ms
    await settle(tester);
    expect(find.text('HOME'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  testWidgets('gõ rồi rời trang ngay: ghi chú ngày vẫn được lưu', (tester) async {
    final (db, router) = await open(tester);
    await typeAndLeave(tester, router);
    final saved = await tester.runAsync(() => db.notes.byId(dailyNoteId(_day)));
    expect(saved?.doc.blocks.map((b) => b.text).join(), 'mua sữa');
  });

  testWidgets('gõ rồi rời trang mà lưu hỏng: báo ở trang đang mở', (tester) async {
    final (db, router) = await open(tester);
    await tester.runAsync(() => db.customStatement("CREATE TRIGGER hong BEFORE UPDATE ON notes BEGIN SELECT RAISE(ABORT, 'hong'); END"));
    await typeAndLeave(tester, router);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
