import 'package:flutter_test/flutter_test.dart';

/// Chờ việc chạy nền (hẹn giờ lồng nhau, đĩa thật) mà không đánh cược vào tốc độ máy (Q337).
///
/// Luôn chờ đủ [atLeast] (như chỗ chờ cứng cũ, nên khẳng định "không có gì xảy ra" không yếu đi), rồi nếu [done] chưa đúng thì chờ tiếp tới khi
/// đúng, tối đa [limit]. Không ném: `expect` phía sau vẫn là phép kiểm.
Future<void> settleUntil(bool Function() done, {required Duration atLeast, Duration limit = const Duration(seconds: 10)}) async {
  await Future<void>.delayed(atLeast);
  final clock = Stopwatch()..start();
  while (!done() && clock.elapsed < limit) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

/// Như [settleUntil] cho test giao diện: xen kẽ chờ thật (ngoài đồng hồ giả) và dựng khung. Chạy ít nhất [rounds] vòng như cũ.
Future<void> pumpUntil(WidgetTester tester, Future<bool> Function() done, {required int rounds, required Duration real, required Duration frame, int maxRounds = 200}) async {
  for (var i = 0; i < maxRounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(real));
    await tester.pump(frame);
    if (i + 1 >= rounds && (await tester.runAsync(done) ?? false)) return;
  }
}
