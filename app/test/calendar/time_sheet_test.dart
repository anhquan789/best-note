import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/calendar/time_steps.dart';
import 'package:best_note/features/calendar/time_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

DayRange? result;
var closed = false;

/// SCR-CAL-TIME: bảng chọn giờ bước 15 phút (giờ + phút), Bắt đầu/Kết thúc, độ dài nhanh, khoảng nhảy giờ mùa hè.
Future<void> open(
  WidgetTester tester, {
  DayRange range = const DayRange(540, 600),
  bool editEnd = false,
  bool canEdit = true,
  DateTime? day,
  String zone = 'Asia/Ho_Chi_Minh',
  double scale = 1,
  bool reduceMotion = false,
}) async {
  result = null;
  closed = false;
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    key: UniqueKey(),
    theme: buildTheme(Brightness.light),
    builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: reduceMotion), child: c!),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async {
              result = await showTimeSheet(context, range: range, editEnd: editEnd, canEdit: canEdit, day: day ?? DateTime(2026, 12, 4), zone: zone);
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

  testWidgets('hiện tiêu đề, bước 15 phút, hai giờ bắt đầu/kết thúc và tóm tắt độ dài', (tester) async {
    await open(tester);
    expect(find.text('Chọn giờ'), findsOneWidget);
    expect(find.text('Bước 15 phút'), findsOneWidget);
    expect(find.byKey(const Key('time-which-start')), findsOneWidget);
    expect(find.text('09:00'), findsWidgets);
    expect(find.text('10:00'), findsWidgets);
    expect(find.text('Từ 09:00 đến 10:00 · 1 giờ'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('chỉ có bốn mốc phút 00/15/30/45', (tester) async {
    await open(tester);
    for (final m in ['00', '15', '30', '45']) {
      expect(find.byKey(Key('min-$m')), findsOneWidget, reason: m);
    }
    expect(find.byKey(const Key('min-10')), findsNothing);
    await unmount(tester);
  });

  testWidgets('chọn giờ và phút bắt đầu: giữ độ dài, bấm Xong trả về khoảng mới', (tester) async {
    await open(tester);
    await tapKey(tester, 'hour-11');
    await tapKey(tester, 'min-30');
    expect(find.text('Từ 11:30 đến 12:30 · 1 giờ'), findsOneWidget);
    await tapKey(tester, 'time-done');
    expect(closed, isTrue);
    expect(result, const DayRange(690, 750));
    await unmount(tester);
  });

  testWidgets('Hủy trả về null', (tester) async {
    await open(tester);
    await tapKey(tester, 'hour-11');
    await tapKey(tester, 'time-cancel');
    expect(closed, isTrue);
    expect(result, isNull);
    await unmount(tester);
  });

  testWidgets('chuyển sang Kết thúc rồi chọn giờ kết thúc', (tester) async {
    await open(tester);
    await tapKey(tester, 'time-which-end');
    await tapKey(tester, 'hour-12');
    expect(find.text('Từ 09:00 đến 12:00 · 3 giờ'), findsOneWidget);
    await tapKey(tester, 'time-done');
    expect(result, const DayRange(540, 720));
    await unmount(tester);
  });

  testWidgets('mở thẳng ở tab Kết thúc khi editEnd; độ dài nhanh đặt giờ kết thúc = bắt đầu + độ dài', (tester) async {
    await open(tester, editEnd: true);
    await tapKey(tester, 'dur-90');
    expect(find.text('Từ 09:00 đến 10:30 · 1 giờ 30 phút'), findsOneWidget);
    await tapKey(tester, 'time-done');
    expect(result, const DayRange(540, 630));
    await unmount(tester);
  });

  testWidgets('giờ kết thúc trước giờ bắt đầu: báo lỗi và khóa nút Xong', (tester) async {
    await open(tester, editEnd: true);
    await tapKey(tester, 'hour-08');
    expect(find.text('Giờ kết thúc phải sau giờ bắt đầu.'), findsOneWidget);
    await tapKey(tester, 'time-done');
    expect(closed, isFalse);
    await unmount(tester);
  });

  testWidgets('giờ rơi vào khoảng nhảy giờ mùa hè: báo sẽ lưu thành giờ sau khoảng nhảy', (tester) async {
    await open(tester, range: const DayRange(105, 165), day: DateTime(2026, 3, 8), zone: 'America/New_York');
    await tapKey(tester, 'hour-02');
    await tapKey(tester, 'min-30');
    expect(find.textContaining('02:30 không có vào ngày này'), findsOneWidget);
    expect(find.textContaining('sẽ lưu thành 03:00'), findsOneWidget, reason: 'snapOutOfGap đẩy tới ngay sau khoảng nhảy (không phải +1 giờ)');
    final note = find.textContaining('02:30 không có vào ngày này');
    expect(find.ancestor(of: note, matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.liveRegion == true)), findsOneWidget, reason: 'thông báo phải là liveRegion');
    await tapKey(tester, 'time-done');
    expect(result, const DayRange(180, 210), reason: 'Xong trả về giờ đã đẩy ra khỏi khoảng nhảy: bắt đầu 02:30 → 03:00, kết thúc 03:30 giữ nguyên');
    await unmount(tester);
  });

  testWidgets('ngày thường không có cảnh báo giờ mùa hè', (tester) async {
    await open(tester, range: const DayRange(105, 165), day: DateTime(2026, 3, 9), zone: 'America/New_York');
    await tapKey(tester, 'hour-02');
    await tapKey(tester, 'min-30');
    expect(find.textContaining('không có vào ngày này'), findsNothing);
    await unmount(tester);
  });

  testWidgets('chỉ xem: không đổi được giờ, chỉ có nút Đóng', (tester) async {
    await open(tester, canEdit: false);
    await tapKey(tester, 'hour-11');
    expect(find.text('Từ 09:00 đến 10:00 · 1 giờ'), findsOneWidget);
    expect(find.byKey(const Key('time-done')), findsNothing);
    await tapKey(tester, 'time-close');
    expect(result, isNull);
    await unmount(tester);
  });

  testWidgets('giảm chuyển động: chọn giờ không ném lỗi (cuộn nhảy thẳng)', (tester) async {
    await open(tester, reduceMotion: true);
    await tapKey(tester, 'hour-12');
    await tapKey(tester, 'min-45');
    expect(tester.takeException(), isNull);
    expect(find.text('Từ 12:45 đến 13:45 · 1 giờ'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ở 200% không tràn', (tester) async {
    await open(tester, scale: 2, editEnd: true);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
