import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/settings/setup_flow.dart';
import 'package:best_note/features/notes/new_note_page.dart';
import 'package:best_note/features/notes/templates_page.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _S extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<ProviderContainer> open(WidgetTester tester, {Map<String, Object> prefs = const {}, WorkspaceRole role = WorkspaceRole.owner, double scale = 1}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(sp), sessionProvider.overrideWith(_S.new), currentRoleProvider.overrideWith(() => _Role(role))],
    child: const BestNoteApp(),
  ));
  await tester.pump(const Duration(seconds: 1));
  final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
  c.read(routerProvider).go('/notes');
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  return c;
}

Finder k(String key) => find.byKey(Key(key));
bool seen(ProviderContainer c) => c.read(scopedSettingsProvider).valueOf(defNotesFabHintSeen) == true;

Future<void> hold(WidgetTester tester) async {
  final g = await tester.startGesture(tester.getCenter(k('notes-fab')));
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
  await g.up();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Q130: giữ nút "+" mở màn chọn mẫu; lần đầu có chú thích nổi "Giữ để chọn mẫu" (prototype note-list.html).
void main() {
  setUpAll(loadTestFonts);

  testWidgets('lần đầu hiện chú thích "Giữ để chọn mẫu" cạnh nút +', (tester) async {
    await open(tester);
    expect(k('fab-hint'), findsOneWidget);
    expect(find.text('Giữ để chọn mẫu'), findsOneWidget);
    expect(tester.getBottomLeft(k('fab-hint')).dy, lessThanOrEqualTo(tester.getTopLeft(k('notes-fab')).dy), reason: 'nằm phía trên nút +');
  });

  testWidgets('bấm đóng: biến mất, nhớ đã xem và không hiện lại khi dựng lại', (tester) async {
    final c = await open(tester);
    await tester.tap(k('fab-hint-close'));
    await tester.pump();
    expect(k('fab-hint'), findsNothing);
    expect(seen(c), isTrue);
    final stored = (await SharedPreferences.getInstance()).getString('pref.scoped')!;
    await tester.pumpWidget(const SizedBox());
    await open(tester, prefs: {'pref.scoped': stored});
    expect(k('fab-hint'), findsNothing);
    expect(k('notes-fab'), findsOneWidget);
  });

  testWidgets('giữ nút +: mở màn mẫu và đánh dấu đã xem (chú thích tắt)', (tester) async {
    final c = await open(tester);
    await hold(tester);
    expect(find.byType(TemplatesPage), findsOneWidget);
    expect(seen(c), isTrue);
  });

  testWidgets('chạm nút + vẫn mở màn bắt đầu ghi chú mới như trước', (tester) async {
    await open(tester);
    await tester.tap(k('notes-fab'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.byType(NewNotePage), findsOneWidget);
    expect(find.byType(TemplatesPage), findsNothing);
  });

  testWidgets('đã xem thì không hiện; người xem (không có nút +) không thấy chú thích', (tester) async {
    await open(tester, prefs: {'pref.scoped': '{"device:notes_fab_hint_seen":true}'});
    expect(k('fab-hint'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    final c = await open(tester, role: WorkspaceRole.viewer);
    expect(k('notes-fab'), findsNothing);
    expect(k('fab-hint'), findsNothing);
    expect(seen(c), isFalse, reason: 'chưa từng hiện thì không đánh dấu đã xem');
  });

  testWidgets('tay trái: chú thích nằm cùng bên nút +', (tester) async {
    await open(tester, prefs: {'pref.scoped': '{"device:look_hand":"L"}'});
    expect(tester.getTopLeft(k('fab-hint')).dx, lessThan(100));
  });

  testWidgets('Semantics: nút + có hành động giữ kèm gợi ý; nhãn đóng; vi/en/ja', (tester) async {
    final sem = tester.ensureSemantics();
    await open(tester);
    expect(tester.getSemantics(k('notes-fab')).getSemanticsData().hasAction(SemanticsAction.longPress), isTrue);
    expect(tester.getSemantics(k('fab-hint-close')).label, 'Đóng gợi ý');
    for (final (lang, text, close) in [('en', 'Hold to pick a template', 'Dismiss tip'), ('ja', '長押しでテンプレート', 'ヒントを閉じる')]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, prefs: {'pref.language': lang});
      expect(find.text(text), findsOneWidget, reason: lang);
      expect(tester.getSemantics(k('fab-hint-close')).label, close, reason: lang);
    }
    sem.dispose();
  });

  testWidgets('vùng chạm nút đóng ≥ 44; chữ 200% không tràn', (tester) async {
    await open(tester, prefs: {'pref.textScale': 200});
    final s = tester.getSize(k('fab-hint-close'));
    expect(s.width, greaterThanOrEqualTo(44));
    expect(s.height, greaterThanOrEqualTo(44));
    expect(tester.takeException(), isNull);
  });
}
