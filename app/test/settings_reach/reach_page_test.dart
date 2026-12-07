import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/settings/personalize_prefs.dart';
import 'package:best_note/data/settings/reach.dart';
import 'package:best_note/features/settings/reach_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

/// Chạm vào khung điện thoại tại toạ độ dp tham chiếu (393×852).
Future<void> tapDp(WidgetTester tester, double x, double y) async {
  final box = tester.getRect(find.byKey(const Key('reach-canvas')));
  await tester.tapAt(Offset(box.left + x / refW * box.width, box.top + y / refH * box.height));
  await tester.pump();
}

Future<void> tapThree(WidgetTester tester) async {
  await tapDp(tester, 300, 300);
  await tapDp(tester, 250, 200);
  await tapDp(tester, 330, 450);
}

/// SCR-SET-REACH
void main() {
  setUpAll(loadTestFonts);

  testWidgets('lúc đầu: chọn tay, chưa có điểm, nhắc chạm ít nhất 3 điểm, nút lưu tắt', (tester) async {
    await openPage(tester, const ReachPage());
    expect(find.byKey(const Key('reach-hint')), findsOneWidget);
    expect(tester.widget<PillButton>(find.byKey(const Key('reach-save'))).onTap, isNull);
    expect(find.byKey(const Key('reach-result')), findsNothing);
  });

  testWidgets('chạm đủ 3 điểm: có kết quả và gợi ý; nút lưu bật', (tester) async {
    await openPage(tester, const ReachPage());
    await tapThree(tester);
    expect(find.byKey(const Key('reach-result')), findsOneWidget);
    expect(tester.widget<PillButton>(find.byKey(const Key('reach-save'))).onTap, isNotNull);
  });

  testWidgets('tối đa 5 điểm; bỏ chạm cuối và làm lại hoạt động', (tester) async {
    await openPage(tester, const ReachPage());
    for (var i = 0; i < 7; i++) {
      await tapDp(tester, 100.0 + 30 * i, 300);
    }
    expect(find.text('5/$maxTaps'), findsOneWidget);
    await tapKey(tester, 'reach-undo');
    expect(find.text('4/$maxTaps'), findsOneWidget);
    await tapKey(tester, 'reach-redo');
    expect(find.text('0/$maxTaps'), findsOneWidget);
  });

  testWidgets('lưu kết quả: ghi vào cài đặt máy này, trong biên', (tester) async {
    final c = await openPage(tester, const ReachPage());
    await tapThree(tester);
    await tapKey(tester, 'reach-save');
    final r = readReach(c.read(scopedSettingsProvider));
    expect(r.measured, isTrue);
    expect(r.thumbDp, inInclusiveRange(minThumb, maxThumb));
  });

  testWidgets('cỡ tay trung bình: có kết quả mà không cần chạm, lưu được', (tester) async {
    final c = await openPage(tester, const ReachPage());
    await tapKey(tester, 'reach-sample');
    expect(find.byKey(const Key('reach-result')), findsOneWidget);
    await tapKey(tester, 'reach-save');
    expect(readReach(c.read(scopedSettingsProvider)).measured, isTrue);
  });

  testWidgets('đổi tay: đo lại từ đầu, xóa kết quả đã lưu và lưu tay mới', (tester) async {
    final c = await openPage(tester, const ReachPage());
    await tapThree(tester);
    await tapKey(tester, 'reach-save');
    await tapKey(tester, 'reach-hand-L');
    expect(readReach(c.read(scopedSettingsProvider)).measured, isFalse);
    expect(c.read(personalizeProvider).leftHand, isTrue);
    expect(find.text('0/$maxTaps'), findsOneWidget);
  });

  testWidgets('áp dụng tất cả gợi ý bật chế độ một tay', (tester) async {
    final c = await openPage(tester, const ReachPage());
    await tapDp(tester, 200, 700);
    await tapDp(tester, 220, 690);
    await tapDp(tester, 180, 720);
    await tapKey(tester, 'reach-apply-all');
    expect(readReach(c.read(scopedSettingsProvider)).oneHand, isTrue);
  });

  testWidgets('có đường thoát về mặc định: xóa kết quả và chế độ một tay', (tester) async {
    final c = await openPage(tester, const ReachPage());
    await tapThree(tester);
    await tapKey(tester, 'reach-save');
    c.read(scopedSettingsProvider.notifier).setOneHand(true);
    await tester.pump();
    await tapKey(tester, 'reach-reset');
    final r = readReach(c.read(scopedSettingsProvider));
    expect((r.measured, r.oneHand), (false, false));
  });

  testWidgets('dùng được ngoại tuyến (mọi thứ chỉ ở máy này) và không tràn ở 200% tối', (tester) async {
    await openPage(tester, const ReachPage(), offline: true, scale: 2, b: Brightness.dark);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('reach-canvas')), findsOneWidget);
  });
}
