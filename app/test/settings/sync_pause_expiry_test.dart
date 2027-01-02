import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/settings/sync_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q251: màn Cài đặt đồng bộ để mở thì hết giờ tạm dừng phải tự đổi.
final _t0 = DateTime(2026, 12, 3, 10);
var _now = _t0;

Future<void> _open(WidgetTester tester) async {
  _now = _t0;
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), clockProvider.overrideWithValue(() => _now)]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: SyncSettingsPage())),
  ));
  await tester.pump();
  await tester.ensureVisible(find.byKey(const Key('sync-pause-btn')));
  await tester.tap(find.byKey(const Key('sync-pause-btn')));
  await tester.pump();
  expect(find.byKey(const Key('sync-paused-card')), findsOneWidget);
}

Future<void> _lifecycle(WidgetTester tester) async {
  for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  await tester.pump();
}

void _expectRunning() {
  expect(find.byKey(const Key('sync-paused-card')), findsNothing);
  expect(find.byKey(const Key('sync-pause-btn')), findsOneWidget);
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('hết giờ khi màn đang mở: thẻ tạm dừng biến mất, nút tạm dừng trở lại', (tester) async {
    await _open(tester);
    _now = _t0.add(const Duration(minutes: 59));
    await tester.pump(const Duration(minutes: 59));
    expect(find.byKey(const Key('sync-paused-card')), findsOneWidget);
    _now = _t0.add(const Duration(minutes: 60));
    await tester.pump(const Duration(minutes: 1));
    _expectRunning();
  });

  testWidgets('hết giờ trong lúc app ở nền: quay lại là đổi ngay', (tester) async {
    await _open(tester);
    _now = _t0.add(const Duration(hours: 2));
    await _lifecycle(tester);
    _expectRunning();
  });

  testWidgets('quay lại từ nền khi chưa hết giờ: vẫn tạm dừng và vẫn tự đổi lúc hết giờ', (tester) async {
    await _open(tester);
    _now = _t0.add(const Duration(minutes: 30));
    await _lifecycle(tester);
    expect(find.byKey(const Key('sync-paused-card')), findsOneWidget);
    _now = _t0.add(const Duration(minutes: 60));
    await tester.pump(const Duration(minutes: 30));
    _expectRunning();
  });

  testWidgets('rời màn khi đang tạm dừng: không còn hẹn giờ', (tester) async {
    await _open(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    // Khung test tự đỏ nếu còn Timer chờ.
  });
}
