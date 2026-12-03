import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/prefs.dart';

/// Áp dụng cỡ chữ người dùng chọn (`textScaleProvider`) cho cả cây bên dưới; thay cho cỡ chữ hệ thống.
class TextScaleScope extends ConsumerWidget {
  const TextScaleScope({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percent = ref.watch(textScaleProvider);
    return MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(percent / 100)), child: child);
  }
}
