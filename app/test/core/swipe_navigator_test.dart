import 'package:best_note/core/widgets/swipe_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<int>> pump(WidgetTester tester, {Widget? child, Duration maxDuration = const Duration(milliseconds: 500)}) async {
  final steps = <int>[];
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SwipeNavigator(
        onStep: steps.add,
        maxDuration: maxDuration,
        child: child ?? ListView(children: [for (var i = 0; i < 40; i++) SizedBox(height: 60, child: Text('Dòng $i'))]),
      ),
    ),
  ));
  return steps;
}

/// Kéo một ngón từ giữa màn hình theo (dx, dy) trong [ms] mili giây rồi nhấc.
Future<void> swipe(WidgetTester tester, double dx, double dy, {int ms = 150, Offset from = const Offset(200, 300)}) async {
  final g = await tester.startGesture(from);
  for (var i = 1; i <= 5; i++) {
    await tester.pump(Duration(milliseconds: ms ~/ 5));
    await g.moveTo(from + Offset(dx * i / 5, dy * i / 5));
  }
  await g.up();
  await tester.pump();
}

void main() {
  testWidgets('vuốt trái nhanh → +1; vuốt phải nhanh → -1', (tester) async {
    final steps = await pump(tester);
    await swipe(tester, -150, 0);
    await swipe(tester, 150, 0);
    expect(steps, [1, -1]);
  });

  testWidgets('cuộn dọc không gây bước; nội dung bên trong vẫn cuộn bình thường', (tester) async {
    final steps = await pump(tester);
    await swipe(tester, 0, -200);
    expect(steps, isEmpty);
    expect(find.text('Dòng 0'), findsNothing, reason: 'danh sách đã cuộn');
  });

  testWidgets('vuốt ngắn (<50) hoặc chéo nhiều không tính', (tester) async {
    final steps = await pump(tester);
    await swipe(tester, -40, 0);
    await swipe(tester, -100, 90);
    expect(steps, isEmpty);
  });

  testWidgets('giữ lâu rồi kéo ngang (quá thời hạn) không tính là vuốt', (tester) async {
    final steps = await pump(tester);
    await swipe(tester, -200, 0, ms: 800);
    expect(steps, isEmpty);
  });

  testWidgets('hai ngón cùng lúc không tính', (tester) async {
    final steps = await pump(tester);
    final a = await tester.startGesture(const Offset(100, 300));
    final b = await tester.startGesture(const Offset(300, 300), pointer: 2);
    await tester.pump(const Duration(milliseconds: 50));
    await a.moveTo(const Offset(-50, 300));
    await b.moveTo(const Offset(100, 300));
    await a.up();
    await b.up();
    await tester.pump();
    expect(steps, isEmpty);
  });

  testWidgets('chạm bình thường không phải vuốt; chạm vẫn đến được nút bên trong', (tester) async {
    var taps = 0;
    final steps = await pump(tester, child: Center(child: GestureDetector(onTap: () => taps++, child: const SizedBox(width: 100, height: 100, child: Text('nút')))));
    await tester.tap(find.text('nút'));
    await tester.pump();
    expect(taps, 1);
    expect(steps, isEmpty);
  });

  testWidgets('sau khi một cử chỉ bị hủy, vuốt kế tiếp vẫn nhận (không kẹt trạng thái "nhiều ngón")', (tester) async {
    final steps = await pump(tester);
    final g = await tester.startGesture(const Offset(300, 300));
    await tester.pump(const Duration(milliseconds: 50));
    await g.cancel();
    await tester.pump();
    await swipe(tester, -150, 0);
    expect(steps, [1]);
  });

  testWidgets('hủy con trỏ giữa chừng không gây bước', (tester) async {
    final steps = await pump(tester);
    final g = await tester.startGesture(const Offset(300, 300));
    await tester.pump(const Duration(milliseconds: 50));
    await g.moveTo(const Offset(100, 300));
    await g.cancel();
    await tester.pump();
    expect(steps, isEmpty);
  });
}
