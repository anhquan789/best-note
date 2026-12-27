import 'package:flutter_test/flutter_test.dart';

import 'wait_until.dart';

void main() {
  test('đợi tới khi điều kiện đúng rồi trả về ngay (không chờ hết trần)', () async {
    var n = 0;
    final sw = Stopwatch()..start();
    await waitUntil(() => ++n >= 3, timeout: const Duration(seconds: 5));
    expect(n, 3);
    expect(sw.elapsed, lessThan(const Duration(seconds: 2)));
  });

  test('điều kiện đúng ngay thì không chờ', () async {
    var calls = 0;
    await waitUntil(() {
      calls++;
      return true;
    });
    expect(calls, 1);
  });

  test('hết trần mà điều kiện chưa đúng: trả về bình thường để expect sau đó báo lỗi (không ném lỗi riêng)', () async {
    final sw = Stopwatch()..start();
    await waitUntil(() => false, timeout: const Duration(milliseconds: 60));
    expect(sw.elapsed, greaterThanOrEqualTo(const Duration(milliseconds: 55)));
  });

  test('điều kiện bất đồng bộ và điều kiện ném lỗi (chưa sẵn sàng) đều được chấp nhận', () async {
    var n = 0;
    await waitUntil(() async {
      n++;
      if (n < 3) throw StateError('chưa sẵn sàng');
      return true;
    });
    expect(n, 3);
  });

  test('settleFor giữ nguyên khoảng chờ cho test khẳng định "không có gì xảy ra"', () async {
    final sw = Stopwatch()..start();
    await settleFor(const Duration(milliseconds: 50));
    expect(sw.elapsed, greaterThanOrEqualTo(const Duration(milliseconds: 45)));
  });
}
