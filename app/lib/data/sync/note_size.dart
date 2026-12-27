import 'dart:convert';

import '../firebase/firestore_remote_gateway.dart';
import '../models/note_document.dart';
import 'payloads.dart';

/// Cỡ (UTF-8) của từng khối trong payload. Khối bất biến nên tính một lần; gõ một phím chỉ tính lại khối vừa đổi.
final _sizes = Expando<int>();

/// Đúng số byte của `jsonEncode(documentPayload(d))`, thứ mà cổng đẩy đem so với [FirestoreRemoteGateway.noteMaxBytes].
int noteSyncBytes(NoteDocument d) {
  var n = utf8.encode(jsonEncode(documentPayload(d.copyWith(blocks: const [])))).length;
  for (final b in d.blocks) {
    n += _sizes[b] ??= utf8.encode(jsonEncode(blockPayload(b))).length;
  }
  return d.blocks.isEmpty ? n : n + d.blocks.length - 1; // dấu phẩy giữa các khối
}

enum NoteSize { ok, near, over }

/// `near` khi đã qua chín phần mười mức đẩy được.
NoteSize noteSizeOf(NoteDocument d) {
  const max = FirestoreRemoteGateway.noteMaxBytes;
  final n = noteSyncBytes(d);
  return n > max ? NoteSize.over : (n > max * 9 ~/ 10 ? NoteSize.near : NoteSize.ok);
}
