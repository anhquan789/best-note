import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestOffline extends OfflineNotifier {
  TestOffline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class TestRole extends CurrentRoleNotifier {
  TestRole(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<ProviderContainer> openPage(WidgetTester tester, Widget page, {WorkspaceRole role = WorkspaceRole.owner, bool offline = false, double scale = 1, Brightness b = Brightness.light, List<Override> overrides = const [], Map<String, Object> prefs = const {}}) async {
  tester.view.physicalSize = const Size(402, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(sp),
    offlineProvider.overrideWith(() => TestOffline(offline)),
    currentRoleProvider.overrideWith(() => TestRole(role)),
    releaseModeProvider.overrideWithValue(false),
    ...overrides,
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(b),
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: page,
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  return c;
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}
