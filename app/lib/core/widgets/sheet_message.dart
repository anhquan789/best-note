import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/tokens.dart';
import 'app_widgets.dart';

final _current = Expando<OverlayEntry>();

/// Thông báo phát ra khi bảng kéo lên hoặc hộp thoại CÒN MỞ. `SnackBar` thuộc về trang phía dưới nên bị lớp phủ và bảng che (và trình đọc màn
/// hình không tới được); câu này nằm ở lớp trên cùng, đầu màn để không che nút của bảng và không bị bàn phím che. Câu mới thay câu cũ; tự tắt
/// sau [AppMotion.toast], chạm để tắt ngay. Bảng đóng trước rồi mới báo thì cứ dùng `SnackBar`.
void showSheetMessage(BuildContext context, String message) {
  final overlay = Overlay.of(context, rootOverlay: true);
  _remove(overlay);
  late final OverlayEntry entry;
  entry = OverlayEntry(builder: (_) => _SheetMessage(key: UniqueKey(), message: message, onDone: () => _remove(overlay, entry)));
  _current[overlay] = entry;
  overlay.insert(entry);
}

/// Gỡ câu đang hiện ([only]: chỉ khi nó vẫn là câu đó).
void _remove(OverlayState overlay, [OverlayEntry? only]) {
  final shown = _current[overlay];
  if (shown == null || (only != null && shown != only)) return;
  _current[overlay] = null;
  shown
    ..remove()
    ..dispose();
}

class _SheetMessage extends StatefulWidget {
  const _SheetMessage({super.key, required this.message, required this.onDone});
  final String message;
  final VoidCallback onDone;

  @override
  State<_SheetMessage> createState() => _SheetMessageState();
}

class _SheetMessageState extends State<_SheetMessage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AppMotion.toast, widget.onDone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s4),
          child: Semantics(
            liveRegion: true,
            container: true,
            child: GestureDetector(
              onTap: widget.onDone,
              child: Material(
                color: scheme.inverseSurface,
                borderRadius: BorderRadius.circular(AppTokens.rMd),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
                  child: Text(widget.message, style: ts(scheme.onInverseSurface, AppTokens.tBody, h: 1.4)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
