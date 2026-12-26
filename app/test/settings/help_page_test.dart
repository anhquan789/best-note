import 'package:best_note/l10n/app_localizations.dart';
import 'dart:ui' show Tristate;

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/settings/help_faq.dart';
import 'package:best_note/features/settings/help_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

Future<List<String>> open(WidgetTester tester, {double scale = 1, AppEnv? env}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  await tester.pumpWidget(ProviderScope(
    overrides: [if (env != null) appEnvProvider.overrideWithValue(env)],
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: const Scaffold(body: HelpPage()),
    ),
  ));
  await tester.pump();
  return copied;
}

final faqVi = helpFaqFor(lookupAppLocalizations(const Locale('vi')));

void main() {
  setUpAll(loadTestFonts);

  test('mục "Trợ giúp" dẫn tới màn thật và không cần đăng nhập', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'help');
    expect(item.route, '/settings/help');
    expect(item.needsAuth, isFalse);
  });

  test('câu hỏi thường gặp: đủ số lượng, có nội dung, câu hỏi không trùng', () {
    expect(faqVi.length, greaterThanOrEqualTo(5));
    for (final f in faqVi) {
      expect(f.question.trim(), isNotEmpty);
      expect(f.answer.trim(), isNotEmpty);
    }
    expect({for (final f in faqVi) f.question}.length, faqVi.length);
  });

  test('trợ giúp không nhắc tính năng chưa chạy ở bản release (sinh trắc học, đồng bộ máy chủ, mời bằng liên kết)', () {
    const chuaCo = ['Face ID', 'vân tay', 'sinh trắc', 'máy chủ', 'Wi-Fi', 'liên kết mời', 'đồng bộ'];
    for (final f in faqVi) {
      for (final tu in chuaCo) {
        expect(f.question.contains(tu) || f.answer.contains(tu), isFalse, reason: '"$tu" trong "${f.question}"');
      }
    }
  });

  testWidgets('bản prod chưa có email hỗ trợ thật thì ẩn dòng email', (tester) async {
    await open(tester, env: AppEnv.prod);
    await tester.scrollUntilVisible(find.text(faqVi.last.question), 200, scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('help-mail')), findsNothing);
  });

  testWidgets('mở đầu chỉ hiện câu hỏi, chưa hiện câu trả lời', (tester) async {
    await open(tester);
    expect(find.text(faqVi.first.question), findsOneWidget);
    expect(find.text(faqVi.first.answer), findsNothing);
  });

  testWidgets('chạm câu hỏi mở câu trả lời; mở câu khác thì đóng câu cũ; chạm lại thì đóng', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('help-q-0')));
    await tester.pump();
    expect(find.text(faqVi[0].answer), findsOneWidget);
    await tester.tap(find.byKey(const Key('help-q-1')));
    await tester.pump();
    expect(find.text(faqVi[0].answer), findsNothing);
    expect(find.text(faqVi[1].answer), findsOneWidget);
    await tester.tap(find.byKey(const Key('help-q-1')));
    await tester.pump();
    expect(find.text(faqVi[1].answer), findsNothing);
  });

  testWidgets('câu hỏi báo trạng thái mở/đóng cho trình đọc màn hình', (tester) async {
    await open(tester);
    expect(tester.getSemantics(find.byKey(const Key('help-q-0'))).flagsCollection.isExpanded, Tristate.isFalse);
    await tester.tap(find.byKey(const Key('help-q-0')));
    await tester.pump();
    expect(tester.getSemantics(find.byKey(const Key('help-q-0'))).flagsCollection.isExpanded, Tristate.isTrue);
  });

  testWidgets('sao chép email hỗ trợ và báo đã sao chép', (tester) async {
    final copied = await open(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('help-mail')), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('help-mail')));
    await tester.pump();
    expect(copied, [AppEnv.dev.supportEmail]);
    expect(find.text('Đã sao chép địa chỉ email hỗ trợ'), findsOneWidget);
  });

  testWidgets('chữ 200% không tràn', (tester) async {
    await open(tester, scale: 2);
    await tester.tap(find.byKey(const Key('help-q-0')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
