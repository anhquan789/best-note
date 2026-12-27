import 'dart:async';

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
