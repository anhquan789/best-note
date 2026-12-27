import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// Đợi tới khi [condition] đúng (thăm dò mỗi [poll]), tối đa [timeout]. Dùng thay cho `Future.delayed(cứng)` khi test chờ một việc
/// chạy nền xong (đồng hồ, đĩa hoặc SQLite thật): máy chậm thì đợi lâu hơn, máy nhanh thì không tốn thời gian.
///
/// Hết [timeout] mà chưa đúng thì trả về bình thường (không ném lỗi): `expect` ngay sau đó báo lỗi bằng chính thông điệp của nó,
/// nên không có khẳng định nào bị nới. [condition] ném lỗi được coi là "chưa sẵn sàng".
Future<void> waitUntil(FutureOr<bool> Function() condition, {Duration timeout = const Duration(seconds: 10), Duration poll = const Duration(milliseconds: 5)}) async {
  final end = DateTime.now().add(timeout);
  while (true) {
    try {
      if (await condition()) return;
    } catch (_) {
      // chưa sẵn sàng
    }
    if (DateTime.now().isAfter(end)) return;
    await Future<void>.delayed(poll);
  }
}

/// Chờ đúng [d] thật. CHỈ cho test khẳng định "không có gì xảy ra" (không có điều kiện dương để đợi).
Future<void> settleFor(Duration d) => Future<void>.delayed(d);

/// Như [waitUntil] cho test giao diện (Q344): xen kẽ chờ thật [real] (ngoài đồng hồ giả) và dựng khung [frame]. Chạy ít nhất [rounds]
/// vòng (bằng số vòng cố định trước đây), rồi tiếp tới khi [done] đúng, tối đa [maxRounds]. Không ném: `expect` phía sau vẫn là phép kiểm.
Future<void> pumpUntil(WidgetTester tester, Future<bool> Function() done, {required int rounds, required Duration real, required Duration frame, int maxRounds = 200}) async {
  for (var i = 0; i < maxRounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(real));
    await tester.pump(frame);
    if (i + 1 >= rounds && (await tester.runAsync(done) ?? false)) return;
  }
}
