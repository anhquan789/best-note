import 'dart:ui' show Tristate;

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/calendar/calendar_l10n.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/features/calendar/color_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

int? result;
var closed = false;

/// SCR-CAL-COLOR: tám màu, mỗi màu có tên và hình riêng; xem trước; chỉ xem thì khóa.
Future<void> open(WidgetTester tester, {int current = 1, bool canEdit = true, double scale = 1}) async {
  result = null;
  closed = false;
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    key: UniqueKey(),
    theme: buildTheme(Brightness.light),
    builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async {
              result = await showColorSheet(context, current: current, canEdit: canEdit, title: 'Họp kế hoạch quý 4', rangeText: '09:00 – 10:00');
              closed = true;
            },
            child: const Text('mở'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('mở'));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);

  test('tám màu có tám hình khác nhau (không chỉ dựa vào màu)', () {
    expect(calendarColorGlyphs.toSet().length, 8);
    expect(calendarColorGlyphs.length, lookupAppLocalizations(const Locale('vi')).calColorNames.length);
  });

  testWidgets('hiện tiêu đề, đủ tám màu kèm tên và hình, xem trước', (tester) async {
    await open(tester);
    expect(find.text('Màu sự kiện'), findsOneWidget);
    for (var i = 0; i < 8; i++) {
      expect(find.byKey(Key('color-$i')), findsOneWidget, reason: '$i');
      expect(find.text(lookupAppLocalizations(const Locale('vi')).calColorNames[i]), findsWidgets);
      expect(find.text(calendarColorGlyphs[i]), findsOneWidget);
    }
    expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
    expect(find.text('09:00 – 10:00 · Xanh dương'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('màu đang dùng được đánh dấu chọn (ngữ nghĩa selected)', (tester) async {
    final h = tester.ensureSemantics();
    await open(tester, current: 4);
    expect(tester.getSemantics(find.byKey(const Key('color-4'))).flagsCollection.isSelected, Tristate.isTrue);
    expect(tester.getSemantics(find.byKey(const Key('color-0'))).flagsCollection.isSelected, isNot(Tristate.isTrue));
    h.dispose();
    await unmount(tester);
  });

  testWidgets('chọn màu Cam rồi Xong: xem trước đổi, trả về chỉ số 4', (tester) async {
    await open(tester);
    await tapKey(tester, 'color-4');
    expect(find.text('09:00 – 10:00 · Cam'), findsOneWidget);
    await tapKey(tester, 'color-done');
    expect(closed, isTrue);
    expect(result, 4);
    await unmount(tester);
  });

  testWidgets('Hủy trả về null dù đã chọn màu khác', (tester) async {
    await open(tester);
    await tapKey(tester, 'color-2');
    await tapKey(tester, 'color-cancel');
    expect(result, isNull);
    expect(closed, isTrue);
    await unmount(tester);
  });

  testWidgets('chỉ xem: thấy màu nhưng không đổi được; chỉ có nút Đóng', (tester) async {
    await open(tester, canEdit: false);
    expect(find.text('Bạn thấy màu nhưng không đổi được.'), findsOneWidget);
    await tapKey(tester, 'color-4');
    expect(find.text('09:00 – 10:00 · Xanh dương'), findsOneWidget);
    expect(find.byKey(const Key('color-done')), findsNothing);
    await tapKey(tester, 'color-close');
    expect(result, isNull);
    expect(closed, isTrue);
    await unmount(tester);
  });

  testWidgets('ở 200% không tràn', (tester) async {
    await open(tester, scale: 2);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
