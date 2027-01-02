import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/calendar/offline_queue.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/features/calendar/calendar_l10n.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _S extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

Future<void> open(WidgetTester tester, String route, String lang, {double scale = 1, bool dark = false}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'pref.language': lang, if (dark) 'pref.themeMode': 'dark', if (scale != 1) 'pref.textScale': (scale * 100).round()});
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(sp), sessionProvider.overrideWith(_S.new), currentRoleProvider.overrideWith(_Owner.new)], child: const BestNoteApp()));
  await tester.pump(const Duration(seconds: 1));
  ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go(route);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// WP-18 lát 2 (phần Lịch): chữ của nhóm Lịch đổi theo ngôn ngữ, ja không tràn ở 200%.
void main() {
  setUpAll(loadTestFonts);

  test('hàm ghép/chọn chuỗi của Lịch đúng ở cả ba ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    expect((vi.tzDiff(0), en.tzDiff(0), ja.tzDiff(0)), ('Cùng giờ', 'Same time', '同じ時刻'));
    expect((vi.tzDiff(420), en.tzDiff(-210), ja.tzDiff(90)), ('+7 giờ', '−3:30 h', '+1:30時間'));
    expect((vi.timeDuration(30), en.timeDuration(60), ja.timeDuration(90)), ('30 phút', '1 h', '1時間30分'));
    expect(en.timeSummary('09:00', '10:30', 90), 'From 09:00 to 10:30 · 1 h 30 min');
    expect((vi.dayChecked(true), en.dayChecked(false), ja.dayChecked(false)), ('Bỏ đánh dấu hoàn thành', 'Mark as done', '完了にする'));
    expect(en.tickLabel('A', true), 'Reopen task A');
    expect(vi.calColorNames.length, 8);
    expect(ja.calColorNames[1], '青');
    expect(en.offlineCache(DateTime(2026, 10), DateTime(2026, 12)), contains('10'));
    expect(en.offlineCache(DateTime(2025, 11), DateTime(2026, 1)), allOf(contains('2025'), contains('2026')));
    expect(vi.offlineKind(OutboxKind.update, '09:00'), 'Đã sửa · 09:00');
    expect(ja.offlineState(OfflineItemState.conflict), '統合が必要');
    expect(en.offlineRejected(null), isNot(contains(':')));
    expect(en.offlineRejected('x'), contains('x'));
    expect(calendarDurationLabel(60), '+1h');
    expect(timeSheetDurations, contains(45));
  });

  testWidgets('Lịch bằng tiếng Nhật', (tester) async {
    await open(tester, '/calendar', 'ja');
    expect(find.text('今日'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lịch bằng tiếng Anh', (tester) async {
    await open(tester, '/calendar', 'en');
    expect(find.text('Today'), findsWidgets);
  });

  for (final route in ['/calendar', '/calendar/list', '/calendar/week', '/calendar/day', '/calendar/event/e2', '/calendar/event/e2/edit', '/calendar/offline', '/calendar/meetings', '/calendar/meetings/find', '/calendar/meetings/tasks', '/calendar/day-done']) {
    testWidgets('ja ở $route: không tràn ở chữ 200% và giao diện tối', (tester) async {
      await open(tester, route, 'ja', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  }
}
