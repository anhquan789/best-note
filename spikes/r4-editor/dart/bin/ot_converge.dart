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

String? runCase(int seed, {required bool online, required int clients}) {
  final rng = Random(seed);
  final server = Server();
  final c = [for (var i = 0; i < clients; i++) Client(i, server)];
  var ids = 0;
  for (var i = 0; i < 3; i++) {
    c[0].local([Op(K.ins, blocksKey, pos: i, s: 'base$i'), Op(K.ins, 'base$i', s: 'Đoạn gốc $i 😀')]);
  }
  c[0].push();
  for (final other in c.skip(1)) {
    while (other.pullOne()) {}
  }
  for (var round = 0; round < 4; round++) {
    for (var k = 0; k < 25; k++) {
      final who = rng.nextInt(clients);
      c[who].local(toOt(randomOp(rng, c[who].doc.canon(), () => 's$seed-$who-${ids++}'), c[who].doc));
      if (!online) continue;
      final other = rng.nextInt(clients);
      if (rng.nextInt(3) == 0) {
        c[other].push();
      } else if (rng.nextBool()) {
        c[other].pullOne();
      }
    }
    // Hai lượt: lượt một đẩy hết (thứ tự ngẫu nhiên), lượt hai để mọi máy kéo cho đủ.
    for (var i = 0; i < 2; i++) {
      for (final x in [...c]..shuffle(rng)) {
        x.push();
        while (x.pullOne()) {}
      }
    }
    final states = [for (final x in c) jsonEncode(x.doc.canon())];
    for (var i = 1; i < states.length; i++) {
      if (states[i] != states[0]) return 'vòng $round lệch\n  máy 0=${states[0]}\n  máy $i=${states[i]}';
    }
  }
  return null;
}

void main(List<String> args) {
  final cases = args.isEmpty ? 200 : int.parse(args.first);
  for (final (clients, online) in [(2, true), (2, false), (3, true), (3, false), (5, true), (5, false)]) {
    var fails = 0;
    String? first;
    final sw = Stopwatch()..start();
    for (var seed = 1; seed <= cases; seed++) {
      String? err;
      try {
        err = runCase(seed, online: online, clients: clients);
      } catch (e, st) {
        err = 'ngoại lệ $e\n${'$st'.split('\n').take(5).join('\n')}';
      }
      if (err != null) {
        fails++;
        first ??= 'seed $seed: $err';
      }
    }
    print('ot $clients máy ${online ? 'trực-tuyến' : 'ngoại-tuyến'}: ${cases - fails}/$cases hội tụ (${sw.elapsed.inSeconds}s)');
    if (first != null) print('  lỗi đầu tiên: ${first.length > 900 ? first.substring(0, 900) : first}');
  }
}
