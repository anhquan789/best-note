import 'dart:async';

import 'package:flutter/widgets.dart';

import '../utils/swipe.dart';

/// Bắt cử vuốt ngang trên [child] mà KHÔNG tham gia cuộc đua cử chỉ (nghe con trỏ thô) nên cuộn dọc, chạm và kéo giữ lâu bên trong vẫn nguyên.
/// Gọi [onStep] với +1/-1 (xem `swipeStep`). Bỏ qua khi giữ lâu hơn [maxDuration] (đó là kéo giữ lâu) hoặc khi có nhiều hơn một ngón.
class SwipeNavigator extends StatefulWidget {
  const SwipeNavigator({super.key, required this.child, required this.onStep, this.maxDuration = const Duration(milliseconds: 500)});
  final Widget child;
  final ValueChanged<int> onStep;
  final Duration maxDuration;

  @override
  State<SwipeNavigator> createState() => _SwipeNavigatorState();
}

class _SwipeNavigatorState extends State<SwipeNavigator> {
  final _down = <int, Offset>{};
  bool _multi = false, _slow = false;
  Timer? _timer;

  void _reset() {
    _timer?.cancel();
    _down.clear();
    _multi = false;
    _slow = false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (e) {
          if (_down.isNotEmpty) {
            _multi = true;
          } else {
            // Thời hạn đo bằng bộ hẹn giờ (không dựa vào dấu thời gian của sự kiện): quá hạn thì đó là giữ lâu, không phải vuốt.
            _slow = false;
            _timer = Timer(widget.maxDuration, () => _slow = true);
          }
          _down[e.pointer] = e.position;
        },
        onPointerUp: (e) {
          final start = _down.remove(e.pointer);
          final ok = !_multi && !_slow && start != null;
          if (_down.isEmpty) _reset();
          if (!ok) return;
          final d = e.position - start;
          final step = swipeStep(d.dx, d.dy);
          if (step != 0) widget.onStep(step);
        },
        onPointerCancel: (_) => _reset(),
        child: widget.child,
      );
}
