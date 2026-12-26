import 'package:flutter_test/flutter_test.dart';

import 'perf_stats.dart';

void main() {
  test('trung vị: số lẻ phần tử lấy phần tử giữa, một lần chậm bất thường không kéo lệch', () {
    expect(median([5, 1, 3]), 3);
    expect(median([100, 102, 101, 99, 5000]), 101);
  });
  test('trung vị: số chẵn phần tử lấy phần tử trên giữa (không che một nửa số lần chậm)', () {
    expect(median([1, 2, 3, 4]), 3);
  });
  test('trung vị không đổi danh sách gốc và từ chối danh sách rỗng', () {
    final v = [3, 1, 2];
    median(v);
    expect(v, [3, 1, 2]);
    expect(() => median(const []), throwsArgumentError);
  });
}
