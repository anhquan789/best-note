import 'package:best_note/core/router/app_page.dart';
import 'package:best_note/core/theme/app_motion.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Widget host(Widget child, {bool reduce = false}) => MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: reduce), child: c!),
      home: child,
    );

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
        child: AnimatedContainer(key: const Key('box'), duration: context.motion.base, curve: AppMotion.standard, width: big ? 200 : 100, height: 50),
      );
}

void main() {
  group('AppMotion', () {
    test('thời lượng chuẩn 120/220/340 ms và đường cong theo token CSS', () {
      const m = AppMotion.standardSet;
      expect((m.fast.inMilliseconds, m.base.inMilliseconds, m.slow.inMilliseconds), (120, 220, 340));
      expect(AppMotion.standard, const Cubic(.2, .8, .2, 1));
      expect(AppMotion.spring, const Cubic(.34, 1.56, .64, 1));
      expect(AppMotion.spring.transform(.5), greaterThan(.5));
    });

    test('đường cong lò xo vọt quá 1 rồi về 1; đường chuẩn không vọt', () {
      final peak = [for (var i = 0; i <= 100; i++) AppMotion.spring.transform(i / 100)].reduce((a, b) => a > b ? a : b);
      expect(peak, greaterThan(1));
      expect(AppMotion.spring.transform(1), 1);
      expect([for (var i = 0; i <= 100; i++) AppMotion.standard.transform(i / 100)].every((v) => v <= 1), isTrue);
    });

    test('giảm chuyển động: mọi thời lượng bằng 0', () {
      final r = AppMotion.standardSet.resolve(reduced: true);
      expect([r.fast, r.base, r.slow, r.countdown], everyElement(Duration.zero));
      expect(AppMotion.standardSet.resolve(reduced: false).base, const Duration(milliseconds: 220));
    });

    test('buildTheme đăng ký AppMotion như AppTokens', () {
      for (final b in Brightness.values) {
        expect(buildTheme(b).extension<AppMotion>(), isNotNull);
      }
    });

    testWidgets('context.motion theo MediaQuery.disableAnimations', (tester) async {
      late AppMotion normal, reduced;
      await tester.pumpWidget(host(Builder(builder: (c) {
        normal = c.motion;
        return const SizedBox();
      })));
      await tester.pumpWidget(host(Builder(builder: (c) {
        reduced = c.motion;
        return const SizedBox();
      }), reduce: true));
      expect(normal.base, const Duration(milliseconds: 220));
      expect(reduced.base, Duration.zero);
    });

    testWidgets('rung phát ra qua HapticFeedback', (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
        if (c.method == 'HapticFeedback.vibrate') calls.add('${c.arguments}');
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await AppMotion.tap();
      await AppMotion.select();
      await AppMotion.success();
      await AppMotion.warning();
      expect(calls, ['HapticFeedbackType.lightImpact', 'HapticFeedbackType.selectionClick', 'HapticFeedbackType.mediumImpact', 'HapticFeedbackType.heavyImpact']);
    });
  });

  group('hiệu ứng ẩn dùng token', () {
    testWidgets('bình thường: AnimatedContainer đang chạy sau 1 khung; hết sau 220 ms', (tester) async {
      await tester.pumpWidget(host(const Scaffold(body: Align(alignment: Alignment.topLeft, child: _Box()))));
      await tester.tap(find.byKey(const Key('box')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final mid = tester.getSize(find.byKey(const Key('box'))).width;
      expect(mid, inExclusiveRange(100, 200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getSize(find.byKey(const Key('box'))).width, 200);
    });

    testWidgets('giảm chuyển động: hoàn tất ngay ở khung đầu tiên', (tester) async {
      await tester.pumpWidget(host(const Scaffold(body: Align(alignment: Alignment.topLeft, child: _Box())), reduce: true));
      await tester.tap(find.byKey(const Key('box')));
      await tester.pump();
      await tester.pump();
      expect(tester.getSize(find.byKey(const Key('box'))).width, 200);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('PageController.goTo', () {
    Future<PageController> pumpPages(WidgetTester tester, {required bool reduce}) async {
      final c = PageController();
      addTearDown(c.dispose);
      await tester.pumpWidget(host(Scaffold(body: PageView(controller: c, children: const [Text('a'), Text('b')])), reduce: reduce));
      return c;
    }

    testWidgets('giảm chuyển động: nhảy thẳng, không vi phạm assert thời lượng 0', (tester) async {
      final c = await pumpPages(tester, reduce: true);
      late BuildContext ctx;
      await tester.pumpWidget(host(Builder(builder: (context) {
        ctx = context;
        return Scaffold(body: PageView(controller: c, children: const [Text('a'), Text('b')]));
      }), reduce: true));
      await c.goTo(ctx, 1);
      await tester.pump();
      expect(c.page, 1);
      expect(find.text('b'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('bình thường: trượt trong 340 ms', (tester) async {
      final c = PageController();
      addTearDown(c.dispose);
      late BuildContext ctx;
      await tester.pumpWidget(host(Builder(builder: (context) {
        ctx = context;
        return Scaffold(body: PageView(controller: c, children: const [Text('a'), Text('b')]));
      })));
      c.goTo(ctx, 1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.page, inExclusiveRange(0, 1));
      await tester.pump(const Duration(milliseconds: 400));
      expect(c.page, 1);
    });
  });

  group('chuyển trang (AppPage qua appRoute)', () {
    Future<GoRouter> pumpRouter(WidgetTester tester, {required bool reduce}) async {
      final router = GoRouter(routes: [
        appRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('A'))),
        appRoute(path: '/b', builder: (_, _) => const Scaffold(body: Text('B'))),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(
        theme: buildTheme(Brightness.light),
        routerConfig: router,
        builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: reduce), child: c!),
      ));
      return router;
    }

    double opacityOfB(WidgetTester tester) => tester.widget<FadeTransition>(find.ancestor(of: find.text('B'), matching: find.byType(FadeTransition)).first).opacity.value;

    testWidgets('bình thường: đang mờ dần giữa chừng, xong sau 340 ms', (tester) async {
      final router = await pumpRouter(tester, reduce: false);
      router.push('/b');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(opacityOfB(tester), inExclusiveRange(0, 1));
      await tester.pump(const Duration(milliseconds: 400));
      expect(opacityOfB(tester), 1);
    });

    testWidgets('giảm chuyển động: trang mới hiện đủ ngay sau khung đầu tiên', (tester) async {
      final router = await pumpRouter(tester, reduce: true);
      router.push('/b');
      await tester.pump();
      await tester.pump();
      expect(opacityOfB(tester), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
