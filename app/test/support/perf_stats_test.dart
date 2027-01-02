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
  test('lần nhanh nhất: của danh sách và của nhiều lượt đo; không đổi danh sách gốc, từ chối danh sách rỗng', () async {
    final v = [5, 2, 9];
    expect(fastest(v), 2);
    expect(v, [5, 2, 9]);
    expect(() => fastest(const []), throwsArgumentError);
    var run = 0;
    expect(await fastestOf(3, () async => Duration(milliseconds: [30, 10, 20][run++])), const Duration(milliseconds: 10));
    expect(run, 3);
  });
}
