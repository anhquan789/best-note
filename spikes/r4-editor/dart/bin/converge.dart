// Đo hội tụ giữa hai máy với ca ngẫu nhiên, seed cố định. Cách chạy: xem ../../README.md.
import 'dart:io';

import 'package:r4_spike/harness.dart';
import 'package:r4_spike/peer.dart';

Future<void> main(List<String> args) async {
  final cases = args.isEmpty ? 200 : int.parse(args.first);
  final node = await Node.start('../js/peer.js');
  Future<Peer> dart(int c) async => DartPeer(c);
  await runPairs([('js-js', node.peer, node.peer), ('yjs_dart-yjs_dart', dart, dart), ('yjs_dart-js', dart, node.peer)], cases);
  node.close();
  exit(0);
}
