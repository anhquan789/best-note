import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';

final _boards = Expando<_Board>();

/// Các câu đang hiện trên một lớp phủ: [kept] đứng tới khi chạm tắt, [toast] tự tắt và bị câu mới thay.
class _Board {
  OverlayEntry? entry;
  final kept = <({Key key, String text})>[];
  ({Key key, String text})? toast;
}

/// Thông báo phát ra khi bảng kéo lên hoặc hộp thoại CÒN MỞ. `SnackBar` thuộc về trang phía dưới nên bị lớp phủ và bảng che (và trình đọc màn
/// hình không tới được); câu này nằm ở lớp trên cùng, đầu màn để không che nút của bảng và không bị bàn phím che. Câu mới thay câu cũ; tự tắt
/// sau [AppMotion.toast], chạm để tắt ngay. [keep]: câu không được để lỡ, đứng tới khi người dùng chạm và không bị câu khác thay (Q324).
/// Bảng đóng trước rồi mới báo thì cứ dùng `SnackBar`.
void showSheetMessage(BuildContext context, String message, {bool keep = false}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final board = _boards[overlay] ??= _Board();
  final m = (key: UniqueKey(), text: message);
  keep ? board.kept.add(m) : board.toast = m;
  _show(overlay, board);
}

/// Dựng lại lớp ở TRÊN CÙNG (bảng mở sau câu trước không che câu mới).
void _show(OverlayState overlay, _Board board) {
  board.entry
    ?..remove()
    ..dispose();
  board.entry = null;
  if (board.kept.isEmpty && board.toast == null) return;
  final entry = OverlayEntry(
    builder: (_) => Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s4),
          child: Column(mainAxisSize: MainAxisSize.min, spacing: AppTokens.s2, children: [
            for (final m in board.kept)
              _SheetMessage(
                  key: m.key,
                  message: m.text,
                  keep: true,
                  onDone: () {
                    board.kept.remove(m);
                    _dropped(overlay, board);
                  }),
            if (board.toast case final m?)
              _SheetMessage(
                  key: m.key,
                  message: m.text,
                  onDone: () {
                    if (board.toast == m) board.toast = null;
                    _dropped(overlay, board);
                  }),
          ]),
        ),
      ),
    ),
  );
  board.entry = entry;
  overlay.insert(entry);
}

/// Vừa tắt một câu: còn câu khác thì chỉ dựng lại tại chỗ, để trình đọc màn hình không đọc lại câu đang đứng.
void _dropped(OverlayState overlay, _Board board) => board.kept.isEmpty && board.toast == null ? _show(overlay, board) : board.entry?.markNeedsBuild();

class _SheetMessage extends StatefulWidget {
  const _SheetMessage({super.key, required this.message, required this.onDone, this.keep = false});
  final String message;
  final bool keep;
  final VoidCallback onDone;

  @override
  State<_SheetMessage> createState() => _SheetMessageState();
}

class _SheetMessageState extends State<_SheetMessage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (!widget.keep) _timer = Timer(AppMotion.toast, widget.onDone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Text(widget.message, style: ts(scheme.onInverseSurface, AppTokens.tBody, h: 1.4));
    return Semantics(
      liveRegion: true,
      container: true,
      child: GestureDetector(
        onTap: widget.onDone,
        child: Material(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(AppTokens.rMd),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
            child: widget.keep
                ? Row(mainAxisSize: MainAxisSize.min, spacing: AppTokens.s3, children: [Flexible(child: text), AppIcon('x', color: scheme.onInverseSurface)])
                : text,
          ),
        ),
      ),
    );
  }
}
