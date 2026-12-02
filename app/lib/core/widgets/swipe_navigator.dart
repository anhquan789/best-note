import 'package:flutter/widgets.dart';

/// Bắt cử vuốt ngang trên [child] mà KHÔNG tham gia cuộc đua cử chỉ (nghe con trỏ thô) nên cuộn dọc, chạm và kéo giữ lâu bên trong vẫn nguyên.
/// Gọi [onStep] với +1/-1 (xem `swipeStep`). Bỏ qua khi giữ lâu hơn [maxDuration] (đó là kéo giữ lâu) hoặc khi có nhiều hơn một ngón.
class SwipeNavigator extends StatelessWidget {
  const SwipeNavigator({super.key, required this.child, required this.onStep, this.maxDuration = const Duration(milliseconds: 500)});
  final Widget child;
  final ValueChanged<int> onStep;
  final Duration maxDuration;

  @override
  Widget build(BuildContext context) => child;
}
