import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_js/flutter_js.dart';
import 'package:r4_spike/peer.dart';

/// Yjs chạy trong QuickJS nhúng; mọi lần gọi là đồng bộ (không qua kênh nền tảng).
class Engine {
  Engine(String bundle) {
    js = QuickJsRuntime2(stackSize: 1024 * 1024);
    final r = js.evaluate(bundle);
    if (r.isError) throw StateError(r.stringResult);
  }
  late final QuickJsRuntime2 js;
  int _next = 0;

  Map<String, Object?> call(Map<String, Object?> req) {
    final r = js.evaluate('r4(${jsonEncode(jsonEncode(req))})');
    if (r.isError) throw StateError(r.stringResult);
    final res = jsonDecode(r.stringResult) as Map<String, Object?>;
    if (res['error'] != null) throw StateError(res['error']! as String);
    return res;
  }

  QjsPeer peer(int client) {
    final id = _next++;
    call({'cmd': 'new', 'doc': id, 'client': client});
    return QjsPeer(this, id);
  }
}

class QjsPeer extends Peer {
  QjsPeer(this.engine, this.id);
  final Engine engine;
  final int id;
  Map<String, Object?> _c(String cmd, [Map<String, Object?> more = const {}]) => engine.call({'cmd': cmd, 'doc': id, ...more});

  @override
  Future<void> op(Map<String, Object?> op) async => _c('op', {'op': op});
  @override
  Future<List<Object?>> canon() async => _c('canon')['canon']! as List<Object?>;
  @override
  Future<List<Uint8List>> drain() async => [for (final s in _c('drain')['updates']! as List) base64Decode(s as String)];
  @override
  Future<void> apply(Uint8List update) async => _c('apply', {'u': base64Encode(update)});
  @override
  Future<Uint8List> stateVector() async => base64Decode(_c('sv')['sv']! as String);
  @override
  Future<Uint8List> diff(Uint8List? sv) async => base64Decode(_c('diff', {if (sv != null) 'sv': base64Encode(sv)})['u']! as String);
  @override
  Future<void> dispose() async => _c('drop');
}
