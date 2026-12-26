/// Q106: thống kê dùng chung cho các test đo thời gian (`test/perf/`): lấy trung vị của N lần thay vì một lần để một lần chậm
/// bất thường (GC, máy CI bận, lần chạy đầu nạp phông/SQLite) không làm test đỏ. Ngân sách sản phẩm KHÔNG đổi.
library;

/// Trung vị (với số phần tử chẵn lấy phần tử trên giữa, nghiêng về phía số lớn hơn để không che một nửa số lần chậm).
int median(List<int> v) {
  if (v.isEmpty) throw ArgumentError('không có số đo nào');
  return (List.of(v)..sort())[v.length ~/ 2];
}
