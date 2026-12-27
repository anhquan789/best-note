// Phương án 4: hội tụ với Yjs JS (Node) và đo thời gian, trên máy build (QuickJS của flutter_js cho Linux).
// Chạy: LIBQUICKJSC_TEST_PATH=<…>/flutter_js-0.8.7/linux/shared/libquickjs_c_bridge_plugin.so flutter test
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:r4_spike/harness.dart';
import 'package:r4_spike/peer.dart';
import 'package:r4_spike/scenario.dart';
import 'package:r4_spike_embed/qjs_peer.dart';

void main() {
  final bundle = File('assets/yjs_embed.js').readAsStringSync();
  const cases = int.fromEnvironment('CASES', defaultValue: 200);

  test('hội tụ: QuickJS ↔ QuickJS và QuickJS ↔ Node', () async {
    final engine = Engine(bundle);
    final node = await Node.start('../js/peer.js');
    Future<Peer> qjs(int c) async => engine.peer(c);
    await runPairs([('qjs-qjs', qjs, qjs), ('qjs-js', qjs, node.peer)], cases);
    node.close();
  }, timeout: const Timeout(Duration(minutes: 30)));

  test('đo thời gian và cỡ (cùng kịch bản với bench)', () async {
    final sw = Stopwatch()..start();
    final engine = Engine(bundle);
    final initMs = sw.elapsedMicroseconds / 1000;
    final a = engine.peer(1);
    await a.op({'t': 'addBlock', 'at': 0, 'id': 'x', 'text': ''});
    final first = await a.drain();
    final vectors = <Uint8List>[];
    var localUs = 0;
    for (final op in scenario()) {
      vectors.add(await a.stateVector());
      sw.reset();
      await a.op(op);
      localUs += sw.elapsedMicroseconds;
    }
    final keys = await a.drain();
    final batch = await a.diff(vectors[vectors.length - 10]);
    final state = await a.diff(null);
    final replay = <double>[], load = <double>[];
    for (var i = 0; i < 3; i++) {
      final b = engine.peer(10 + i);
      sw.reset();
      for (final u in [...first, ...keys]) {
        await b.apply(u);
      }
      replay.add(sw.elapsedMicroseconds / 1000);
      final c = engine.peer(20 + i);
      sw.reset();
      await c.apply(state);
      load.add(sw.elapsedMicroseconds / 1000);
    }
    // ignore: avoid_print
    print(jsonEncode({
      'engine': 'yjs trong QuickJS (flutter_js, Linux)', 'ops': keys.length,
      'bytesPerKey': double.parse((keys.fold(0, (s, u) => s + u.length) / keys.length).toStringAsFixed(1)),
      'batch10Bytes': batch.length, 'stateBytes': state.length,
      'localUsPerOp': double.parse((localUs / keys.length).toStringAsFixed(1)),
      'replayMs': median(replay), 'loadStateMs': median(load), 'runtimeInitMs': initMs, 'bundleBytes': utf8.encode(bundle).length,
    }));
  });
}
