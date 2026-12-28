import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/route_sweep.dart';
import '../support/test_fonts.dart';

/// Màn nào cũng phải có nơi hiện thông báo: không có `Scaffold` thì kết quả, "Hoàn tác" và lỗi biến mất lặng lẽ ở bản phát hành (Q382).
void main() {
  setUpAll(loadTestFonts);

  testWidgets('thông báo hiện được ở mọi route', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final probe = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance())]);
    addTearDown(probe.dispose);
    final paths = {for (final p in routePaths(probe.read(routerProvider).configuration.routes)) fillRoute(p)}.toList()..sort();
    expect(paths.length, greaterThan(100));
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final failures = <String>[];
    var checked = 0;
    for (final path in paths) {
      final session = routeSweepSessions.firstWhere((s) => guardRedirect(s, Uri.parse(path)) == null, orElse: () => routeSweepSessions.first);
      SharedPreferences.setMockInitialValues({'pref.language': 'vi'});
      final sp = await SharedPreferences.getInstance();
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        retry: (_, _) => null,
        overrides: [sharedPreferencesProvider.overrideWithValue(sp), sessionProvider.overrideWith(() => FixedSession(session))],
        child: const BestNoteApp(),
      ));
      await tester.pump(const Duration(milliseconds: 500));
      final router = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider);
      router.go(path);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      tester.takeException(); // lỗi của chính màn đã có bài khác bắt
      if (router.routerDelegate.currentConfiguration.uri.path == Uri.parse(path).path) {
        checked++;
        try {
          ScaffoldMessenger.of(tester.element(find.byType(Text).last)).showSnackBar(const SnackBar(content: Text('thử-thông-báo')));
        } on AssertionError {
          // Không có Scaffold nào: bản phát hành bỏ qua lặng lẽ; vòng kiểm dưới ghi lại màn này.
        }
        for (var i = 0; i < 3; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        if (tester.takeException() != null || find.text('thử-thông-báo').hitTestable().evaluate().isEmpty) failures.add(path);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      tester.takeException();
    }
    expect(checked, greaterThan(100));
    expect(failures, isEmpty, reason: failures.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 10)));
}
