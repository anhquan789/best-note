import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart' show routerProvider;
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart' show currentWorkspaceProvider;
import 'package:best_note/core/utils/calendar_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_fonts.dart';

class _Sess extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<ProviderContainer> _open(WidgetTester tester, String location, {required String lang, required WorkspaceRole role, double width = 300, double scale = 1}) async {
  tester.view.physicalSize = Size(width, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  SharedPreferences.setMockInitialValues({'pref.language': lang});
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      sessionProvider.overrideWith(_Sess.new),
      currentRoleProvider.overrideWith(() => _Role(role)),
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 10, 2)),
    ],
    child: const BestNoteApp(),
  ));
  await tester.pump(const Duration(milliseconds: 500));
  final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
  c.read(routerProvider).go(location);
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  return c;
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  setUpAll(loadTestFonts);

  for (final location in ['/notes', '/calendar/day']) {
    for (final role in [WorkspaceRole.owner, WorkspaceRole.viewer]) {
      for (final lang in ['vi', 'en', 'ja']) {
        testWidgets('300 px: tên không gian còn đọc được ($location, ${role.name}, $lang)', (tester) async {
          final c = await _open(tester, location, lang: lang, role: role);
          final name = c.read(currentWorkspaceProvider)!.name;
          expect(tester.getSize(find.text(name).first).width, greaterThanOrEqualTo(AppTokens.d80));
          expect(tester.takeException(), isNull);
          await _close(tester);
        });
      }
    }
    testWidgets('300 px chữ 200% không tràn ($location, chỉ xem)', (tester) async {
      await _open(tester, location, lang: 'vi', role: WorkspaceRole.viewer, scale: 2);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });
  }

  for (final (lang, expected) in [('vi', 'Thứ Năm, 10/12/2026'), ('en', 'Thursday, 12/10/2026'), ('ja', '2026年12月10日 木曜日')]) {
    testWidgets('chi tiết sự kiện ghi ngày đúng một lần, có năm ($lang)', (tester) async {
      await _open(tester, '/calendar/event/e1', lang: lang, role: WorkspaceRole.owner, width: 402);
      expect(find.text(expected), findsOneWidget);
      expect(find.textContaining(' · ${CalendarLabels(Locale(lang)).fullDate(DateTime(2026, 12, 10))}'), findsNothing);
      await _close(tester);
    });
  }
}
