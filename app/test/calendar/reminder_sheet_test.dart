import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/calendar/reminder_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

const vn = 'Asia/Ho_Chi_Minh';
final _start = DateTime.utc(2026, 11, 21, 2); // 09:00 21/11 giờ Việt Nam
final _now = DateTime.utc(2026, 11, 20, 8);

class Host {
  List<int>? result;
  bool closed = false;
}

Future<Host> open(WidgetTester tester, {List<int> initial = const [], bool canEdit = true, bool dark = false, double scale = 1, DateTime? now}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final host = Host();
  await tester.pumpWidget(MaterialApp(
    theme: buildTheme(dark ? Brightness.dark : Brightness.light),
    builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async {
              host.result = await showReminderSheet(context, initial: initial, canEdit: canEdit, startUtc: _start, viewerTz: vn, now: now ?? _now);
              host.closed = true;
            },
            child: const Text('Mở'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('Mở'));
  await tester.pumpAndSettle();
  return host;
}

Future<void> tapKey(WidgetTester tester, String k) async {
  await tester.ensureVisible(find.byKey(Key(k)));
  await tester.tap(find.byKey(Key(k)));
  await tester.pumpAndSettle();
}

String valueText(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('rm-custom-value'))).data!;

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  testWidgets('mở với lời nhắc đã có: chip được chọn, thẻ đã chọn và dòng xem trước', (tester) async {
    await open(tester, initial: [10]);
    expect(find.byKey(const Key('rm-chip-check-10')), findsOneWidget);
    expect(find.byKey(const Key('rm-chip-check-30')), findsNothing);
    expect(find.byKey(const Key('rm-pill-10')), findsOneWidget);
    expect(find.byKey(const Key('rm-fire-10')), findsOneWidget);
  });

  testWidgets('chọn/bỏ chip: Xong trả về danh sách chuẩn hóa tăng dần; Hủy trả về null', (tester) async {
    final a = await open(tester);
    await tapKey(tester, 'rm-chip-60');
    await tapKey(tester, 'rm-chip-10');
    await tapKey(tester, 'rm-chip-0');
    await tapKey(tester, 'rm-chip-10');
    await tapKey(tester, 'rm-done');
    expect(a.result, [0, 60]);
    final b = await open(tester, initial: [5]);
    await tapKey(tester, 'rm-chip-30');
    await tapKey(tester, 'rm-cancel');
    expect(b.closed, isTrue);
    expect(b.result, isNull);
  });

  testWidgets('gỡ bằng nút trên thẻ đã chọn', (tester) async {
    final h = await open(tester, initial: [10, 60]);
    await tapKey(tester, 'rm-rm-10');
    expect(find.byKey(const Key('rm-pill-10')), findsNothing);
    await tapKey(tester, 'rm-done');
    expect(h.result, [60]);
  });

  testWidgets('tùy chỉnh: mặc định 2 giờ; tăng giảm kẹp ≥ 1; đổi đơn vị; Thêm bỏ trùng', (tester) async {
    final h = await open(tester);
    expect(valueText(tester), '2');
    await tapKey(tester, 'rm-custom-plus');
    expect(valueText(tester), '3');
    for (var i = 0; i < 5; i++) {
      await tapKey(tester, 'rm-custom-minus');
    }
    expect(valueText(tester), '1');
    await tapKey(tester, 'rm-unit-day');
    await tapKey(tester, 'rm-custom-plus');
    await tapKey(tester, 'rm-add');
    expect(find.byKey(const Key('rm-pill-2880')), findsOneWidget);
    await tapKey(tester, 'rm-add');
    expect(find.byKey(const Key('rm-pill-2880')), findsOneWidget, reason: 'không trùng');
    await tapKey(tester, 'rm-unit-min');
    await tapKey(tester, 'rm-done');
    expect(h.result, [2880]);
  });

  testWidgets('tùy chỉnh kẹp tối đa 4 tuần (28 ngày)', (tester) async {
    await open(tester);
    await tapKey(tester, 'rm-unit-day');
    for (var i = 0; i < 40; i++) {
      await tester.tap(find.byKey(const Key('rm-custom-plus')));
    }
    await tester.pumpAndSettle();
    expect(valueText(tester), '28');
    await tapKey(tester, 'rm-add');
    expect(find.byKey(const Key('rm-pill-40320')), findsOneWidget);
  });

  testWidgets('tối đa 5 lời nhắc: chọn thêm bị bỏ qua và có ghi chú giới hạn', (tester) async {
    final h = await open(tester, initial: [0, 5, 10, 30, 60]);
    expect(find.byKey(const Key('rm-limit')), findsOneWidget);
    await tapKey(tester, 'rm-chip-1440');
    expect(find.byKey(const Key('rm-pill-1440')), findsNothing);
    await tapKey(tester, 'rm-add');
    expect(find.byKey(const Key('rm-pill-120')), findsNothing);
    await tapKey(tester, 'rm-done');
    expect(h.result, [0, 5, 10, 30, 60]);
  });

  testWidgets('đủ 5 lời nhắc: chọn thêm một lời nhắc NHỎ HƠN không được đẩy lời nhắc lớn nhất ra ngoài', (tester) async {
    final h = await open(tester, initial: [5, 10, 30, 60, 1440]);
    await tapKey(tester, 'rm-chip-0');
    expect(find.byKey(const Key('rm-pill-0')), findsNothing);
    expect(find.byKey(const Key('rm-pill-1440')), findsOneWidget);
    await tapKey(tester, 'rm-done');
    expect(h.result, [5, 10, 30, 60, 1440]);
  });

  testWidgets('đổi sang đơn vị lớn hơn kẹp lại giá trị (42 giờ → 28 ngày tối đa)', (tester) async {
    await open(tester);
    for (var i = 0; i < 45; i++) {
      await tester.tap(find.byKey(const Key('rm-custom-plus')));
    }
    await tester.pumpAndSettle();
    expect(valueText(tester), '47');
    await tapKey(tester, 'rm-unit-day');
    expect(valueText(tester), '28');
  });

  testWidgets('danh sách ban đầu chưa chuẩn (trùng, âm, sai thứ tự) được chuẩn hóa ngay khi mở', (tester) async {
    final h = await open(tester, initial: [60, 10, 10, -5]);
    expect(find.byKey(const Key('rm-pill-0')), findsOneWidget);
    expect(find.byKey(const Key('rm-pill--5')), findsNothing);
    await tapKey(tester, 'rm-done');
    expect(h.result, [0, 10, 60]);
  });

  testWidgets('xem trước giờ nhắc theo giờ người xem; lần đã qua ghi "Đã qua"', (tester) async {
    await open(tester, initial: [60, 1440]);
    expect(find.descendant(of: find.byKey(const Key('rm-fire-60')), matching: find.textContaining('08:00')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('rm-fire-60')), matching: find.textContaining('21/11')), findsOneWidget);
    // 1 ngày trước = 09:00 20/11 giờ VN = 02:00Z, trước "bây giờ" (08:00Z)
    expect(find.descendant(of: find.byKey(const Key('rm-fire-1440')), matching: find.text('Đã qua')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('rm-fire-60')), matching: find.text('Đã qua')), findsNothing);
  });

  testWidgets('chỉ xem: chip và nút khóa, chỉ có nút Đóng', (tester) async {
    final h = await open(tester, initial: [10], canEdit: false);
    await tester.tap(find.byKey(const Key('rm-chip-60')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rm-chip-check-60')), findsNothing);
    expect(find.byKey(const Key('rm-done')), findsNothing);
    expect(find.byKey(const Key('rm-rm-10')), findsNothing);
    expect(find.byKey(const Key('rm-add')), findsNothing);
    await tapKey(tester, 'rm-close');
    expect(h.result, isNull);
  });

  testWidgets('vùng chạm ≥ 44dp và chữ 200% không tràn', (tester) async {
    await open(tester, initial: [10, 60], scale: 2);
    expect(tester.takeException(), isNull);
    for (final k in ['rm-chip-0', 'rm-chip-60', 'rm-custom-minus', 'rm-custom-plus', 'rm-unit-min', 'rm-add', 'rm-rm-10', 'rm-done', 'rm-cancel']) {
      final s = tester.getSize(find.byKey(Key(k)));
      expect(s.height, greaterThanOrEqualTo(44), reason: '$k cao ${s.height}');
    }
  });

  for (final dark in [false, true]) {
    testWidgets('golden lời nhắc ${dark ? 'tối' : 'sáng'}', (tester) async {
      await open(tester, initial: [10, 1440], dark: dark);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reminder_sheet_${dark ? 'dark' : 'light'}.png'));
    });
  }
}
