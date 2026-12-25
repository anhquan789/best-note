import 'dart:async';

import 'package:best_note/data/providers/silent_reload.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q244: bộ đọc lại lặng lẽ không đè lên thao tác ghi đang chạy, bỏ qua lỗi đọc, gộp các yêu cầu dồn dập.
void main() {
  test('đọc xong thì áp dụng; lỗi đọc thì giữ nguyên dữ liệu đang hiện', () async {
    final applied = <int>[];
    var fail = true;
    final r = SilentReload<int>(load: () async => fail ? throw StateError('x') : 7, apply: applied.add);
    await r.request();
    expect(applied, isEmpty);
    fail = false;
    await r.request();
    expect(applied, [7]);
  });

  test('đang có thao tác ghi: chỉ nhớ, đọc lại một lần ngay sau khi thao tác xong', () async {
    var loads = 0;
    final applied = <int>[];
    final r = SilentReload<int>(load: () async => ++loads, apply: applied.add);
    final gate = Completer<void>();
    final op = r.track(() => gate.future);
    await r.request();
    await r.request();
    expect(loads, 0);
    gate.complete();
    await op;
    await Future<void>.delayed(Duration.zero);
    expect(applied, [1]);
  });

  test('thao tác chen vào lúc đang đọc: bỏ kết quả cũ, đọc lại sau khi xong', () async {
    var loads = 0;
    final applied = <int>[];
    final gate = Completer<void>();
    final r = SilentReload<int>(
        load: () async {
          final n = ++loads;
          if (n == 1) await gate.future;
          return n;
        },
        apply: applied.add);
    final first = r.request();
    final op = r.track(() async {});
    gate.complete();
    await first;
    await op;
    await Future<void>.delayed(Duration.zero);
    expect(applied, [2], reason: 'kết quả đọc lúc đang ghi bị bỏ');
  });

  test('yêu cầu đến khi đang đọc thì đọc thêm một vòng; sau dispose không làm gì', () async {
    var loads = 0;
    final applied = <int>[];
    final gate = Completer<void>();
    final r = SilentReload<int>(
        load: () async {
          final n = ++loads;
          if (n == 1) await gate.future;
          return n;
        },
        apply: applied.add);
    final first = r.request();
    await r.request();
    gate.complete();
    await first;
    expect(applied, [1, 2]);
    r.dispose();
    await r.request();
    expect(loads, 2);
  });

  test('đọc lại chạy ở zone tạo ra nó, dù yêu cầu đến từ zone gốc (số ghi được tăng ngoài giao dịch Drift)', () async {
    final zones = <Zone>[];
    final mine = Zone.current.fork();
    final r = mine.run(() => SilentReload<int>(load: () async {
          zones.add(Zone.current);
          return 1;
        }, apply: (_) => zones.add(Zone.current)));
    await Zone.root.run(r.request);
    expect(zones, [mine, mine]);
  });
}
