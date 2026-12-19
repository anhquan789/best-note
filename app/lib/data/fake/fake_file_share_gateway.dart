import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import '../export/local_note_file_sink.dart' show FileShareGateway;

/// Một lần "chia sẻ" ở cổng giả; [bytesAtShare] là nội dung tệp đọc ngay lúc chia sẻ.
class FakeShare {
  const FakeShare({required this.path, required this.name, required this.mimeType, required this.bytesAtShare, this.origin});
  final String path, name, mimeType;
  final Rect? origin;
  final Uint8List bytesAtShare;
}

/// Cổng chia sẻ giả (test): ghi lại lần chia sẻ, giả lập hủy/lỗi, hoặc giữ lại tới khi [release].
class FakeFileShareGateway implements FileShareGateway {
  bool succeed = true, throwOnShare = false, hold = false;
  final shares = <FakeShare>[];
  final _gate = Completer<void>();

  void release() => _gate.complete();

  @override
  Future<bool> shareFile({required String path, required String name, required String mimeType, Rect? origin}) async {
    shares.add(FakeShare(path: path, name: name, mimeType: mimeType, bytesAtShare: File(path).readAsBytesSync(), origin: origin));
    if (hold) await _gate.future;
    if (throwOnShare) throw StateError('share failed');
    return succeed;
  }
}
