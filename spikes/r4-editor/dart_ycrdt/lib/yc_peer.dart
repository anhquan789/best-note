import 'dart:typed_data';

import 'package:r4_spike/peer.dart';
import 'package:y_crdt/y_crdt.dart';

/// Máy dùng y_crdt (yrs qua WASM) với mô hình phẳng, khớp `applyFlat` trong js/model.js.
/// Thư viện 0.2.0 không lồng được Text trong Map và chưa có sự kiện "bản cập nhật", nên lấy bản cập nhật từ giao dịch ghi.
class YcPeer extends Peer {
  YcPeer(this.api, int client) {
    doc = api.newDoc(options: YDocOptions(clientId: BigInt.from(client), offsetKind: OffsetKind.utf16));
    ids = doc.array(name: 'ids');
    done = doc.map(name: 'done');
  }
  final YCrdt api;
  late final YDocI doc;
  late final YArrayI ids;
  late final YMapI done;
  final _out = <Uint8List>[];

  List<String> get _ids => [for (final v in ids.toJson()) (v as AnyValStr).value];

  @override
  Future<void> op(Map<String, Object?> op) async {
    final at = op['at'] as int? ?? 0;
    final current = _ids;
    final b = op['b'] as int?;
    // Phải lấy tham chiếu tới kiểu gốc TRƯỚC khi mở giao dịch ghi (yrs không cho lồng).
    final text = op['t'] == 'addBlock' ? doc.text(name: 't:${op['id']}') : (b == null ? null : doc.text(name: 't:${current[b]}'));
    final txn = doc.writeTransaction();
    switch (op['t']) {
      case 'addBlock':
        ids.insert(index: at > current.length ? current.length : at, items: [AnyVal.str(op['id']! as String)], txn: txn);
        text!.insert(index: 0, chunk: op['text']! as String, txn: txn);
      case 'delBlock':
        ids.delete(index: at, length: 1, txn: txn);
      case 'ins':
        text!.insert(index: at, chunk: op['s']! as String, txn: txn);
      case 'del':
        text!.delete(index: at, length: op['n']! as int, txn: txn);
      case 'fmt':
        text!.format(index: at, length: op['n']! as int, attributes: {'bold': const AnyVal.boolean(true)}, txn: txn);
      case 'done':
        done.set(current[b!], AnyVal.boolean(op['v']! as bool), txn: txn);
    }
    final update = txn.encodeUpdate();
    txn.commit();
    _out.add(update);
  }

  @override
  Future<List<Object?>> canon() async {
    final flags = done.toJson();
    final out = <Object?>[];
    for (final id in _ids) {
      final runs = <List<Object>>[];
      for (final d in doc.text(name: 't:$id').yTextToDelta()) {
        final json = d.toJson().toString();
        final insert = (d as dynamic).insert as String;
        final bold = json.contains('bold') && !json.contains('boolean: false') && !json.contains('null') ? 1 : 0;
        if (runs.isNotEmpty && runs.last[1] == bold) {
          runs.last[0] = (runs.last[0] as String) + insert;
        } else {
          runs.add([insert, bold]);
        }
      }
      out.add({'id': id, 'done': (flags[id] as AnyValBoolean?)?.value ?? false, 'runs': runs});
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
  Future<void> apply(Uint8List update) async {
    final r = api.applyUpdate(doc: doc, diff: update, origin: Uint8List(0));
    if (r.isError) throw StateError('applyUpdate: ${r.error}');
  }

  @override
  Future<Uint8List> stateVector() async => api.encodeStateVector(doc: doc);

  @override
  Future<Uint8List> diff(Uint8List? sv) async {
    final r = api.encodeStateAsUpdate(doc: doc, vector: sv);
    if (r.isError) throw StateError('encodeStateAsUpdate: ${r.error}');
    return r.ok!;
  }
}
