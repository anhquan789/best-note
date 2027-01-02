import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/prefs.dart';

/// Áp dụng hai công tắc trợ năng của app (`reduceMotionProvider`, `boldTextProvider`) lên `MediaQuery` cho cả cây bên dưới.
/// Cộng với cài đặt của hệ thống: hệ thống đã bật thì luôn bật; công tắc trong app chỉ BẬT THÊM, không bao giờ tắt cài đặt của hệ thống.
/// Hoạt ảnh dùng `context.motion` (thời lượng 0 khi `disableAnimations`), chữ đậm do `Text` tự áp dụng khi `boldText`.
class A11yScope extends ConsumerWidget {
  const A11yScope({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reduce = ref.watch(reduceMotionProvider), bold = ref.watch(boldTextProvider);
    final mq = MediaQuery.of(context);
    if (!reduce && !bold) return child;
    return MediaQuery(data: mq.copyWith(disableAnimations: mq.disableAnimations || reduce, boldText: mq.boldText || bold), child: child);
  }
}
