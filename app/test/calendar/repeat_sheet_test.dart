import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/calendar/repeat_draft.dart';
import 'package:best_note/features/calendar/repeat_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

final _mon = DateTime.utc(2026, 11, 2);

/// Mở sheet từ nút "Mở"; kết quả khi đóng sheet ghi vào [result].
class RepeatHost {
  RepeatDraft? result;
  bool closed = false;
}

Future<RepeatHost> open(WidgetTester tester, {RepeatDraft? initial, bool canEdit = true, bool dark = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final host = RepeatHost();
  await tester.pumpWidget(MaterialApp(
    theme: buildTheme(dark ? Brightness.dark : Brightness.light),
    builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async {
              host.result = await showRepeatSheet(context, initial: initial ?? RepeatDraft.none(_mon), canEdit: canEdit);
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

String sentence(WidgetTester tester) => (tester.widget<Text>(find.descendant(of: find.byKey(const Key('repeat-sentence')), matching: find.byType(Text)))).data!;

Future<void> tapKey(WidgetTester tester, String k) async {
  await tester.ensureVisible(find.byKey(Key(k)));
  await tester.tap(find.byKey(Key(k)));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  testWidgets('mặc định: năm lựa chọn, "Không lặp" được chọn, câu mô tả, nút Hủy và Xong', (tester) async {
    await open(tester);
    for (final k in ['none', 'daily', 'weekly', 'monthly', 'custom']) {
      expect(find.byKey(Key('repeat-opt-$k')), findsOneWidget, reason: k);
    }
    expect(find.byKey(const Key('repeat-radio-on')), findsOneWidget);
    expect(sentence(tester), 'Không lặp');
    expect(find.byKey(const Key('repeat-done')), findsOneWidget);
    expect(find.byKey(const Key('repeat-cancel')), findsOneWidget);
    expect(find.byKey(const Key('repeat-custom-panel')), findsNothing);
  });

  testWidgets('chọn Hằng tuần: câu mô tả và các lần kế tiếp cập nhật (6 thẻ ngày)', (tester) async {
    await open(tester);
    await tapKey(tester, 'repeat-opt-weekly');
    expect(sentence(tester), 'Mỗi Thứ Hai');
    expect(find.byWidgetPredicate((w) => w.key.toString().startsWith("[<'repeat-preview-")), findsNWidgets(6));
    expect(find.text('2/11'), findsOneWidget);
    expect(find.text('7/12'), findsOneWidget);
  });

  testWidgets('Tùy chỉnh: hiện panel, mỗi 2 tuần T2+T4; tăng khoảng và đổi ngày cập nhật câu', (tester) async {
    await open(tester);
    await tapKey(tester, 'repeat-opt-custom');
    expect(find.byKey(const Key('repeat-custom-panel')), findsOneWidget);
    expect(sentence(tester), 'Mỗi 2 tuần vào Thứ Hai, Thứ Tư');
    await tapKey(tester, 'repeat-interval-plus');
    expect(sentence(tester), 'Mỗi 3 tuần vào Thứ Hai, Thứ Tư');
    await tapKey(tester, 'repeat-interval-minus');
    await tapKey(tester, 'repeat-interval-minus');
    expect(sentence(tester), 'Mỗi Thứ Hai, Thứ Tư');
    await tapKey(tester, 'repeat-day-5');
    expect(sentence(tester), 'Mỗi Thứ Hai, Thứ Tư, Thứ Sáu');
  });

  testWidgets('không bỏ được ngày cuối cùng', (tester) async {
    await open(tester);
    await tapKey(tester, 'repeat-opt-custom');
    await tapKey(tester, 'repeat-day-1');
    await tapKey(tester, 'repeat-day-3');
    expect(sentence(tester), contains('Thứ Tư'));
    expect(find.byKey(const Key('repeat-day-3')), findsOneWidget);
  });

  testWidgets('đơn vị Ngày/Tháng ẩn hàng chọn thứ', (tester) async {
    await open(tester);
    await tapKey(tester, 'repeat-opt-custom');
    expect(find.byKey(const Key('repeat-day-1')), findsOneWidget);
    await tapKey(tester, 'repeat-unit-daily');
    expect(find.byKey(const Key('repeat-day-1')), findsNothing);
    expect(sentence(tester), 'Mỗi 2 ngày');
    await tapKey(tester, 'repeat-unit-monthly');
    expect(sentence(tester), 'Mỗi 2 tháng vào ngày 2');
  });

  testWidgets('kết thúc: sau số lần có bộ đếm (mặc định 10), tăng giảm, kẹp 2..99', (tester) async {
    await open(tester, initial: RepeatDraft.none(_mon).withOption(RepeatOption.weekly));
    await tapKey(tester, 'repeat-end-count');
    expect(find.byKey(const Key('repeat-count-value')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('repeat-count-value'))).data, '10');
    await tapKey(tester, 'repeat-count-plus');
    expect(sentence(tester), 'Mỗi Thứ Hai, 11 lần');
    for (var i = 0; i < 12; i++) {
      await tapKey(tester, 'repeat-count-minus');
    }
    expect(tester.widget<Text>(find.byKey(const Key('repeat-count-value'))).data, '2');
    expect(find.byWidgetPredicate((w) => w.key.toString().startsWith("[<'repeat-preview-")), findsNWidgets(2));
  });

  testWidgets('kết thúc: đến ngày, các nút nhanh +1 tháng và hết năm', (tester) async {
    await open(tester, initial: RepeatDraft.none(_mon).withOption(RepeatOption.weekly));
    await tapKey(tester, 'repeat-end-date');
    expect(sentence(tester), 'Mỗi Thứ Hai, đến 31/12');
    await tapKey(tester, 'repeat-quick-month1');
    expect(sentence(tester), 'Mỗi Thứ Hai, đến 2/12');
    await tapKey(tester, 'repeat-end-never');
    expect(sentence(tester), 'Mỗi Thứ Hai');
  });

  testWidgets('Xong trả về bản nháp với RRULE đúng; Hủy trả về null', (tester) async {
    final a = await open(tester);
    await tapKey(tester, 'repeat-opt-custom');
    await tapKey(tester, 'repeat-end-count');
    await tapKey(tester, 'repeat-done');
    expect(a.closed, isTrue);
    expect(a.result!.toRrule(), 'FREQ=WEEKLY;INTERVAL=2;COUNT=10;BYDAY=MO,WE');

    final b = await open(tester);
    await tapKey(tester, 'repeat-opt-daily');
    await tapKey(tester, 'repeat-cancel');
    expect(b.closed, isTrue);
    expect(b.result, isNull);
  });

  testWidgets('mở lại từ luật đã lưu hiện đúng lựa chọn (tùy chỉnh, kết thúc theo ngày)', (tester) async {
    await open(tester, initial: RepeatDraft.fromRule('FREQ=WEEKLY;INTERVAL=3;UNTIL=20261231;BYDAY=TU', _mon));
    expect(find.byKey(const Key('repeat-custom-panel')), findsOneWidget);
    expect(sentence(tester), 'Mỗi 3 tuần vào Thứ Ba, đến 31/12');
  });

  testWidgets('luật gốc chưa hiểu: giữ nguyên khi bấm Xong mà không chỉnh', (tester) async {
    final h = await open(tester, initial: RepeatDraft.fromRule('FREQ=YEARLY', _mon));
    expect(sentence(tester), 'Lặp theo luật tùy chỉnh');
    await tapKey(tester, 'repeat-done');
    expect(h.result!.toRrule(), 'FREQ=YEARLY');
  });

  testWidgets('chỉ xem: khóa mọi lựa chọn, chỉ có nút Đóng, không đổi được', (tester) async {
    final h = await open(tester, canEdit: false, initial: RepeatDraft.none(_mon).withOption(RepeatOption.daily));
    expect(find.byKey(const Key('repeat-done')), findsNothing);
    expect(find.byKey(const Key('repeat-close')), findsOneWidget);
    await tester.tap(find.byKey(const Key('repeat-opt-weekly')));
    await tester.pumpAndSettle();
    expect(sentence(tester), 'Mỗi ngày');
    await tapKey(tester, 'repeat-close');
    expect(h.result, isNull);
  });

  testWidgets('vùng chạm các nút điều khiển ≥ 44dp', (tester) async {
    await open(tester);
    await tapKey(tester, 'repeat-opt-custom');
    await tapKey(tester, 'repeat-end-count');
    for (final k in ['repeat-opt-none', 'repeat-opt-custom', 'repeat-interval-minus', 'repeat-interval-plus', 'repeat-day-1', 'repeat-unit-daily', 'repeat-end-never', 'repeat-end-count', 'repeat-count-minus', 'repeat-count-plus', 'repeat-done', 'repeat-cancel']) {
      final s = tester.getSize(find.byKey(Key(k)));
      expect(s.height, greaterThanOrEqualTo(44), reason: '$k cao ${s.height}');
      expect(s.width, greaterThanOrEqualTo(44), reason: '$k rộng ${s.width}');
    }
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('chữ 200% không tràn ($mode)', (tester) async {
      await open(tester, dark: dark, scale: 2);
      await tapKey(tester, 'repeat-opt-custom');
      await tapKey(tester, 'repeat-end-count');
      expect(tester.takeException(), isNull);
    });
    testWidgets('golden mặc định $mode', (tester) async {
      await open(tester, dark: dark);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/repeat_default_$mode.png'));
    });
    testWidgets('golden tùy chỉnh + kết thúc theo số lần $mode', (tester) async {
      await open(tester, dark: dark);
      await tapKey(tester, 'repeat-opt-custom');
      await tapKey(tester, 'repeat-end-count');
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/repeat_custom_$mode.png'));
    });
  }
}
