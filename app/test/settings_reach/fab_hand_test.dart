import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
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

Future<double> fabLeft(WidgetTester tester, Map<String, Object> prefs) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(sp), sessionProvider.overrideWith(_S.new), currentRoleProvider.overrideWith(_Owner.new)],
    child: const BestNoteApp(),
  ));
  await tester.pump(const Duration(seconds: 1));
  ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go('/notes');
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  return tester.getTopLeft(find.byKey(const Key('notes-fab'))).dx;
}

/// Nút chính (+) của danh sách ghi chú đặt theo tay thuận đã lưu ở SCR-SET-REACH.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định (tay phải): nút + ở bên phải', (tester) async {
    expect(await fabLeft(tester, {}), greaterThan(250));
  });

  testWidgets('tay trái: nút + chuyển sang bên trái', (tester) async {
    expect(await fabLeft(tester, {'pref.scoped': '{"device:look_hand":"L"}'}), lessThan(100));
  });
}
