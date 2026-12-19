import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/core/widgets/app_widgets.dart' show PillButton;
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

Finder k(String key) => find.byKey(Key(key));

Future<ProviderContainer> open(WidgetTester tester, {Map<String, Object> prefs = const {}, double scale = 1, String route = '/settings/profile'}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'pref.language': 'vi', ...prefs});
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(sp), sessionProvider.overrideWith(_S.new), currentRoleProvider.overrideWith(_Owner.new)], child: const BestNoteApp()));
  await tester.pump(const Duration(seconds: 1));
  final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
  c.read(routerProvider).go(route);
  await pumpFor(tester);
  return c;
}

Future<void> pumpFor(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> typeName(WidgetTester tester, String v) async {
  await tester.enterText(k('profile-name'), v);
  await tester.pump(const Duration(milliseconds: 300));
}

bool saveEnabled(WidgetTester tester) => tester.widget<PillButton>(find.descendant(of: k('profile-save'), matching: find.byType(PillButton))).onTap != null;

/// Q138: Hồ sơ nối dữ liệu thật: tên/múi giờ ghi qua repository thành viên và cài đặt, ngôn ngữ dùng chung với Cài đặt › Ngôn ngữ.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: tên và email lấy từ thành viên của mình, nút Lưu và Hoàn tác tắt', (tester) async {
    await open(tester);
    expect(tester.widget<TextField>(k('profile-name')).controller!.text, 'Quân Phạm');
    expect(find.descendant(of: k('profile-email'), matching: find.text('quan@example.com')), findsOneWidget);
    expect(saveEnabled(tester), isFalse);
  });

  testWidgets('sửa tên rồi Lưu: báo đã lưu, thành viên đổi tên, thẻ hồ sơ ở Cài đặt đổi theo', (tester) async {
    final c = await open(tester);
    await typeName(tester, '  Quân Mới ');
    expect(saveEnabled(tester), isTrue);
    expect(find.descendant(of: k('profile-avatar'), matching: find.text('Q')), findsOneWidget);
    await tester.tap(k('profile-save'));
    await pumpFor(tester);
    expect(find.text('Đã lưu hồ sơ'), findsOneWidget);
    final me = c.read(membersProvider).requireValue.firstWhere((m) => m.id == c.read(meIdProvider));
    expect(me.name, 'Quân Mới');
    expect(saveEnabled(tester), isFalse, reason: 'đã lưu thì không còn thay đổi chưa lưu');
    c.read(routerProvider).go('/settings');
    await pumpFor(tester);
    expect(find.descendant(of: k('prof-me'), matching: find.textContaining('Quân Mới')), findsOneWidget);
  });

  testWidgets('tên rỗng: hiện "Vui lòng nhập tên hiển thị", avatar "?", Lưu bị khóa', (tester) async {
    final c = await open(tester);
    await typeName(tester, '');
    expect(find.descendant(of: k('profile-name-error'), matching: find.text('Vui lòng nhập tên hiển thị')), findsOneWidget);
    expect(find.descendant(of: k('profile-avatar'), matching: find.text('?')), findsOneWidget);
    expect(saveEnabled(tester), isFalse);
    await typeName(tester, '    ');
    expect(find.text('Vui lòng nhập tên hiển thị'), findsOneWidget, reason: 'chỉ khoảng trắng cũng là rỗng');
    expect(c.read(membersProvider).requireValue.firstWhere((m) => m.id == c.read(meIdProvider)).name, 'Quân Phạm', reason: 'chưa ghi gì');
    await typeName(tester, 'Hà');
    expect(find.text('Vui lòng nhập tên hiển thị'), findsNothing);
    expect(saveEnabled(tester), isTrue);
  });

  testWidgets('Hoàn tác: khôi phục tên, múi giờ và ngôn ngữ đang chưa lưu', (tester) async {
    final c = await open(tester);
    await typeName(tester, 'Tên khác');
    await tester.tap(k('profile-tz'));
    await tester.tap(k('profile-lang-en'));
    await pumpFor(tester);
    expect(c.read(languageChoiceProvider), LanguageChoice.en);
    await tester.tap(find.text('Undo'));
    await pumpFor(tester);
    expect(tester.widget<TextField>(k('profile-name')).controller!.text, 'Quân Phạm');
    expect(c.read(languageChoiceProvider), LanguageChoice.vi, reason: 'ngôn ngữ ban đầu được khôi phục');
    expect(find.text('Hoàn tác'), findsOneWidget);
    expect(c.read(viewerTzProvider), 'Asia/Ho_Chi_Minh');
  });

  testWidgets('đổi ngôn ngữ ở Hồ sơ đổi ngôn ngữ app (và Cài đặt › Ngôn ngữ thấy cùng giá trị)', (tester) async {
    final c = await open(tester);
    await tester.tap(k('profile-lang-ja'));
    await pumpFor(tester);
    expect(c.read(languageChoiceProvider), LanguageChoice.ja);
    expect(find.text('プロフィール'), findsWidgets);
    await tester.tap(k('profile-lang-vi'));
    await pumpFor(tester);
    expect(c.read(languageChoiceProvider), LanguageChoice.vi);
    expect(find.text('Hồ sơ'), findsWidgets);
  });

  testWidgets('múi giờ: Lưu ghi thật vào viewerTzProvider (người xem dùng múi giờ mới ở khắp app)', (tester) async {
    final c = await open(tester);
    expect(c.read(viewerTzProvider), 'Asia/Ho_Chi_Minh');
    await tester.tap(k('profile-tz'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(saveEnabled(tester), isTrue);
    await tester.tap(k('profile-save'));
    await pumpFor(tester);
    expect(c.read(viewerTzProvider), 'Asia/Tokyo');
  });

  testWidgets('chữ 200% không tràn và nút có vùng chạm ≥ 44', (tester) async {
    await open(tester, prefs: {'pref.textScale': 200});
    expect(tester.takeException(), isNull);
    for (final key in ['profile-save', 'profile-undo', 'profile-tz', 'profile-lang-vi']) {
      if (k(key).evaluate().isEmpty) await tester.scrollUntilVisible(k(key), 200, scrollable: find.byType(Scrollable).first);
      expect(tester.getSize(k(key)).height, greaterThanOrEqualTo(44), reason: key);
    }
  });
}
