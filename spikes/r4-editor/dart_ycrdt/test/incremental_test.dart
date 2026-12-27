import 'dart:typed_data';

import 'package:r4_spike_ycrdt/yc_peer.dart';
import 'package:test/test.dart';
import 'package:y_crdt/y_crdt.dart';

/// Ca nhỏ: bản cập nhật tăng dần giao ĐÚNG THỨ TỰ, đảo thứ tự, và lặp.
void main() {
  late YCrdt api;
  setUpAll(() async => api = await ycrdtApi());

  Future<List<Uint8List>> edits(YcPeer a) async {
    await a.op({'t': 'addBlock', 'at': 0, 'id': 'x', 'text': 'xin chao'});
    await a.op({'t': 'ins', 'b': 0, 'at': 3, 's': ' AA'});
    await a.op({'t': 'del', 'b': 0, 'at': 0, 'n': 2});
    await a.op({'t': 'ins', 'b': 0, 'at': 2, 's': 'BB'});
    return a.drain();
  }

  for (final (name, order) in [('đúng thứ tự', [0, 1, 2, 3]), ('đảo thứ tự', [3, 1, 0, 2]), ('lặp', [0, 0, 1, 2, 2, 3])]) {
    test(name, () async {
      final a = YcPeer(api, 1), b = YcPeer(api, 2);
      final updates = await edits(a);
      for (final i in order) {
        await b.apply(updates[i]);
      }
      print('$name => A=${await a.canon()} B=${await b.canon()}');
      // Máy nhận xin phần còn thiếu theo state vector: có kéo lại được không?
      await b.apply(await a.diff(await b.stateVector()));
      print('$name, sau khi bù => B=${await b.canon()}');
    });
  }
}
