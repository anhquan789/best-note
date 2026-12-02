import 'package:best_note/core/utils/swipe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('vuốt trái đủ xa và đủ ngang → +1; vuốt phải → -1', () {
    expect(swipeStep(-120, 5), 1);
    expect(swipeStep(120, -5), -1);
    expect(swipeStep(-51, 0), 1);
    expect(swipeStep(51, 0), -1);
  });

  test('ngưỡng khoảng cách: đúng 50 là hợp lệ, 49 thì không', () {
    expect(swipeStep(-50, 0), 1);
    expect(swipeStep(50, 0), -1);
    expect(swipeStep(-49.9, 0), 0);
    expect(swipeStep(49.9, 0), 0);
  });

  test('nghiêng ngang rõ: |dx| phải lớn hơn 1,5 lần |dy|; đúng bằng thì không', () {
    expect(swipeStep(-90, 59), 1);
    expect(swipeStep(-90, 60), 0, reason: 'đúng 1,5 lần: chưa đủ rõ');
    expect(swipeStep(-90, 80), 0);
    expect(swipeStep(80, 70), 0);
  });

  test('vuốt dọc hoặc không di chuyển → 0', () {
    expect(swipeStep(0, 200), 0);
    expect(swipeStep(5, -300), 0);
    expect(swipeStep(0, 0), 0);
  });

  test('tham số tùy chỉnh', () {
    expect(swipeStep(-30, 0, minDistance: 20), 1);
    expect(swipeStep(-100, 70, ratio: 1), 1);
    expect(swipeStep(-100, 70, ratio: 2), 0);
  });
}
