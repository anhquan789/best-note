import 'package:best_note/core/router/app_page.dart';
import 'package:best_note/core/state/haptics.dart';
import 'package:best_note/core/theme/app_motion.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  group('chuyển trang (appRoute)', () {
    Future<GoRouter> pumpRouter(WidgetTester tester, {required bool reduce, TargetPlatform? platform}) async {
      final router = GoRouter(routes: [
        appRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('A'))),
        appRoute(path: '/b', builder: (_, _) => const Scaffold(body: Text('B'))),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(
        theme: buildTheme(Brightness.light).copyWith(platform: platform),
        routerConfig: router,
        builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: reduce), child: c!),
      ));
      return router;
    }

    double opacityOfB(WidgetTester tester) => tester.widget<FadeTransition>(find.ancestor(of: find.text('B'), matching: find.byType(FadeTransition)).first).opacity.value;

    testWidgets('Android: mờ dần + trượt theo token, xong sau 340 ms', (tester) async {
      final router = await pumpRouter(tester, reduce: false, platform: TargetPlatform.android);
      router.push('/b');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(opacityOfB(tester), inExclusiveRange(0, 1));
      await tester.pump(const Duration(milliseconds: 400));
      expect(opacityOfB(tester), 1);
    });

    for (final p in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('giảm chuyển động ($p): trang mới hiện ngay, quay lại cũng ngay', (tester) async {
        final router = await pumpRouter(tester, reduce: true, platform: p);
        router.push('/b');
        await tester.pump();
        await tester.pump();
        expect(find.text('B'), findsOneWidget);
        expect(tester.hasRunningAnimations, isFalse);
        router.pop();
        await tester.pump();
        await tester.pump();
        expect(find.text('B'), findsNothing);
      });
    }

    testWidgets('iOS: vuốt từ mép trái để quay lại (cử chỉ gốc không bị mất)', (tester) async {
      final router = await pumpRouter(tester, reduce: false, platform: TargetPlatform.iOS);
      router.push('/b');
      await tester.pumpAndSettle();
      expect(find.text('B'), findsOneWidget);
      await tester.dragFrom(const Offset(4, 300), const Offset(600, 0)); // quá nửa chiều rộng thì thoát
      await tester.pumpAndSettle();
      expect(find.text('B'), findsNothing);
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('Android: vuốt từ mép trái không tự động quay lại (dùng cử chỉ hệ thống)', (tester) async {
      final router = await pumpRouter(tester, reduce: false, platform: TargetPlatform.android);
      router.push('/b');
      await tester.pumpAndSettle();
      await tester.dragFrom(const Offset(4, 300), const Offset(600, 0));
      await tester.pumpAndSettle();
      expect(find.text('B'), findsOneWidget);
    });
  });

  group('Haptics (có cài đặt tắt rung)', () {
    Future<List<String>> record(WidgetTester tester, Future<void> Function(ProviderContainer c) body, {bool enabled = true}) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
        if (c.method == 'HapticFeedback.vibrate') calls.add('${c.arguments}');
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      final c = ProviderContainer(overrides: [if (!enabled) hapticsEnabledProvider.overrideWith(() => _HapticsOff())]);
      addTearDown(c.dispose);
      await body(c);
      return calls;
    }

    testWidgets('mặc định bật: bốn loại rung phát ra', (tester) async {
      final calls = await record(tester, (c) async {
        final h = c.read(hapticsProvider);
        await h.tap();
        await h.select();
        await h.success();
        await h.warning();
      });
      expect(calls, ['HapticFeedbackType.lightImpact', 'HapticFeedbackType.selectionClick', 'HapticFeedbackType.mediumImpact', 'HapticFeedbackType.heavyImpact']);
    });

    testWidgets('tắt rung: không phát gì', (tester) async {
      final calls = await record(tester, (c) async {
        final h = c.read(hapticsProvider);
        await h.tap();
        await h.select();
        await h.success();
        await h.warning();
      }, enabled: false);
      expect(calls, isEmpty);
    });

    testWidgets('đổi cài đặt giữa chừng có hiệu lực ngay', (tester) async {
      final calls = await record(tester, (c) async {
        await c.read(hapticsProvider).tap();
        c.read(hapticsEnabledProvider.notifier).set(false);
        await c.read(hapticsProvider).tap();
        c.read(hapticsEnabledProvider.notifier).set(true);
        await c.read(hapticsProvider).tap();
      });
      expect(calls, hasLength(2));
    });
  });
}

class _HapticsOff extends HapticsEnabledNotifier {
  @override
  bool build() => false;
}
