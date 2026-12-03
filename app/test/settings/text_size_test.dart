import 'dart:ui' show Tristate;

import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/text_scale_scope.dart';
import 'package:best_note/bootstrap.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/features/settings/text_size_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

Future<ProviderContainer> container([Map<String, Object> saved = const {}]) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(c.dispose);
  return c;
}

Widget host(ProviderContainer c, Widget child, {double systemScale = 1}) => UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(systemScale)), child: w!),
        home: child,
      ),
    );

void main() {
  setUpAll(loadTestFonts);

  group('textScaleProvider', () {
    test('mặc định là "theo hệ thống" (null): không ghi đè cỡ chữ của máy', () async {
      expect((await container()).read(textScaleProvider), isNull);
    });

    test('useSystem bỏ lựa chọn riêng và xóa giá trị đã lưu', () async {
      final c = await container();
      c.read(textScaleProvider.notifier).set(150);
      expect(c.read(textScaleProvider), 150);
      c.read(textScaleProvider.notifier).useSystem();
      expect(c.read(textScaleProvider), isNull);
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('pref.textScale'), isFalse);
    });

    test('set làm tròn về bội của 5 và kẹp trong 85–200', () async {
      final c = await container();
      final n = c.read(textScaleProvider.notifier);
      n.set(132);
      expect(c.read(textScaleProvider), 130);
      n.set(133);
      expect(c.read(textScaleProvider), 135);
      n.set(40);
      expect(c.read(textScaleProvider), 85);
      n.set(900);
      expect(c.read(textScaleProvider), 200);
    });

    test('lưu bền: container mới đọc lại đúng giá trị', () async {
      final c = await container();
      c.read(textScaleProvider.notifier).set(150);
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(c2.dispose);
      expect(c2.read(textScaleProvider), 150);
    });

    test('giá trị đã lưu hỏng hoặc ngoài khoảng thì về 100% (hoặc kẹp), không ném lỗi', () async {
      expect((await container({'pref.textScale': 'abc'})).read(textScaleProvider), isNull);
      expect((await container({'pref.textScale': 5})).read(textScaleProvider), 85);
      expect((await container({'pref.textScale': 999})).read(textScaleProvider), 200);
    });
  });

  group('TextScaleScope', () {
    testWidgets('áp dụng cỡ chữ đã chọn cho cả cây bên dưới (thay cỡ hệ thống)', (tester) async {
      final c = await container({'pref.textScale': 150});
      late BuildContext inner;
      await tester.pumpWidget(host(c, TextScaleScope(child: Builder(builder: (ctx) {
        inner = ctx;
        return const SizedBox();
      }))));
      expect(MediaQuery.textScalerOf(inner).scale(10), 15);
      c.read(textScaleProvider.notifier).set(200);
      await tester.pump();
      expect(MediaQuery.textScalerOf(inner).scale(10), 20);
    });
  });

  group('TextScaleScope và cỡ chữ hệ thống', () {
    Future<double> effective(WidgetTester tester, ProviderContainer c, double system) async {
      late BuildContext inner;
      await tester.pumpWidget(host(c, TextScaleScope(child: Builder(builder: (ctx) {
        inner = ctx;
        return const SizedBox();
      })), systemScale: system));
      return MediaQuery.textScalerOf(inner).scale(10) / 10;
    }

    testWidgets('chưa chọn gì: giữ nguyên cỡ chữ của máy (hệ thống 130% vẫn 130%)', (tester) async {
      expect(await effective(tester, await container(), 1.3), closeTo(1.3, 1e-9));
    });

    testWidgets('chọn 100% thì là 100% dù máy đặt 130% (thay thế, màn hình nói rõ điều đó)', (tester) async {
      expect(await effective(tester, await container({'pref.textScale': 100}), 1.3), closeTo(1.0, 1e-9));
    });

    testWidgets('chọn 200% khi máy 130% thì 200%; giá trị số cũ vẫn đọc được', (tester) async {
      expect(await effective(tester, await container({'pref.textScale': 200}), 1.3), closeTo(2.0, 1e-9));
    });

    testWidgets('cỡ chữ máy vượt 200% và chưa chọn gì: không bị cắt bớt', (tester) async {
      expect(await effective(tester, await container(), 2.5), closeTo(2.5, 1e-9));
    });
  });

  group('TextSizePage', () {
    Future<void> open(WidgetTester tester, ProviderContainer c, {double systemScale = 1}) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(host(c, const TextScaleScope(child: TextSizePage()), systemScale: systemScale));
      await tester.pump();
    }

    String value(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('text-size-value'))).data!;

    testWidgets('hiện giá trị hiện tại, thanh trượt 85–200 bước 5, bảy mức chọn nhanh và ghi chú xem trước', (tester) async {
      final c = await container({'pref.textScale': 130});
      await open(tester, c);
      expect(value(tester), '130%');
      final s = tester.widget<Slider>(find.byKey(const Key('text-size-slider')));
      expect([s.min, s.max, s.divisions, s.value], [85, 200, 23, 130]);
      for (final p in [85, 100, 115, 130, 150, 175, 200]) {
        expect(find.byKey(Key('text-size-preset-$p')), findsOneWidget, reason: '$p');
      }
      expect(find.byKey(const Key('text-size-preview')), findsOneWidget);
    });

    testWidgets('chạm mức chọn nhanh áp dụng ngay và lưu', (tester) async {
      final c = await container();
      await open(tester, c);
      await tester.tap(find.byKey(const Key('text-size-preset-150')));
      await tester.pump();
      expect(c.read(textScaleProvider), 150);
      expect(value(tester), '150%');
    });

    testWidgets('kéo thanh trượt chỉ xem trước; nhả tay mới áp dụng cho cả app', (tester) async {
      final c = await container();
      await open(tester, c);
      final s = tester.widget<Slider>(find.byKey(const Key('text-size-slider')));
      s.onChanged!(170);
      await tester.pump();
      expect(value(tester), '170%');
      expect(c.read(textScaleProvider), isNull, reason: 'chưa nhả tay');
      tester.widget<Slider>(find.byKey(const Key('text-size-slider'))).onChangeEnd!(170);
      await tester.pump();
      expect(c.read(textScaleProvider), 170);
    });

    testWidgets('có lựa chọn "Theo hệ thống": đang chọn khi chưa đặt riêng, hiện cỡ chữ của máy; chọn lại thì bỏ cỡ riêng', (tester) async {
      final c = await container();
      await open(tester, c, systemScale: 1.3);
      expect(value(tester), '130%', reason: 'hiện cỡ chữ đang theo máy');
      expect(find.byKey(const Key('text-size-source')), findsOneWidget);
      for (final p in [85, 100, 115, 130, 150, 175, 200]) {
        expect(find.byKey(Key('text-size-preset-$p')), findsOneWidget);
      }
      final sysSel = tester.widget<Semantics>(find.descendant(of: find.byKey(const Key('text-size-system')), matching: find.byType(Semantics)).first);
      expect(sysSel.properties.selected, isTrue);
      await tester.tap(find.byKey(const Key('text-size-preset-175')));
      await tester.pump();
      expect(c.read(textScaleProvider), 175);
      await tester.tap(find.byKey(const Key('text-size-system')));
      await tester.pump();
      expect(c.read(textScaleProvider), isNull);
      expect(value(tester), '130%');
    });

    testWidgets('mức đang chọn có trạng thái selected cho trình đọc màn hình; nút đủ 44dp', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await container({'pref.textScale': 115});
      await open(tester, c);
      expect(tester.getSemantics(find.byKey(const Key('text-size-preset-115'))).flagsCollection.isSelected, Tristate.isTrue);
      expect(tester.getSemantics(find.byKey(const Key('text-size-preset-100'))).flagsCollection.isSelected, Tristate.isFalse);
      for (final p in [85, 100, 115, 130, 150, 175, 200]) {
        expect(tester.getSize(find.byKey(Key('text-size-preset-$p'))).height, greaterThanOrEqualTo(44), reason: '$p');
      }
      handle.dispose();
    });

    testWidgets('ở 200% màn không tràn (không overflow), kể cả khi hệ thống cũng 200%', (tester) async {
      final c = await container({'pref.textScale': 200});
      await open(tester, c, systemScale: 2);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  test('mục "Cỡ chữ và trợ năng" trong Cài đặt dẫn tới màn thật, dùng được cả khi chưa đăng nhập/ngoại tuyến', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'text');
    expect(item.route, '/settings/text');
    expect(item.needsAuth, isFalse);
  });

  testWidgets('cả app áp dụng cỡ chữ đã lưu (BestNoteApp)', (tester) async {
    final c = await container({'pref.textScale': 150});
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const BestNoteApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final ctx = tester.element(find.byType(Scaffold).first);
    expect(MediaQuery.textScalerOf(ctx).scale(10), 15);
  });
}
