import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/calendar/time_steps.dart';
import 'package:best_note/features/calendar/time_sheet.dart';
import 'package:best_note/l10n/app_localizations.dart';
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
  bool dark = false,
}) async {
  result = null;
  closed = false;
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    key: UniqueKey(),
    theme: buildTheme(dark ? Brightness.dark : Brightness.light),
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

  group('giờ mơ hồ khi đồng hồ lùi (resolveWall)', () {
    final ny = DateTime(2026, 11, 1); // New York lùi 02:00 → 01:00: 01:30 xảy ra hai lần
    bool live(WidgetTester t, Finder f) => find.ancestor(of: f, matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.liveRegion == true)).evaluate().isNotEmpty;

    testWidgets('chọn 01:30 ngày lùi giờ: báo giờ xảy ra hai lần và nêu lần được lưu (liveRegion); giờ trả về không đổi', (tester) async {
      await open(tester, range: const DayRange(30, 90), day: ny, zone: 'America/New_York');
      await tapKey(tester, 'hour-01');
      await tapKey(tester, 'min-30');
      final note = find.textContaining('01:30 xảy ra hai lần');
      expect(note, findsOneWidget);
      expect(find.textContaining('sẽ lưu theo lần đầu (UTC−4)'), findsOneWidget, reason: 'lần đầu là giờ mùa hè UTC−4 (resolveWall chọn lần sớm hơn)');
      expect(live(tester, note), isTrue);
      expect(find.textContaining('không có vào ngày này'), findsNothing);
      await tapKey(tester, 'time-done');
      expect(result, const DayRange(90, 150), reason: 'chỉ thêm thông báo, không đổi giờ được trả về');
      await unmount(tester);
    });

    testWidgets('ngày thường, ngày khác của cùng múi giờ và múi giờ không có giờ mùa hè: không có thông báo', (tester) async {
      for (final (day, zone) in [(DateTime(2026, 11, 2), 'America/New_York'), (DateTime(2026, 11, 1), 'Asia/Ho_Chi_Minh')]) {
        await open(tester, range: const DayRange(30, 90), day: day, zone: zone);
        await tapKey(tester, 'hour-01');
        await tapKey(tester, 'min-30');
        expect(find.textContaining('xảy ra hai lần'), findsNothing, reason: '$day $zone');
        await unmount(tester);
      }
    });

    testWidgets('01:00 và 01:45 cùng ngày lùi giờ cũng mơ hồ, 02:00 thì không; chọn giờ kết thúc cũng được báo', (tester) async {
      await open(tester, range: const DayRange(0, 30), day: ny, zone: 'America/New_York', editEnd: true);
      await tapKey(tester, 'hour-01');
      await tapKey(tester, 'min-45');
      expect(find.textContaining('01:45 xảy ra hai lần'), findsOneWidget);
      await tapKey(tester, 'hour-02');
      await tapKey(tester, 'min-00');
      expect(find.textContaining('xảy ra hai lần'), findsNothing);
      await unmount(tester);
    });

    testWidgets('ngày nhảy giờ mùa xuân vẫn chỉ báo giờ nhảy, không báo mơ hồ', (tester) async {
      await open(tester, range: const DayRange(105, 165), day: DateTime(2026, 3, 8), zone: 'America/New_York');
      await tapKey(tester, 'hour-02');
      await tapKey(tester, 'min-30');
      expect(find.textContaining('không có vào ngày này'), findsOneWidget);
      expect(find.textContaining('xảy ra hai lần'), findsNothing);
      await unmount(tester);
    });

    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('thông báo giờ mơ hồ không tràn (dark=$dark, chữ x$scale)', (tester) async {
          await open(tester, range: const DayRange(30, 90), day: ny, zone: 'America/New_York', dark: dark, scale: scale);
          await tapKey(tester, 'hour-01');
          await tapKey(tester, 'min-30');
          expect(find.textContaining('xảy ra hai lần'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await unmount(tester);
        });
      }
    }

    test('chuỗi mới có đủ vi/en/ja và giữ tham số', () async {
      for (final code in ['vi', 'en', 'ja']) {
        final l = await AppLocalizations.delegate.load(Locale(code));
        expect(l.timeSheetAmbiguous('01:30', 'UTC−4'), allOf(contains('01:30'), contains('UTC−4')), reason: code);
      }
      expect((await AppLocalizations.delegate.load(const Locale('en'))).timeSheetAmbiguous('01:30', 'UTC−4'), '01:30 happens twice on this day (clocks go back), so the first one (UTC−4) will be saved.');
    });
  });
}
