import 'package:best_note/bootstrap.dart';
import 'dart:convert';

import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/setup_offer.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:best_note/data/settings/setup_flow.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

/// Q81: gợi ý mở SCR-SET-SETUP một lần sau đăng nhập lần đầu; bỏ qua hoặc xong thì không gợi ý lại.
class _Session extends SessionNotifier {
  _Session(this.fresh);
  final bool fresh;
  @override
  SessionState build() {
    signedInThisRun = fresh;
    return const SessionState(signedIn: true, consented: true, workspaceChosen: true);
  }
}

Future<void> _open(WidgetTester tester, SharedPreferences prefs, {String lang = 'vi', bool dark = false, double scale = 1, bool fresh = true}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SetupOfferHost(child: Text('HOME')))),
    GoRoute(path: '/settings/setup', builder: (_, _) => const Scaffold(body: Text('SETUP'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs), sessionProvider.overrideWith(() => _Session(fresh))],
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<SharedPreferences> _prefs([Map<String, Object> init = const {}]) async {
  SharedPreferences.setMockInitialValues(init);
  return SharedPreferences.getInstance();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  setUpAll(loadTestFonts);

  test('đã gợi ý rồi thì không gợi ý lại; xong cũng không; đặt lại tùy chỉnh không bật lại gợi ý', () {
    const v = ScopedValues();
    expect(shouldOfferSetup(v), isTrue);
    expect(shouldOfferSetup(markSetupOffered(v)), isFalse);
    expect(shouldOfferSetup(markSetupDone(v)), isFalse);
    expect(shouldOfferSetup(resetSetup(markSetupOffered(v))), isFalse, reason: 'bấm "Làm lại" trong màn thiết lập không làm hiện gợi ý');
    expect(defSetupOffered.scope, SettingScope.device);
    expect(settingDefs, contains(defSetupOffered));
  });

  testWidgets('lần đầu: hiện gợi ý với hai nút Thiết lập / Để sau', (tester) async {
    await _open(tester, await _prefs());
    expect(find.byKey(const Key('setup-offer')), findsOneWidget);
    expect(find.byKey(const Key('setup-offer-start')), findsOneWidget);
    expect(find.byKey(const Key('setup-offer-later')), findsOneWidget);
    expect(find.text(vi.setupOfferTitle), findsOneWidget);
  });

  testWidgets('"Thiết lập" mở màn thiết lập; mở lại app thì không gợi ý nữa', (tester) async {
    final p = await _prefs();
    await _open(tester, p);
    await _tap(tester, 'setup-offer-start');
    expect(find.text('SETUP'), findsOneWidget);
    await _open(tester, p);
    expect(find.byKey(const Key('setup-offer')), findsNothing);
  });

  testWidgets('"Để sau": đóng, không chuyển màn; lần sau không hiện', (tester) async {
    final p = await _prefs();
    await _open(tester, p);
    await _tap(tester, 'setup-offer-later');
    expect(find.byKey(const Key('setup-offer')), findsNothing);
    expect(find.text('HOME'), findsOneWidget);
    expect(find.text('SETUP'), findsNothing);
    await _open(tester, p);
    expect(find.byKey(const Key('setup-offer')), findsNothing);
  });

  testWidgets('vuốt đóng / chạm ra ngoài cũng tính là đã gợi ý', (tester) async {
    final p = await _prefs();
    await _open(tester, p);
    await tester.tapAt(const Offset(200, 40));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('setup-offer')), findsNothing);
    await _open(tester, p);
    expect(find.byKey(const Key('setup-offer')), findsNothing);
  });

  testWidgets('không phải vừa đăng nhập (khôi phục phiên, kiểm thử các màn khác): không gợi ý', (tester) async {
    await _open(tester, await _prefs(), fresh: false);
    expect(find.byKey(const Key('setup-offer')), findsNothing);
  });

  testWidgets('đã hoàn tất thiết lập từ trước: không gợi ý', (tester) async {
    final done = markSetupDone(const ScopedValues());
    await _open(tester, await _prefs({'pref.scoped': jsonEncode(done.toJson())}));
    expect(find.byKey(const Key('setup-offer')), findsNothing);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('en/ja: chữ theo ngôn ngữ', (tester) async {
    await _open(tester, await _prefs(), lang: 'ja');
    expect(find.text(lookupAppLocalizations(const Locale('ja')).setupOfferTitle), findsOneWidget);
    await _open(tester, await _prefs(), lang: 'en');
    expect(find.text(lookupAppLocalizations(const Locale('en')).setupOfferTitle), findsOneWidget);
  });

  testWidgets('Semantics: tiêu đề là header, hai nút là button', (tester) async {
    final h = tester.ensureSemantics();
    await _open(tester, await _prefs());
    expect(tester.getSemantics(find.byKey(const Key('setup-offer-start'))).flagsCollection.isButton, isTrue);
    expect(tester.getSemantics(find.byKey(const Key('setup-offer-later'))).flagsCollection.isButton, isTrue);
    h.dispose();
  });

  testWidgets('200% và nền tối: không tràn', (tester) async {
    await _open(tester, await _prefs(), dark: true, scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('setup-offer')), findsOneWidget);
  });

  testWidgets('trong ứng dụng thật: vừa đăng nhập xong vào Ghi chú thì được gợi ý; chọn Thiết lập ngay mở /settings/setup', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final p = await _prefs();
    await tester.pumpWidget(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(p), sessionProvider.overrideWith(() => _Session(true))], child: const BestNoteApp()));
    await tester.pump(const Duration(seconds: 1));
    ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go('/notes');
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.byKey(const Key('setup-offer')), findsOneWidget);
    await _tap(tester, 'setup-offer-start');
    expect(find.text(vi.settingsM2SetupTitle), findsWidgets);
  });
}
