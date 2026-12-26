import 'dart:math';

/// Mảnh chữ để chèn: tiếng Việt dựng sẵn và tổ hợp (NFD), tiếng Nhật, emoji (cặp thay thế), khoảng trắng.
const pieces = ['a', 'b', ' ', 'tiếng Việt ', 'đường', 'e\u0302\u0301', 'ひら', '漢字', '😀', '👨‍👩‍👧', '\n', 'xyz'];

/// Vị trí cắt hợp lệ: không chẻ đôi cặp thay thế (trình soạn thật không làm vậy).
List<int> boundaries(String s) {
  final out = [0];
  var i = 0;
  for (final r in s.runes) {
    i += r > 0xFFFF ? 2 : 1;
    out.add(i);
  }
  return out;
}

String textOf(Object? block) => ((block! as Map)['runs'] as List).map((r) => (r as List)[0] as String).join();

/// Một thao tác ngẫu nhiên hợp lệ trên trạng thái [canon] của một máy.
Map<String, Object?> randomOp(Random rng, List<Object?> canon, String Function() newId) {
  String piece() => pieces[rng.nextInt(pieces.length)];
  if (canon.isEmpty || rng.nextInt(20) == 0) return {'t': 'addBlock', 'at': rng.nextInt(canon.length + 1), 'id': newId(), 'text': piece()};
  final b = rng.nextInt(canon.length);
  final cuts = boundaries(textOf(canon[b]));
  final roll = rng.nextInt(100);
  if (roll < 4) return {'t': 'delBlock', 'at': b};
  if (roll < 8) return {'t': 'done', 'b': b, 'v': rng.nextBool()};
  if (roll < 65 || cuts.length == 1) return {'t': 'ins', 'b': b, 'at': cuts[rng.nextInt(cuts.length)], 's': piece()};
  final i = rng.nextInt(cuts.length - 1);
  final j = i + 1 + rng.nextInt(min(8, cuts.length - 1 - i));
  return {'t': roll < 88 ? 'del' : 'fmt', 'b': b, 'at': cuts[i], 'n': cuts[j] - cuts[i]};
}
