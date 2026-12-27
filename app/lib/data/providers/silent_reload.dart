import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart' show Ref;

/// Chạy [op] mà vẫn giữ notifier tự hủy sống: người dùng rời màn giữa chừng thì việc ghi vẫn xong (Q338).
Future<T> stayAlive<T>(Ref ref, Future<T> Function() op) async {
  final link = ref.keepAlive();
  try {
    return await op();
  } finally {
    link.close();
  }
}

/// Đọc lại một danh sách từ DB cục bộ MỘT CÁCH LẶNG LẼ khi có ghi mới (`localWriteTickProvider`): thay dữ liệu bằng [apply] mà không đổi sang trạng thái
/// "đang tải" (không nháy khung xương, không mất vị trí cuộn). Không bao giờ đè lên thao tác đang chạy của chính notifier (cập nhật lạc quan còn dang dở):
/// trong lúc [track] còn thao tác, yêu cầu chỉ được nhớ và chạy một lần ngay sau khi thao tác cuối xong. Lỗi đọc lại bị bỏ qua (giữ dữ liệu đang hiện).
class SilentReload<T> {
  SilentReload({required this.load, required this.apply, this.hold});
  final Future<T> Function() load;
  final void Function(T fresh) apply;

  /// Giữ provider tự hủy sống trong lúc có thao tác ghi, để người dùng rời màn giữa chừng thì việc ghi vẫn xong (Q338). Trả hàm nhả.
  final void Function() Function()? hold;
  void Function()? _release;

  final Zone _zone = Zone.current;
  var _busy = 0;
  var _gen = 0; // tăng mỗi lần có thao tác ghi bắt đầu: kết quả đọc xuyên qua một thao tác ghi là cũ
  var _again = false;
  var _running = false;
  var _disposed = false;

  void dispose() => _disposed = true;

  /// Bao một thao tác ghi của notifier (lạc quan → repository → khớp/hoàn lại).
  Future<R> track<R>(Future<R> Function() op) async {
    begin();
    try {
      return await op();
    } finally {
      end();
    }
  }

  /// Dạng cặp cho thân hàm dài: `begin()` TRƯỚC khi đặt bản lạc quan, `end()` trong `finally`.
  void begin() {
    if (_busy++ == 0) _release = hold?.call();
    _gen++;
  }

  void end() {
    if (--_busy > 0) return;
    if (_again) unawaited(request());
    _release?.call(); // sau khi đã hẹn đọc lại: còn người xem thì không có gì đổi, không còn thì provider được hủy
    _release = null;
  }

  /// Số ghi được tăng từ zone gốc (ngoài giao dịch Drift); đọc lại phải chạy ở zone của provider, nếu không truy vấn và hẹn giờ thoát khỏi zone đó
  /// (test khởi động bản phát hành sẽ treo).
  Future<void> request() => _zone.run(_request);

  Future<void> _request() async {
    if (_disposed) return;
    if (_busy > 0 || _running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      do {
        _again = false;
        final gen = _gen;
        final T fresh;
        try {
          fresh = await load();
        } catch (_) {
          return; // giữ dữ liệu đang hiện
        }
        if (_disposed) return;
        if (_busy > 0 || gen != _gen) {
          _again = true; // có thao tác ghi chen vào lúc đang đọc: bỏ kết quả cũ, đọc lại khi xong
          if (_busy > 0) return;
          continue;
        }
        apply(fresh);
      } while (_again && _busy == 0);
    } finally {
      _running = false;
    }
  }
}
