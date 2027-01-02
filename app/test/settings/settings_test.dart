import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/utils/text_fold.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  // Q123: thẻ hồ sơ đọc danh sách thành viên và gói (bản giả trả sau một khoảng trễ ngắn): cho các bộ hẹn giờ đó chạy xong.
  await tester.pump(const Duration(seconds: 1));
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

  test('catalog: mục Quyền riêng tư dẫn tới màn trung tâm quyền riêng tư (SCR-SET-PRIVACY)', () {
    final p = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'privacy');
    expect(p.route, '/settings/privacy');
  });

  test('catalog: mục Lịch Google dẫn tới màn kết nối (SCR-GCAL-CONNECT)', () {
    final gcal = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'gcal');
    expect(gcal.route, '/settings/gcal');
  });

  test('catalog: Rời và Xóa không gian dẫn tới màn tương ứng (SCR-WS-LEAVE, SCR-WS-DELETE)', () {
    final all = {for (final g in settingsGroups) for (final i in g.items) i.id: i};
    expect(all['ws-leave']!.route, '/settings/workspace/leave');
    expect(all['ws-delete']!.route, '/settings/workspace/delete');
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

  test('khởi động lại giữ themeMode và ngôn ngữ đã chọn', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
    first.read(themeModeProvider.notifier).set(ThemeMode.dark);
    first.read(languageChoiceProvider.notifier).set(LanguageChoice.ja);
    first.dispose();
    // "Khởi động lại": kho nạp lại từ đĩa (mock giữ giá trị), container mới.
    final reloaded = await SharedPreferences.getInstance();
    final second = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(reloaded)]);
    addTearDown(second.dispose);
    expect(second.read(themeModeProvider), ThemeMode.dark);
    expect(second.read(languageChoiceProvider), LanguageChoice.ja);
  });

  test('giá trị đã lưu hỏng thì về mặc định', () async {
    SharedPreferences.setMockInitialValues({'pref.themeMode': 'purple', 'pref.language': 'xx'});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
    addTearDown(c.dispose);
    expect(c.read(themeModeProvider), ThemeMode.system);
    expect(c.read(languageChoiceProvider), LanguageChoice.system);
  });

  testWidgets('MaterialApp theo lựa chọn: English -> Localizations.localeOf là en, Nhật -> ja, Theo máy -> vi', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const BestNoteApp()));
    await tester.pump();
    Locale current() => Localizations.localeOf(tester.element(find.byType(Scaffold).first));
    expect(current().languageCode, 'vi');
    c.read(languageChoiceProvider.notifier).set(LanguageChoice.en);
    await tester.pump();
    await tester.pump();
    expect(current().languageCode, 'en');
    expect(MaterialLocalizations.of(tester.element(find.byType(Scaffold).first)).cancelButtonLabel, 'Cancel');
    c.read(languageChoiceProvider.notifier).set(LanguageChoice.ja);
    await tester.pump();
    await tester.pump();
    expect(current().languageCode, 'ja');
    // BestNoteApp giờ cũng nghe lịch để lập lịch nhắc: hủy cây và container ngay để không còn hẹn giờ treo.
    await tester.pumpWidget(const SizedBox.shrink());
    c.dispose();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('chữ 200% không tràn, mục chạm ≥ 44dp', (tester) async {
    await pump(tester, const SettingsPage(), scale: 2);
    expect(tester.takeException(), isNull);
    for (final f in [find.text('Tối').first]) {
      expect(tester.getSize(find.ancestor(of: f, matching: find.byType(Container)).first).height, greaterThanOrEqualTo(44));
    }
  });

  testWidgets('cài đặt nhanh "Chữ lớn": bật đặt cỡ chữ 130%, bấm lại về theo hệ thống, đúng trạng thái bật/tắt', (tester) async {
    final c = await pump(tester, const SettingsPage());
    expect(c.read(textScaleProvider), isNull);
    await tester.tap(find.text('Chữ lớn').first);
    await tester.pump();
    expect(c.read(textScaleProvider), 130);
    expect(find.text('Màn này sẽ có ở bước sau'), findsNothing);
    await tester.tap(find.text('Chữ lớn').first);
    await tester.pump();
    expect(c.read(textScaleProvider), isNull, reason: 'tắt = về theo cỡ chữ của máy');
  });
}
