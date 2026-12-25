/// Kịch bản gõ cố định (giống js/scenario.js): 2000 ký tự, mỗi ký tự một thao tác, rồi 200 lần xóa.
List<Map<String, Object?>> scenario() {
  const source = 'Hôm nay họp nhóm thiết kế, chốt màu và lịch phát hành. ';
  var seed = 7;
  int rnd(int n) {
    seed = (seed * 48271) % 2147483647;
    return seed % n;
  }

  final ops = <Map<String, Object?>>[];
  var len = 0;
  for (var i = 0; i < 2000; i++) {
    ops.add({'t': 'ins', 'b': 0, 'at': len, 's': source[i % source.length]});
    len += 1;
  }
  for (var i = 0; i < 200; i++) {
    ops.add({'t': 'del', 'b': 0, 'at': rnd(len), 'n': 1});
    len -= 1;
  }
  return ops;
}

double median(List<double> xs) => (xs..sort())[xs.length ~/ 2];
