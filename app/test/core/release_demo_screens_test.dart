import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/models/invite.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q282: bản phát hành không cho mở màn thử dùng dữ liệu bịa; lời mời không mang tên mẫu.
class _SignedIn extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final vi = lookupAppLocalizations(const Locale('vi'));

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<ProviderContainer> _app(WidgetTester tester, {required bool release, required String route}) async {
  tester.view.physicalSize = const Size(402, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final p = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [sharedPreferencesProvider.overrideWithValue(p), sessionProvider.overrideWith(_SignedIn.new), currentRoleProvider.overrideWith(_Owner.new), releaseModeProvider.overrideWithValue(release)],
    child: const BestNoteApp(),
  ));
  await tester.pump(const Duration(seconds: 1));
  final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
  c.read(routerProvider).go(route);
  await _settle(tester);
  return c;
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

String _path(ProviderContainer c) => c.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

void main() {
  setUpAll(loadTestFonts);

  final titles = [vi.settingsCatItemImeLabTitle, vi.settingsCatItemMergeLabTitle, vi.settingsCatItemDayDoneTitle];

  testWidgets('phát hành: Cài đặt và tìm kiếm cài đặt không có ba màn thử', (tester) async {
    await _app(tester, release: true, route: '/settings');
    for (final title in titles) {
      expect(find.text(title), findsNothing, reason: title);
    }
    for (final (query, title) in [('telex', titles[0]), ('gop merge', titles[1]), ('hoan thanh', titles[2])]) {
      await tester.enterText(find.byType(TextField).first, query);
      await _settle(tester);
      expect(find.text(title), findsNothing, reason: query);
    }
    await _close(tester);
  });

  testWidgets('phát hành: mở thẳng đường dẫn thì về trang an toàn', (tester) async {
    for (final (route, safe) in [('/settings/ime', '/settings'), ('/settings/merge-lab', '/settings'), ('/calendar/day-done', '/calendar')]) {
      final c = await _app(tester, release: true, route: route);
      expect(_path(c), safe, reason: route);
      await _close(tester);
    }
  });

  testWidgets('bản phát triển giữ nguyên ba màn', (tester) async {
    await _app(tester, release: false, route: '/settings');
    for (final (query, title) in [('telex', titles[0]), ('gop merge', titles[1]), ('hoan thanh', titles[2])]) {
      await tester.enterText(find.byType(TextField).first, query);
      await _settle(tester);
      expect(find.text(title), findsWidgets, reason: query);
    }
    await _close(tester);
    for (final route in ['/settings/ime', '/settings/merge-lab', '/calendar/day-done']) {
      final c = await _app(tester, release: false, route: route);
      expect(_path(c), route);
      await _close(tester);
    }
  });

  test('Invite không còn giá trị mặc định là dữ liệu mẫu', () {
    const i = Invite(status: InviteStatus.valid);
    expect([i.workspaceName, i.inviterName, i.sentTo, i.currentEmail], everyElement(''));
    expect(i.memberCount, 0);
  });
}
