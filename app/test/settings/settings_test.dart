import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/text_fold.dart';
import 'package:best_note/features/settings/appearance_page.dart';
import 'package:best_note/features/settings/language_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/features/settings/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<ProviderContainer> pump(WidgetTester tester, Widget page, {WorkspaceRole role = WorkspaceRole.owner, bool signedIn = true, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [currentRoleProvider.overrideWith(() => _Role(role))]);
  addTearDown(c.dispose);
  if (signedIn) c.read(sessionProvider.notifier).signIn();
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: Consumer(
      builder: (context, ref, _) => MaterialApp(
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: ref.watch(themeModeProvider),
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
        home: Scaffold(body: page),
      ),
    ),
  ));
  await tester.pump();
  return c;
}

void main() {
  setUpAll(loadTestFonts);

  test('foldText bỏ dấu, đ, NFD, toàn chiều', () {
    expect(foldText('Ngôn ngữ Đồng bộ').text, 'ngon ngu dong bo');
    expect(foldText('Ngo\u0302n ngu\u031B\u0303 \u0110o\u0302\u0300ng').text, 'ngon ngu dong'); // NFD
    expect(foldText('ＡＢＣ　１２３').text, 'abc 123'); // toàn chiều
  });

  test('catalog: vai trò và đăng nhập quyết định mục hiển thị', () {
    final all = [for (final g in settingsGroups) ...g.items];
    final owner = all.where((i) => i.visibleTo(WorkspaceRole.owner, signedIn: true)).length;
    final viewer = all.where((i) => i.visibleTo(WorkspaceRole.viewer, signedIn: true)).length;
    final out = all.where((i) => i.visibleTo(WorkspaceRole.viewer, signedIn: false)).toList();
    expect(owner, greaterThan(viewer));
    expect(out.every((i) => !i.needsAuth), isTrue);
    expect(out.map((i) => i.id), containsAll(['lang', 'theme']));
  });

  testWidgets('chưa đăng nhập: thấy lời mời đăng nhập, không có Đăng xuất', (tester) async {
    await pump(tester, const SettingsPage(), signedIn: false);
    expect(find.text('Bạn chưa đăng nhập'), findsOneWidget);
    expect(find.text('Đăng xuất'), findsNothing);
  });

  testWidgets('tìm kiếm không dấu ra kết quả; từ lạ ra trạng thái trống', (tester) async {
    await pump(tester, const SettingsPage());
    await tester.enterText(find.byType(TextField), 'ngon ngu');
    await tester.pump();
    expect(find.text('Ngôn ngữ'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'zzzzqq');
    await tester.pump();
    expect(find.text('Không thấy cài đặt phù hợp'), findsOneWidget);
  });

  testWidgets('chip Tối đổi themeMode', (tester) async {
    final c = await pump(tester, const SettingsPage());
    await tester.tap(find.text('Tối').first);
    await tester.pump();
    expect(c.read(themeModeProvider), ThemeMode.dark);
  });

  testWidgets('trang Giao diện: chạm thẻ áp dụng ngay', (tester) async {
    final c = await pump(tester, const AppearancePage());
    await tester.tap(find.text('Tối').first);
    await tester.pump();
    expect(c.read(themeModeProvider), ThemeMode.dark);
    await tester.tap(find.text('Sáng'));
    await tester.pump();
    expect(c.read(themeModeProvider), ThemeMode.light);
  });

  testWidgets('trang Ngôn ngữ: chọn English đổi locale hiệu lực', (tester) async {
    final c = await pump(tester, const LanguagePage());
    await tester.tap(find.text('English'));
    await tester.pump();
    expect(c.read(languageChoiceProvider), LanguageChoice.en);
    expect(c.read(effectiveLocaleProvider).languageCode, 'en');
  });

  testWidgets('ngôn ngữ hệ thống đổi lúc app chạy thì locale hiệu lực đổi theo (khi chọn "Theo máy")', (tester) async {
    final c = await pump(tester, const LanguagePage());
    expect(c.read(effectiveLocaleProvider).languageCode, 'vi');
    tester.platformDispatcher.localesTestValue = const [Locale('ja', 'JP')];
    tester.platformDispatcher.localeTestValue = const Locale('ja', 'JP');
    await tester.pump();
    expect(c.read(effectiveLocaleProvider).languageCode, 'ja');
    await tester.tap(find.text('English'));
    await tester.pump();
    tester.platformDispatcher.localesTestValue = const [Locale('vi', 'VN')];
    tester.platformDispatcher.localeTestValue = const Locale('vi', 'VN');
    await tester.pump();
    expect(c.read(effectiveLocaleProvider).languageCode, 'en', reason: 'lựa chọn rõ ràng thắng ngôn ngữ máy');
  });

  testWidgets('chữ 200% không tràn, mục chạm ≥ 44dp', (tester) async {
    await pump(tester, const SettingsPage(), scale: 2);
    expect(tester.takeException(), isNull);
    for (final f in [find.text('Tối').first]) {
      expect(tester.getSize(find.ancestor(of: f, matching: find.byType(Container)).first).height, greaterThanOrEqualTo(44));
    }
  });
}
