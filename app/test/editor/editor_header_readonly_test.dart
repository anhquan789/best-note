import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<void> _pump(WidgetTester tester, {required double width, required double scale, required String lang, required WorkspaceRole role}) async {
  tester.view.physicalSize = Size(width, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final c = ProviderContainer(overrides: [
    eventNoteSourceProvider.overrideWith((ref, id) => null),
    eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
    noteDocumentsRepositoryProvider.overrideWithValue(FakeNoteDocumentsRepository(FakeDocumentsScenario.normal)),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(c.dispose);
  final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => const Scaffold(body: EditorPage(args: EditorArgs(noteId: 'n1'))))]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

/// Chữ [text] hiện đủ (không bị cắt bằng dấu ba chấm) ở lần xuất hiện đầu tiên, tức thanh đầu.
void _expectWhole(WidgetTester tester, String text) {
  final p = tester.renderObject<RenderParagraph>(find.descendant(of: find.text(text).first, matching: find.byType(RichText)));
  expect(p.didExceedMaxLines, isFalse, reason: '"$text" bị cắt');
  expect(p.size.width, greaterThanOrEqualTo(p.getMaxIntrinsicWidth(double.infinity) - 0.5), reason: '"$text" bị ép hẹp');
}

void main() {
  setUpAll(loadTestFonts);

  const chips = {
    WorkspaceRole.viewer: {'vi': 'Chỉ xem', 'en': 'View only', 'ja': '閲覧のみ'},
    WorkspaceRole.commenter: {'vi': 'Chỉ bình luận', 'en': 'Comment only', 'ja': 'コメントのみ'},
  };

  for (final width in [300.0, 402.0]) {
    for (final scale in [1.0, 2.0]) {
      for (final lang in ['vi', 'en', 'ja']) {
        testWidgets('chỉ đọc $lang ${width.toInt()}px ${(scale * 100).toInt()}%: nhãn quyền đọc được, không tràn', (tester) async {
          for (final role in chips.keys) {
            await _pump(tester, width: width, scale: scale, lang: lang, role: role);
            expect(tester.takeException(), isNull);
            _expectWhole(tester, chips[role]![lang]!);
            if (scale == 1 && width >= 402) _expectWhole(tester, 'Họp kế hoạch quý 4');
            await tester.pumpWidget(const SizedBox());
          }
        });
      }
    }
  }
}
