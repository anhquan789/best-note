// Hội tụ của phương án 3 (OT tối giản), cùng bộ thao tác ngẫu nhiên và seed như converge.dart.
import 'dart:convert';
import 'dart:math';

import 'package:r4_spike/ot.dart';
import 'package:r4_spike/random_ops.dart';

/// Đổi thao tác ngẫu nhiên (theo chỉ số khối) sang thao tác OT (theo id khối).
List<Op> toOt(Map<String, Object?> op, Doc doc) {
  final at = op['at'] as int? ?? 0, b = op['b'] as int?;
  return switch (op['t']) {
    'addBlock' => [
      Op(K.ins, blocksKey, pos: min(at, doc.ids.length), s: op['id']! as String),
      Op(K.ins, op['id']! as String, pos: 0, s: op['text']! as String),
    ],
    'delBlock' => [Op(K.del, blocksKey, pos: at, n: 1)],
    'ins' => [Op(K.ins, doc.ids[b!], pos: at, s: op['s']! as String)],
    'del' => [Op(K.del, doc.ids[b!], pos: at, n: op['n']! as int)],
    'fmt' => [Op(K.fmt, doc.ids[b!], pos: at, n: op['n']! as int)],
    _ => [Op(K.done, doc.ids[b!], value: op['v']! as bool)],
  };
}

String? runCase(int seed, {required bool online}) {
  final rng = Random(seed);
  final server = Server();
  final c = [Client(0, server), Client(1, server)];
  var ids = 0;
  for (var i = 0; i < 3; i++) {
    c[0].local([Op(K.ins, blocksKey, pos: i, s: 'base$i'), Op(K.ins, 'base$i', s: 'Đoạn gốc $i 😀')]);
  }
  c[0].push();
  while (c[1].pullOne()) {}
  for (var round = 0; round < 4; round++) {
    for (var k = 0; k < 25; k++) {
      final who = rng.nextInt(2);
      c[who].local(toOt(randomOp(rng, c[who].doc.canon(), () => 's$seed-$who-${ids++}'), c[who].doc));
      if (!online) continue;
      final other = rng.nextInt(2);
      if (rng.nextInt(3) == 0) {
        c[other].push();
      } else if (rng.nextBool()) {
        c[other].pullOne();
      }
    }
    for (var i = 0; i < 2; i++) {
      c[0].push();
      c[1].push();
    }
    final a = jsonEncode(c[0].doc.canon()), b = jsonEncode(c[1].doc.canon());
    if (a != b) return 'vòng $round lệch\n  A=$a\n  B=$b';
  }
  return null;
}

void main(List<String> args) {
  final cases = args.isEmpty ? 200 : int.parse(args.first);
  for (final online in [true, false]) {
    var fails = 0;
    String? first;
    final sw = Stopwatch()..start();
    for (var seed = 1; seed <= cases; seed++) {
      String? err;
      try {
        err = runCase(seed, online: online);
      } catch (e, st) {
        err = 'ngoại lệ $e\n${'$st'.split('\n').take(5).join('\n')}';
      }
      if (err != null) {
        fails++;
        first ??= 'seed $seed: $err';
      }
    }
    print('ot-ot ${online ? 'trực-tuyến' : 'ngoại-tuyến'}: ${cases - fails}/$cases hội tụ (${sw.elapsed.inSeconds}s)');
    if (first != null) print('  lỗi đầu tiên: ${first.length > 900 ? first.substring(0, 900) : first}');
  }
}
