// coverage:ignore-file
// Lớp mỏng duy nhất gọi `share_plus` (cần nền tảng thật, không chạy được trong test); logic nằm ở `local_note_file_sink.dart`.
import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';

import 'local_note_file_sink.dart' show FileShareGateway;

class SharePlusGateway implements FileShareGateway {
  @override
  Future<bool> shareFile({required String path, required String name, required String mimeType, Rect? origin}) async {
    final r = await SharePlus.instance.share(ShareParams(files: [XFile(path, name: name, mimeType: mimeType)], sharePositionOrigin: origin));
    // `unavailable`: nền tảng đã hiện bảng chia sẻ nhưng không cho biết người dùng có chọn không → coi là đã chia sẻ.
    return r.status != ShareResultStatus.dismissed;
  }
}
