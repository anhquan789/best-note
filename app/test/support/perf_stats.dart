/// Q106: thống kê dùng chung cho các test đo thời gian (`test/perf/`): lấy trung vị của N lần thay vì một lần để một lần chậm
/// bất thường (GC, máy CI bận, lần chạy đầu nạp phông/SQLite) không làm test đỏ. Ngân sách sản phẩm KHÔNG đổi.
library;

/// Trung vị (với số phần tử chẵn lấy phần tử trên giữa, nghiêng về phía số lớn hơn để không che một nửa số lần chậm).
int median(List<int> v) {
  if (v.isEmpty) throw ArgumentError('không có số đo nào');
  return (List.of(v)..sort())[v.length ~/ 2];
}

/// Số đo nhỏ nhất của một danh sách (Q344), cùng lý do với [fastestOf].
int fastest(List<int> v) {
  if (v.isEmpty) throw ArgumentError('không có số đo nào');
  return v.reduce((a, b) => a < b ? a : b);
}

/// Lần NHANH NHẤT trong [runs] lần đo (Q337): máy đang bận chỉ làm số đo chậm đi, không bao giờ nhanh lên, nên lần nhanh nhất gần với chi phí
/// thật của mã nhất. Mỗi lần đo phải tự dựng lại trạng thái "chưa có bộ nhớ đệm" nếu đó là thứ đang đo. Ngân sách KHÔNG đổi.
Future<Duration> fastestOf(int runs, Future<Duration> Function() measure) async {
  var best = await measure();
  for (var i = 1; i < runs; i++) {
    final next = await measure();
    if (next < best) best = next;
  }
  return best;
}

