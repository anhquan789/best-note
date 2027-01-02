import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/sync_opt_in_offer.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/features/settings/sync_settings_page.dart';
import 'package:best_note/features/sync/sync_status_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));
final en = lookupAppLocalizations(const Locale('en'));
final ja = lookupAppLocalizations(const Locale('ja'));

/// Q162: giao diện "Đồng bộ lên tài khoản": hỏi một lần, công tắc trong Cài đặt, trạng thái "chưa bật" ở trung tâm đồng bộ.
Future<ProviderContainer> pump(
  WidgetTester tester,
  Widget home, {
  SyncBlock block = SyncBlock.disabled,
  Map<String, Object> prefs = const {},
  String lang = 'vi',
  bool dark = false,
  double scale = 1,
  SyncStatus? status,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(sp),
    syncBlockProvider.overrideWithValue(block),
    if (status != null) syncStatusProvider.overrideWith((ref) => Stream.value(status)),
    if (status != null) syncQueueProvider.overrideWith((ref) async => const []),
  ]);
  addTearDown(c.dispose);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => Scaffold(body: home)),
    GoRoute(path: '/notes/sync', builder: (_, _) => const Scaffold(body: Text('TRUNG TAM'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  return c;
}

void main() {
  setUpAll(loadTestFonts);
  permissionTests();

  group('hỏi một lần sau đăng nhập thật', () {
    testWidgets('chưa bật và chưa hỏi: hiện câu giải thích; "Bật đồng bộ" bật; đã ghi nhận đã hỏi', (tester) async {
      final c = await pump(tester, const SyncOptInHost(child: Text('HOME')));
      expect(find.byKey(const Key('sync-optin')), findsOneWidget);
      expect(find.text(vi.syncOptInTitle), findsOneWidget);
      expect(find.textContaining('không bao giờ rời khỏi máy này'), findsOneWidget);
      expect(c.read(syncOptInProvider).asked, true, reason: 'ghi nhận ngay lúc hỏi');
      expect(c.read(syncOptInProvider).enabled, false, reason: 'mặc định vẫn tắt tới khi chọn');
      await tester.tap(find.byKey(const Key('sync-optin-enable')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(c.read(syncOptInProvider).enabled, true);
      expect(find.byKey(const Key('sync-optin')), findsNothing);
    });

    testWidgets('"Để sau" hoặc vuốt đóng: không bật, không hỏi lại ở lần dựng sau', (tester) async {
      final c = await pump(tester, const SyncOptInHost(child: Text('HOME')));
      await tester.tap(find.byKey(const Key('sync-optin-later')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(c.read(syncOptInProvider).enabled, false);
      expect(c.read(syncOptInProvider).asked, true);
      await pump(tester, const SyncOptInHost(child: Text('HOME')), prefs: {'pref.syncAsked.local': true});
      expect(find.byKey(const Key('sync-optin')), findsNothing);
    });

    for (final b in [SyncBlock.notRealAccount, SyncBlock.noConsent, SyncBlock.none, SyncBlock.noServer]) {
      testWidgets('không hỏi khi lý do là ${b.name} (chưa phải lúc hoặc đã bật)', (tester) async {
        await pump(tester, const SyncOptInHost(child: Text('HOME')), block: b);
        expect(find.byKey(const Key('sync-optin')), findsNothing);
      });
    }

    for (final lang in ['vi', 'en', 'ja']) {
      testWidgets('đủ chuỗi ba ngôn ngữ ($lang), chữ 200% và giao diện tối không tràn', (tester) async {
        await pump(tester, const SyncOptInHost(child: Text('HOME')), lang: lang, dark: true, scale: 2);
        expect(find.byKey(const Key('sync-optin')), findsOneWidget);
        expect(tester.takeException(), isNull);
        final l = {'vi': vi, 'en': en, 'ja': ja}[lang]!;
        expect(find.text(l.syncOptInEnable), findsOneWidget);
        expect(find.text(l.syncOptInLater), findsOneWidget);
      });
    }
  });

  group('Cài đặt › Đồng bộ', () {
    testWidgets('chưa bật: công tắc tắt, ghi "Đang tắt"; chạm bật; chạm lại tắt', (tester) async {
      final c = await pump(tester, const SyncSettingsPage());
      expect(find.text(vi.syncAccountTitle), findsOneWidget);
      expect(find.text(vi.syncAccountSubOff), findsOneWidget);
      expect(tester.widget<Switch>(find.byKey(const Key('sync-account-switch'))).value, false);
      await tester.tap(find.byKey(const Key('sync-account-row')));
      await tester.pump();
      expect(c.read(syncOptInProvider).enabled, true);
      await tester.tap(find.byKey(const Key('sync-account-row')));
      await tester.pump();
      expect(c.read(syncOptInProvider).enabled, false);
    });

    testWidgets('đã bật và đủ điều kiện: công tắc bật, ghi đang đồng bộ', (tester) async {
      await pump(tester, const SyncSettingsPage(), block: SyncBlock.none, prefs: {'pref.syncEnabled.local': true});
      expect(find.text(vi.syncAccountSubOn), findsOneWidget);
      expect(tester.widget<Switch>(find.byKey(const Key('sync-account-switch'))).value, true);
    });

    testWidgets('phiên cục bộ/chưa đăng nhập thật: không có công tắc, chỉ giải thích cần tài khoản', (tester) async {
      await pump(tester, const SyncSettingsPage(), block: SyncBlock.notRealAccount);
      expect(find.byKey(const Key('sync-account-switch')), findsNothing);
      expect(find.text(vi.syncAccountNeedAccount), findsOneWidget);
    });

    testWidgets('chưa đồng ý: không có công tắc, giải thích cần đồng ý', (tester) async {
      await pump(tester, const SyncSettingsPage(), block: SyncBlock.noConsent);
      expect(find.byKey(const Key('sync-account-switch')), findsNothing);
      expect(find.text(vi.syncAccountNeedConsent), findsOneWidget);
    });

    testWidgets('đã bật nhưng chưa có máy chủ: công tắc bật + báo chưa kết nối được máy chủ (vẫn tắt được)', (tester) async {
      final c = await pump(tester, const SyncSettingsPage(), block: SyncBlock.noServer, prefs: {'pref.syncEnabled.local': true});
      expect(find.text(vi.syncAccountNoServer), findsOneWidget);
      await tester.tap(find.byKey(const Key('sync-account-row')));
      await tester.pump();
      expect(c.read(syncOptInProvider).enabled, false);
    });

    testWidgets('chữ 200%, tối, tiếng Nhật: không tràn', (tester) async {
      await pump(tester, const SyncSettingsPage(), lang: 'ja', dark: true, scale: 2);
      expect(tester.takeException(), isNull);
      expect(find.text(ja.syncAccountTitle), findsOneWidget);
    });
  });

  group('trung tâm đồng bộ khi chưa bật', () {
    const disabled = SyncStatus(mode: SyncMode.disabled, pending: 3);
    testWidgets('hiện "Chưa bật đồng bộ" + nút "Bật đồng bộ" (khi bật được); bấm thì bật', (tester) async {
      final c = await pump(tester, const SyncStatusPage(), status: disabled);
      expect(find.text(vi.syncHeadDisabled), findsOneWidget);
      expect(find.text(vi.syncHeadDisabledText), findsOneWidget);
      await tester.tap(find.byKey(const Key('sync-enable')));
      await tester.pump();
      expect(c.read(syncOptInProvider).enabled, true);
    });

    // Test không khởi tạo Firebase (firebaseReady mặc định false) nên lý do 'chưa có tài khoản thật' là lời giải thích Firebase; ca Firebase sẵn sàng nằm ở sync_error_reason_ui_test.
    for (final e in {SyncBlock.notRealAccount: 'syncHeadDisabledFirebaseText', SyncBlock.noConsent: 'syncHeadDisabledConsentText', SyncBlock.noServer: 'syncHeadDisabledNoServerText'}.entries) {
      testWidgets('lý do ${e.key.name}: giải thích đúng và KHÔNG có nút bật', (tester) async {
        await pump(tester, const SyncStatusPage(), status: disabled, block: e.key);
        expect(find.byKey(const Key('sync-enable')), findsNothing);
        final text = {'syncHeadDisabledFirebaseText': vi.syncHeadDisabledFirebaseText, 'syncHeadDisabledConsentText': vi.syncHeadDisabledConsentText, 'syncHeadDisabledNoServerText': vi.syncHeadDisabledNoServerText}[e.value]!;
        expect(find.text(text), findsOneWidget);
      });
    }
  });
}

void permissionTests() {
  group('lỗi quyền máy chủ (Rules chưa deploy) hiện rõ', () {
    for (final lang in ['vi', 'en', 'ja']) {
      testWidgets('trung tâm đồng bộ ($lang): lời giải thích riêng, không phải "không kết nối được"', (tester) async {
        await pump(tester, const SyncStatusPage(), lang: lang, status: const SyncStatus(mode: SyncMode.error, pending: 1, errorCode: 'permission'));
        final l = {'vi': vi, 'en': en, 'ja': ja}[lang]!;
        expect(find.text(l.syncHeadErrorPermissionText), findsOneWidget);
        expect(find.text(l.syncHeadErrorText), findsNothing);
      });
    }
    testWidgets('lỗi mạng thường vẫn dùng lời cũ', (tester) async {
      await pump(tester, const SyncStatusPage(), status: const SyncStatus(mode: SyncMode.error, pending: 1));
      expect(find.text(vi.syncHeadErrorText), findsOneWidget);
    });
  });
}
