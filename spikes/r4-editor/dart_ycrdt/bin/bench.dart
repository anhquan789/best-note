import 'dart:convert';
import 'dart:typed_data';

import 'package:r4_spike/scenario.dart';
import 'package:r4_spike_ycrdt/yc_peer.dart';
import 'package:y_crdt/y_crdt.dart';

Future<void> main() async {
  final load = Stopwatch()..start();
  final api = await ycrdtApi();
  final initMs = load.elapsedMilliseconds;
  final a = YcPeer(api, 1);
  await a.op({'t': 'addBlock', 'at': 0, 'id': 'x', 'text': ''});
  final first = await a.drain();
  final vectors = <Uint8List>[];
  var localUs = 0;
  for (final op in scenario()) {
    vectors.add(await a.stateVector());
    final sw = Stopwatch()..start();
    await a.op(op);
    localUs += sw.elapsedMicroseconds;
  }
  final keys = await a.drain();
  final batch = await a.diff(vectors[vectors.length - 10]);
  final state = await a.diff(null);
  Future<double> timed(Future<void> Function() fn) async {
    final xs = <double>[];
    for (var i = 0; i < 3; i++) {
      final sw = Stopwatch()..start();
      await fn();
      xs.add(sw.elapsedMicroseconds / 1000);
    }
    return median(xs);
  }

  final replayMs = await timed(() async {
    final b = YcPeer(api, 2);
    for (final u in [...first, ...keys]) {
      await b.apply(u);
    }
  });
  final loadMs = await timed(() async => YcPeer(api, 3).apply(state));
  print(jsonEncode({
    'engine': 'y_crdt 0.2.0 (dart JIT + wasm)', 'ops': keys.length,
    'bytesPerKey': double.parse((keys.fold(0, (s, u) => s + u.length) / keys.length).toStringAsFixed(1)),
    'batch10Bytes': batch.length, 'stateBytes': state.length,
    'localUsPerOp': double.parse((localUs / keys.length).toStringAsFixed(1)),
    'replayMs': double.parse(replayMs.toStringAsFixed(1)), 'loadStateMs': double.parse(loadMs.toStringAsFixed(2)), 'runtimeInitMs': initMs,
  }));
}
