import 'dart:io';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_attachments_repository.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_folders_repository.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/features/attachments/attachments_page.dart';
import 'package:best_note/features/attachments/note_images_page.dart';
import 'package:best_note/features/calendar/calendar_list_page.dart';
import 'package:best_note/features/calendar/daily_note_page.dart';
import 'package:best_note/features/folders/folders_page.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Ws extends CurrentWorkspaceIdNotifier {
  _Ws(this.id);
  final String id;
  @override
  String build() => id;
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Q249: "cả team cùng xem" chỉ đúng ở không gian chung đang đồng bộ.
const _keys = ['notesEmptyText', 'calEmptyText', 'foldersEmptyText', 'attachmentEmptyText', 'imageEmptyText', 'dailyGhostText'];
const _team = {'vi': 'cả team', 'en': 'whole team', 'ja': 'チーム全員'};

final _pages = <String, Widget>{
  'ghi chú': const NotesPage(scenario: 'empty'),
  'lịch': const CalendarListPage(),
  'thư mục': const FoldersPage(),
  'tệp đính kèm': const AttachmentsPage(noteId: 'n1'),
  'ảnh': const NoteImagesPage(noteId: 'n1'),
  'ghi chú hằng ngày': DailyNotePage(day: DateTime(2031, 3, 3)),
};

Future<void> _pump(WidgetTester tester, Widget page, {required String ws, required SyncBlock block, required String lang}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => Scaffold(body: page))]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      currentWorkspaceIdProvider.overrideWith(() => _Ws(ws)),
      syncBlockProvider.overrideWithValue(block),
      currentRoleProvider.overrideWith(_Owner.new),
      foldersRepositoryProvider.overrideWithValue(FakeFoldersRepository(FakeFoldersScenario.empty)),
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(FakeCalendarScenario.empty)),
      attachmentsRepositoryProvider.overrideWithValue(FakeAttachmentsRepository(seed: false)),
    ],
    child: MaterialApp.router(
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(Brightness.light),
      routerConfig: router,
    ),
  ));
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 600));
  }
}

/// Câu nhắc cả nhóm đang hiện trên màn.
Finder _teamText(String lang) => find.textContaining(RegExp(_team[lang]!, caseSensitive: false));

void main() {
  setUpAll(loadTestFonts);

  test('không màn nào dùng thẳng câu nhắc cả team', () {
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.path.replaceAll('\\', '/');
      if (!path.endsWith('.dart') || path.startsWith('lib/l10n/')) continue;
      for (final (i, line) in f.readAsLinesSync().indexed) {
        for (final k in _keys) {
          if (RegExp('\\.$k\\b').hasMatch(line) && !line.contains('teamCopy(')) bad.add('$path:${i + 1} $k');
        }
      }
    }
    expect(bad, isEmpty);
  });

  for (final MapEntry(key: name, value: page) in _pages.entries) {
    for (final lang in _team.keys) {
      for (final (label, ws, block) in [
        ('không gian cá nhân', 'p_u1', SyncBlock.none),
        ('không gian trên máy', 'local-ws', SyncBlock.notRealAccount),
        ('không gian chung chưa đồng bộ được', 'w1', SyncBlock.disabled),
      ]) {
        testWidgets('$name, $label ($lang): không nhắc cả team', (tester) async {
          await _pump(tester, page, ws: ws, block: block, lang: lang);
          expect(_teamText(lang), findsNothing);
        });
      }
      testWidgets('$name, không gian chung đang đồng bộ ($lang): giữ câu cũ', (tester) async {
        await _pump(tester, page, ws: 'w1', block: SyncBlock.none, lang: lang);
        expect(_teamText(lang), findsOneWidget);
      });
    }
  }
}
