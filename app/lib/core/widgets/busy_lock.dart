import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import 'route_guard.dart';

/// Khóa phần nhập của một biểu mẫu trong lúc lưu (Q322): không chạm được vào hàng chọn, chip, nút bên trong, và trình đọc màn hình nghe
/// "đang lưu". Vẫn đọc và cuộn được (đặt BÊN TRONG khung cuộn). Ô chữ phải đặt thêm `readOnly: busy`: chặn chạm không chặn bàn phím đang mở,
/// còn `enabled: false` thì mất con trỏ khi lưu hỏng (nếu dùng thì phải trả con trỏ lại).
class BusyLock extends StatelessWidget {
  const BusyLock({super.key, required this.busy, required this.child});
  final bool busy;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
        container: busy,
        explicitChildNodes: busy, // không gộp chữ của biểu mẫu vào câu "đang lưu" (vùng đọc tự động)
        liveRegion: busy,
        label: busy ? context.l10n.daySaving : null,
        child: AbsorbPointer(absorbing: busy, child: child),
      );
}

/// Đóng màn / bảng sau khi lưu xong. Đang bị lớp khác che thì nhớ lại và đóng ngay khi lộ ra, để màn đã lưu không nằm lại (bấm Lưu lần nữa là
/// tạo trùng). Người dùng đã tự đóng thì thôi. Giữ trạng thái đang lưu (không mở khóa) sau khi lưu xong.
mixin CloseWhenShown<T extends StatefulWidget> on State<T> {
  bool _closeLater = false;
  Object? _result;

  void closeWhenShown([Object? result]) {
    if (!mounted || isClosed(context)) return;
    _closeLater = true;
    _result = result;
    _closeIfOnTop();
  }

  void _closeIfOnTop() {
    // [isOnTop] đăng ký theo dõi: lộ ra lại thì didChangeDependencies chạy
    if (!_closeLater || !mounted || !isOnTop(context)) return;
    _closeLater = false;
    Navigator.of(context).pop(_result);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_closeLater && isOnTop(context)) WidgetsBinding.instance.addPostFrameCallback((_) => _closeIfOnTop());
  }
}
