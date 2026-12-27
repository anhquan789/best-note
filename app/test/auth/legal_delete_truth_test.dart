import 'dart:convert';
import 'dart:io';

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_icon.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/features/auth/delete/delete_info_page.dart';
import 'package:best_note/features/auth/legal_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q371: (1) "Trước khi xóa" nói phần cá nhân trên máy chủ bị xóa; (2) màn điều khoản không còn nút giả, phiên bản lấy từ appInfoProvider.
/// Chữ chỉ ghi "mô phỏng/giả lập" mà bản thật hiện được bị chặn; khóa nào chỉ có ở debug phải ghi vào [debugOnly] kèm lý do.
const debugOnly = {
  'notifFlowOsNote', // hộp thoại hệ điều hành MÔ PHỎNG chỉ dựng ở debug (SimulatedPromptService), release dùng hộp thoại thật
};
final simulated = RegExp(r'giả lập|simulated|シミュレーション', caseSensitive: false);

void main() {
  setUpAll(loadTestFonts);

  for (final lang in ['vi', 'en', 'ja']) {
    test('app_$lang.arb: không chữ "giả lập/simulated" cho bản thật', () {
      final arb = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
      final found = [for (final e in arb.entries) if (!e.key.startsWith('@') && !debugOnly.contains(e.key) && e.value is String && simulated.hasMatch(e.value as String)) '${e.key}: ${e.value}'];
      expect(found, isEmpty);
    });
  }

  // Rà nút "chỉ hiện thông báo": app chưa có plugin mở Cài đặt hệ thống hay trình duyệt/email, nên chữ không được hứa mở chúng.
  for (final lang in ['vi', 'en', 'ja']) {
    test('app_$lang.arb: không hứa mở Cài đặt hệ thống / xác nhận mở liên kết khi app không làm', () {
      final arb = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
      expect(arb.containsKey('imageOpenSettings'), isFalse, reason: 'nút chỉ hiện gợi ý, không mở Cài đặt hệ thống');
      expect(arb['imageHowToEnable'], isNot(matches(RegExp('Mở Cài đặt|Open Settings|設定を開く'))));
      expect(arb['authLegalS3Text'], isNot(matches(RegExp('trang web|website|Webサイト'))), reason: 'xóa qua web chưa mở (Q366)');
      expect(arb['calLocationNote'], isNot(matches(RegExp('xác nhận|confirmation|確認'))));
    });
  }

  Future<void> pump(WidgetTester tester, Widget page, {required String lang, bool dark = false, bool real = true, AppEnv? env}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final overrides = [sharedPreferencesProvider.overrideWithValue(sp), if (env != null) appEnvProvider.overrideWithValue(env)];
    if (real) {
      final auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
      await auth.signUpWithEmail('lan@example.com', 'mat-khau-1');
      overrides.addAll([authRepositoryProvider.overrideWithValue(auth), docStoreProvider.overrideWithValue(InMemoryDocStore())]);
    }
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: overrides,
      child: MaterialApp(
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: page,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 700));
  }

  for (final lang in ['vi', 'en', 'ja']) {
    for (final dark in [false, true]) {
      final l = lookupAppLocalizations(Locale(lang));
      final tag = '$lang ${dark ? 'tối' : 'sáng'}';
      testWidgets('$tag, bản thật: "Trước khi xóa" có mục phần cá nhân trên máy chủ, đứng trước mục hồ sơ, nhắc xuất dữ liệu', (tester) async {
        await pump(tester, const DeleteInfoPage(), lang: lang, dark: dark);
        expect(find.text('0/6'), findsOneWidget);
        final mine = tester.getTopLeft(find.text(l.authDelInfo0Title)), profile = tester.getTopLeft(find.text(l.authDelInfo1Title));
        expect(mine.dy, lessThan(profile.dy));
        await tester.tap(find.text(l.authDelInfo0Title));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text(l.authDelInfo0Text), findsOneWidget);
        expect(l.authDelInfo0Text, contains(l.authDelInfoExport.replaceAll('…', '')), reason: 'nhắc xuất dữ liệu trước');
      });
      testWidgets('$tag, bản dùng thử: giữ dòng riêng của Q355, không thêm mục nói máy chủ bị xóa', (tester) async {
        await pump(tester, const DeleteInfoPage(), lang: lang, dark: dark, real: false);
        expect(find.byKey(const Key('del-trial-banner')), findsOneWidget);
        expect(find.text(l.authDelInfo0Title), findsNothing);
        expect(find.text('0/5'), findsOneWidget);
      });
    }
  }

  testWidgets('điều khoản bản thật: không nút quả địa cầu, email được sao chép, phiên bản lấy từ appInfoProvider', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final l = lookupAppLocalizations(const Locale('vi'));
    await pump(tester, const LegalPage(initialTab: 'support'), lang: 'vi', real: false, env: AppEnv.dev);
    expect(find.byWidgetPredicate((w) => w is AppIcon && w.name == 'globe'), findsNothing, reason: 'chưa có trang web');
    await tester.tap(find.text(l.authLegalCopyEmail));
    await tester.pump();
    expect(copied.last, AppEnv.dev.supportEmail);
    expect(find.textContaining('giả lập'), findsNothing);
    const info = AppInfo(version: appVersion, build: appBuild, platform: 'x');
    await tester.tap(find.text(l.authLegalCopyVersion(info.label)));
    await tester.pump();
    expect(copied.last, info.label);
    expect(copied.last, isNot('v1.0.0 (100)'));
  });

  // Ảnh cho docs/features/legal-delete-truth/screenshots (chỉ khi có SHOTS_DIR).
  final dir = Platform.environment['SHOTS_DIR'];
  Future<void> shot(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      File('$dir/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes.buffer.asUint8List());
    });
  }

  for (final dark in [false, true]) {
    final m = dark ? 'dark' : 'light';
    testWidgets('ảnh $m', (tester) async {
      final l = lookupAppLocalizations(const Locale('vi'));
      await pump(tester, const DeleteInfoPage(), lang: 'vi', dark: dark);
      await tester.tap(find.text(l.authDelInfo0Title));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await shot(tester, 'delete-info-$m');
      await pump(tester, const LegalPage(initialTab: 'support'), lang: 'vi', dark: dark, real: false, env: AppEnv.dev);
      await shot(tester, 'legal-support-$m');
    }, skip: dir == null);
  }
}
