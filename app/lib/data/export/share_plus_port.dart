// coverage:ignore-file
// Lớp mỏng gọi `share_plus` để gửi chữ (cần nền tảng thật, không chạy được trong test).
import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';

import '../repositories/share_link_gateway.dart' show SharePort;

class SharePlusPort implements SharePort {
  /// Đóng bảng chia sẻ không phải lỗi (trả false); lỗi nền tảng ném ra cho nơi gọi.
  @override
  Future<bool> shareText(String text, {Rect? origin}) async {
    final result = await SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: origin));
    return result.status == ShareResultStatus.success;
  }
}
