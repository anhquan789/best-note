import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:yjs_dart/yjs_dart.dart';

/// Đoạn chữ kèm cờ đậm. Đi vòng lỗi của yjs_dart 1.1.15: `YText.toDelta()` không snapshot ném NoSuchMethodError
/// (xem test/todelta_bug_test.dart), nên phải tự duyệt cấu trúc bên trong.
Iterable<(String, int)> boldRuns(YText text) sync* {
  var bold = 0;
  for (var n = text.start; n != null; n = n.right as Item?) {
    if (n.deleted) continue;
    final c = n.content;
    if (c is ContentFormat) {
      if (c.key == 'bold') bold = c.value == true ? 1 : 0;
    } else if (c is ContentString) {
      yield (c.str, bold);
    }
  }
}

/// Một "máy" trong phép so: cùng giao diện cho yjs_dart (tại chỗ) và Yjs JavaScript (qua Node).
abstract class Peer {
  Future<void> op(Map<String, Object?> op);
  Future<List<Object?>> canon();

  /// Các bản cập nhật cục bộ sinh ra từ lần drain trước (đường "đang trực tuyến").
  Future<List<Uint8List>> drain();
  Future<void> apply(Uint8List update);
  Future<Uint8List> stateVector();

  /// Phần còn thiếu so với [sv]; null = toàn bộ trạng thái.
  Future<Uint8List> diff(Uint8List? sv);
  Future<void> dispose() async {}
}

class DartPeer extends Peer {
  DartPeer(int client) : doc = Doc(DocOpts(clientID: client)) {
    blocks = doc.getArray<Object?>('blocks')!;
    doc.on('update', (Uint8List update, Object? origin, Object? d, Object? tr) {
      if (origin != 'remote') _out.add(update);
    });
  }
  final Doc doc;
  late final YArray<Object?> blocks;
  final _out = <Uint8List>[];

  YText _text(int b) => (blocks.get(b) as YMap).get('text') as YText;

  @override
  Future<void> op(Map<String, Object?> op) async {
    final at = op['at'] as int? ?? 0;
    doc.transact((_) {
      switch (op['t']) {
        case 'addBlock':
          final m = YMap<Object?>();
          final text = YText();
          m.set('id', op['id']);
          m.set('done', false);
          m.set('text', text);
          blocks.insert(at > blocks.length ? blocks.length : at, [m]);
          text.insert(0, op['text'] as String);
        case 'delBlock':
          blocks.delete(at, 1);
        case 'ins':
          _text(op['b'] as int).insert(at, op['s'] as String);
        case 'del':
          _text(op['b'] as int).delete(at, op['n'] as int);
        case 'fmt':
          _text(op['b'] as int).format(at, op['n'] as int, {'bold': true});
        case 'done':
          (blocks.get(op['b'] as int) as YMap).set('done', op['v']);
      }
    });
  }

  @override
  Future<List<Object?>> canon() async {
    final out = <Object?>[];
    for (var i = 0; i < blocks.length; i++) {
      final m = blocks.get(i) as YMap;
      final runs = <List<Object>>[];
      for (final (s, bold) in boldRuns(m.get('text') as YText)) {
        if (runs.isNotEmpty && runs.last[1] == bold) {
          runs.last[0] = (runs.last[0] as String) + s;
        } else {
          runs.add([s, bold]);
        }
      }
      out.add({'id': m.get('id'), 'done': m.get('done'), 'runs': runs});
    }
    return out;
  }

  @override
  Future<List<Uint8List>> drain() async {
    final r = List.of(_out);
    _out.clear();
    return r;
  }

  @override
  Future<void> apply(Uint8List update) async => applyUpdate(doc, update, 'remote');
  @override
  Future<Uint8List> stateVector() async => encodeStateVector(doc);
  @override
  Future<Uint8List> diff(Uint8List? sv) async => encodeStateAsUpdate(doc, sv);
}

/// Tiến trình Node giữ các tài liệu Yjs thật (js/peer.js).
class Node {
  Node._(this._p, this._lines);
  final Process _p;
  final StreamIterator<String> _lines;
  int _next = 0;

  static Future<Node> start(String script, {bool flat = false}) async {
    final p = await Process.start('node', [script, if (flat) '--flat']);
    unawaited(stderr.addStream(p.stderr));
    return Node._(p, StreamIterator(p.stdout.transform(utf8.decoder).transform(const LineSplitter())));
  }

  Future<Map<String, Object?>> call(Map<String, Object?> req) async {
    _p.stdin.writeln(jsonEncode(req));
    if (!await _lines.moveNext()) throw StateError('node dừng');
    final res = jsonDecode(_lines.current) as Map<String, Object?>;
    if (res['error'] != null) throw StateError(res['error']! as String);
    return res;
  }

  Future<JsPeer> peer(int client) async {
    final id = _next++;
    await call({'cmd': 'new', 'doc': id, 'client': client});
    return JsPeer(this, id);
  }

  void close() => _p.kill();
}

class JsPeer extends Peer {
  JsPeer(this.node, this.id);
  final Node node;
  final int id;
  Future<Map<String, Object?>> _c(String cmd, [Map<String, Object?> more = const {}]) => node.call({'cmd': cmd, 'doc': id, ...more});

  @override
  Future<void> op(Map<String, Object?> op) => _c('op', {'op': op});
  @override
  Future<List<Object?>> canon() async => (await _c('canon'))['canon']! as List<Object?>;
  @override
  Future<List<Uint8List>> drain() async => [for (final s in (await _c('drain'))['updates']! as List) base64Decode(s as String)];
  @override
  Future<void> apply(Uint8List update) => _c('apply', {'u': base64Encode(update)});
  @override
  Future<Uint8List> stateVector() async => base64Decode((await _c('sv'))['sv']! as String);
  @override
  Future<Uint8List> diff(Uint8List? sv) async => base64Decode((await _c('diff', {if (sv != null) 'sv': base64Encode(sv)}))['u']! as String);
  @override
  Future<void> dispose() => _c('drop');
}
