import 'dart:async';
import 'dart:ui' as ui;

import 'package:best_note/core/error/global_errors.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_error_block.dart';
import 'package:best_note/data/errors/crash_reporter.dart';
import 'package:best_note/data/errors/error_log.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q72: lỗi trong build, trong Future không bắt và trong callback đều vào nhật ký; app không sập và hiện khối "Có lỗi xảy ra".
class _Boom extends StatelessWidget {
  const _Boom();
  @override
  Widget build(BuildContext context) => throw StateError('BÍ-MẬT-123 trong build');
}

Widget _host(Widget child, {String lang = 'vi', bool dark = false}) => MaterialApp(
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  setUpAll(loadTestFonts);
  final t0 = DateTime.utc(2026, 12, 11, 8);

  late ErrorLog log;
  late LocalCrashReporter reporter;
  late void Function() restore;

  setUp(() {
    log = ErrorLog();
    reporter = LocalCrashReporter(log: log, now: () => t0, currentScreen: () => '/notes');
  });
  tearDown(() => restore());  // restore có thể gọi hai lần: an toàn vì chỉ gán lại giá trị cũ

  testWidgets('lỗi trong build: ghi nhật ký, hiện khối lỗi thay màn đỏ, app không sập', (tester) async {
    restore = installGlobalErrorHandling(reporter);
    await tester.pumpWidget(_host(const _Boom()));
    expect(find.byKey(const Key('error-block')), findsOneWidget);
    expect(find.text('Có lỗi xảy ra'), findsOneWidget);
    expect(tester.takeException(), isNotNull); // lỗi đã được báo qua FlutterError.onError của trình test; app vẫn dựng tiếp
    expect(log.entries.where((e) => e.source == ErrorSource.flutter).length, greaterThanOrEqualTo(1));
    expect(log.entries.first.type, 'StateError');
    expect(log.toJson().contains('BÍ-MẬT-123'), isFalse);
    restore(); // khung kiểm thử đòi ErrorWidget.builder được trả lại ngay trong thân test
  });

  testWidgets('lỗi trong callback (nhấn nút ném lỗi): vào nhật ký, app vẫn chạy', (tester) async {
    restore = installGlobalErrorHandling(reporter);
    await tester.pumpWidget(_host(TextButton(onPressed: () => throw ArgumentError('BÍ-MẬT-123'), child: const Text('bấm'))));
    await tester.tap(find.text('bấm'));
    await tester.pump();
    tester.takeException();
    expect(log.entries.single.type, 'ArgumentError');
    expect(find.text('bấm'), findsOneWidget);
    expect(log.toJson().contains('BÍ-MẬT-123'), isFalse);
    restore();
  });

  test('lỗi nền tảng (PlatformDispatcher.onError): ghi nhật ký và báo đã xử lý', () {
    restore = installGlobalErrorHandling(reporter);
    final handled = ui.PlatformDispatcher.instance.onError!(StateError('BÍ-MẬT-123'), StackTrace.current);
    expect(handled, isTrue);
    expect(log.entries.single.source, ErrorSource.platform);
    expect(log.toJson().contains('BÍ-MẬT-123'), isFalse);
  });

  test('Future không bắt trong vùng bảo vệ: vào nhật ký, không làm sập', () async {
    restore = installGlobalErrorHandling(reporter);
    await runGuarded(reporter, () async {
      unawaited(Future<void>.error(FormatException('BÍ-MẬT-123')));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    expect(log.entries.single.source, ErrorSource.zone);
    expect(log.entries.single.type, 'FormatException');
    expect(log.toJson().contains('BÍ-MẬT-123'), isFalse);
  });

  test('gỡ cài đặt trả lại trình xử lý cũ', () {
    final before = FlutterError.onError;
    final inst = installGlobalErrorHandling(reporter);
    expect(FlutterError.onError, isNot(before));
    inst();
    expect(FlutterError.onError, before);
    restore = () {};
  });

  for (final lang in ['vi', 'en', 'ja']) {
    for (final dark in [false, true]) {
      testWidgets('khối lỗi $lang ${dark ? 'tối' : 'sáng'} ở chữ 200%: đủ chữ và nút, không tràn', (tester) async {
        restore = () {};
        tester.view.physicalSize = const Size(320, 560);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MediaQuery(data: const MediaQueryData(size: Size(320, 560), textScaler: TextScaler.linear(2)), child: _host(const AppErrorBlock(), lang: lang, dark: dark)));
        await tester.pump();
        final l = lookupAppLocalizations(Locale(lang));
        expect(find.text(l.crashBlockTitle), findsOneWidget);
        expect(find.text(l.crashBlockText), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  test('lời nhắn khối lỗi có ở cả ba ngôn ngữ và khác nhau', () {
    final t = {for (final c in ['vi', 'en', 'ja']) lookupAppLocalizations(Locale(c)).crashBlockTitle};
    expect(t, hasLength(3));
    expect(lookupAppLocalizations(const Locale('vi')).crashBlockTitle, 'Có lỗi xảy ra');
  });
}
