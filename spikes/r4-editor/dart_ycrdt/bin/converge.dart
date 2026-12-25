// Hội tụ của y_crdt, đối chiếu với Yjs JavaScript trên CÙNG mô hình phẳng.
import 'dart:io';

import 'package:r4_spike/harness.dart';
import 'package:r4_spike/peer.dart';
import 'package:r4_spike_ycrdt/yc_peer.dart';
import 'package:y_crdt/y_crdt.dart';

Future<void> main(List<String> args) async {
  final cases = args.isEmpty ? 200 : int.parse(args.first);
  final node = await Node.start('../js/peer.js', flat: true);
  final api = await ycrdtApi();
  Future<Peer> yc(int c) async => YcPeer(api, c);
  await runPairs([('js-js (phẳng)', node.peer, node.peer), ('y_crdt-y_crdt', yc, yc), ('y_crdt-js', yc, node.peer)], cases);
  node.close();
  exit(0);
}
