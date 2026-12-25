import 'dart:convert';

import 'package:r4_spike/ot.dart';
import 'package:r4_spike/scenario.dart';

void main() {
  int size(Object o) => utf8.encode(jsonEncode(o)).length;
  final server = Server();
  final a = Client(1, server);
  a.local([const Op(K.ins, blocksKey, pos: 0, s: 'x'), const Op(K.ins, 'x', s: '')]);
  a.push();
  final sizes = <int>[];
  final all = <List<Op>>[];
  var localUs = 0;
  for (final m in scenario()) {
    final op = m['t'] == 'ins' ? Op(K.ins, 'x', pos: m['at']! as int, s: m['s']! as String) : Op(K.del, 'x', pos: m['at']! as int, n: 1);
    final sw = Stopwatch()..start();
    a.local([op]);
    localUs += sw.elapsedMicroseconds;
    a.push();
    all.add([op]);
    sizes.add(size([op.toJson()]));
  }
  // Máy kia phát lại nhật ký; và một máy có 100 thao tác chờ phải biến đổi qua 100 thao tác của người khác.
  final replay = <double>[];
  for (var i = 0; i < 5; i++) {
    final sw = Stopwatch()..start();
    final b = Client(2, server);
    while (b.pullOne()) {}
    replay.add(sw.elapsedMicroseconds / 1000);
  }
  final mine = [for (var i = 0; i < 100; i++) Op(K.ins, 'x', pos: i, s: 'm')];
  final theirs = [for (var i = 0; i < 100; i++) Op(K.ins, 'x', pos: i * 2, s: 't')];
  final sw = Stopwatch()..start();
  transformLists(theirs, mine, aFirst: true);
  final rebaseMs = sw.elapsedMicroseconds / 1000;
  print(jsonEncode({
    'engine': 'OT tối giản (dart JIT)', 'ops': sizes.length,
    'bytesPerKey': double.parse((sizes.fold(0, (s, x) => s + x) / sizes.length).toStringAsFixed(1)),
    'batch10Bytes': size([for (final o in all.sublist(all.length - 10)) o.single.toJson()]),
    'stateBytes': size(a.doc.canon()),
    'localUsPerOp': double.parse((localUs / sizes.length).toStringAsFixed(1)),
    'replayMs': double.parse(median(replay).toStringAsFixed(1)), 'rebase100x100Ms': rebaseMs,
  }));
}
