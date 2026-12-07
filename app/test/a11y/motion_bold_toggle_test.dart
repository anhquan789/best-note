import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_motion.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/a11y_scope.dart';
import 'package:best_note/features/settings/text_size_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _Box extends StatefulWidget {
  const _Box();
  @override
  State<_Box> createState() => _BoxState();
}

class _BoxState extends State<_Box> {
  bool big = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => big = !big),
        child: AnimatedContainer(key: const Key('box'), duration: context.motion.base, width: big ? 200 : 100, height: 50),
      );
}

Future<ProviderContainer> pump(WidgetTester tester, Widget child, {Map<String, Object> prefs = const {}, bool systemReduce = false, bool systemBold = false}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(sp)]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(disableAnimations: systemReduce, boldText: systemBold), child: A11yScope(child: w!)),
      home: Scaffold(body: child),
    ),
  ));
  await tester.pump();
  return c;
}

/// WP-19 lát 2: công tắc "Giảm chuyển động" và "Chữ đậm" trong app (ngoài cài đặt của hệ thống).
void main() {
  setUpAll(loadTestFonts);

  test('mặc định tắt cả hai và lưu/đọc lại được', () async {
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final a = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(sp)]);
    addTearDown(a.dispose);
    expect((a.read(reduceMotionProvider), a.read(boldTextProvider)), (false, false));
    a.read(reduceMotionProvider.notifier).set(true);
    a.read(boldTextProvider.notifier).set(true);
    final b = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(sp)]);
    addTearDown(b.dispose);
    expect((b.read(reduceMotionProvider), b.read(boldTextProvider)), (true, true));
  });

  testWidgets('bật giảm chuyển động trong app: thời lượng về 0 và hoạt ảnh xong ngay', (tester) async {
    final c = await pump(tester, const _Box(), prefs: {'pref.reduceMotion': true});
    expect(c.read(reduceMotionProvider), isTrue);
    await tester.tap(find.byKey(const Key('box')));
    await tester.pump();
    expect(tester.getSize(find.byKey(const Key('box'))).width, 200, reason: 'xong ngay ở khung đầu, không chạy hoạt ảnh');
  });

  testWidgets('tắt: hoạt ảnh vẫn chạy bình thường', (tester) async {
    await pump(tester, const _Box());
    await tester.tap(find.byKey(const Key('box')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final w = tester.getSize(find.byKey(const Key('box'))).width;
    expect(w, inExclusiveRange(100, 200), reason: 'đang chạy dở');
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const Key('box'))).width, 200);
  });

  testWidgets('hệ thống đã bật giảm chuyển động thì vẫn tắt hoạt ảnh dù công tắc trong app tắt', (tester) async {
    await pump(tester, const _Box(), systemReduce: true);
    await tester.tap(find.byKey(const Key('box')));
    await tester.pump();
    expect(tester.getSize(find.byKey(const Key('box'))).width, 200);
  });

  testWidgets('chữ đậm: bật trong app thì MediaQuery.boldText = true; tắt thì giữ theo hệ thống', (tester) async {
    late BuildContext ctx;
    Widget probe() => Builder(builder: (c) {
          ctx = c;
          return const SizedBox();
        });
    await pump(tester, probe(), prefs: {'pref.boldText': true});
    expect(MediaQuery.boldTextOf(ctx), isTrue);
    await pump(tester, probe());
    expect(MediaQuery.boldTextOf(ctx), isFalse);
    await pump(tester, probe(), systemBold: true);
    expect(MediaQuery.boldTextOf(ctx), isTrue, reason: 'hệ thống bật thì luôn đậm');
  });

  group('màn Cỡ chữ và trợ năng', () {
    testWidgets('có hai công tắc và bật/tắt lưu được', (tester) async {
      tester.view.physicalSize = const Size(402, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = await pump(tester, const TextSizePage());
      for (final k in ['a11y-motion-switch', 'a11y-bold-switch']) {
        await tester.ensureVisible(find.byKey(Key(k)));
      }
      await tester.tap(find.byKey(const Key('a11y-motion-switch')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('a11y-bold-switch')));
      await tester.pump();
      expect((c.read(reduceMotionProvider), c.read(boldTextProvider)), (true, true));
    });

    testWidgets('không tràn ở chữ 200% và giao diện tối', (tester) async {
      tester.view.physicalSize = const Size(402, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      await tester.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
        child: MaterialApp(
          theme: buildTheme(Brightness.dark),
          builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(2)), child: A11yScope(child: w!)),
          home: const Scaffold(body: TextSizePage()),
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
