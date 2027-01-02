import 'dart:convert';
import 'dart:io';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/export/share_plus_port.dart';
import 'package:best_note/data/fake/fake_share_link_gateway.dart';
import 'package:best_note/data/providers/share_link_providers.dart';
import 'package:best_note/features/workspace/join_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q284: nút "xin lời mời mới" phải mở bảng chia sẻ thật; chỉ báo đã chia sẻ khi người dùng đã chia sẻ.
final vi = lookupAppLocalizations(const Locale('vi'));

class _Port extends FakeSharePort {
  _Port(this.shared, {this.broken = false});
  final bool shared, broken;
  @override
  Future<bool> shareText(String text, {Rect? origin}) async {
    if (broken) throw PlatformException(code: 'share');
    await super.shareText(text, origin: origin);
    return shared;
  }
}

Future<void> _open(WidgetTester tester, _Port port, {String token = 'expired'}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [sharePortProvider.overrideWithValue(port)],
    child: MaterialApp(theme: buildTheme(Brightness.light), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, locale: const Locale('vi'), home: JoinPage(token: token)),
  ));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  for (final (token, label) in [('expired', vi.wsfAskNewLink('Linh Trần')), ('revoked', vi.wsfAskNewInvite('Linh Trần'))]) {
    testWidgets('$token: chia sẻ câu soạn sẵn rồi mới báo đã chia sẻ', (tester) async {
      final port = _Port(true);
      await _open(tester, port, token: token);
      await tester.tap(find.text(label));
      await tester.pump();
      await tester.pump();
      expect(port.sent, [vi.wsfAskShareText]);
      expect(port.origins.single, isNotNull, reason: 'iPad cần vị trí nút');
      expect(find.text(vi.wsfAskShared), findsOneWidget);
    });
  }

  testWidgets('đóng bảng chia sẻ: giữ nguyên nút, bấm lại được', (tester) async {
    final port = _Port(false);
    await _open(tester, port);
    for (var i = 1; i <= 2; i++) {
      await tester.tap(find.text(vi.wsfAskNewLink('Linh Trần')));
      await tester.pump();
      await tester.pump();
      expect(port.sent.length, i);
    }
    expect(find.text(vi.wsfAskShared), findsNothing);
  });

  testWidgets('bảng chia sẻ lỗi: báo lỗi, không báo đã chia sẻ', (tester) async {
    await _open(tester, _Port(true, broken: true));
    await tester.tap(find.text(vi.wsfAskNewLink('Linh Trần')));
    await tester.pump();
    await tester.pump();
    expect(find.text(vi.shareSendFailed), findsOneWidget);
    expect(find.text(vi.wsfAskShared), findsNothing);
    expect(find.text(vi.wsfAskNewLink('Linh Trần')), findsOneWidget);
  });

  test('cổng thật: chỉ kết quả chọn nơi nhận mới tính là đã chia sẻ', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    for (final (raw, want) in [('com.line.app', true), ('', false), ('dev.fluttercommunity.plus/share/unavailable', false)]) {
      messenger.setMockMethodCallHandler(channel, (_) async => raw);
      expect(await SharePlusPort().shareText('x'), want, reason: raw);
    }
  });

  test('không còn chuỗi "đã nhắn" trong ba ngôn ngữ', () {
    for (final lang in ['vi', 'en', 'ja']) {
      final arb = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
      expect(arb.keys.where((k) => k.contains('wsfAsked')), isEmpty, reason: lang);
    }
  });
}
