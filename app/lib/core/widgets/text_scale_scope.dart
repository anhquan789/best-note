import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/prefs.dart';

/// Áp dụng cỡ chữ riêng của người dùng (`textScaleProvider`) cho cả cây bên dưới.
/// Chưa chọn (null) thì KHÔNG đụng tới cỡ chữ của máy; chọn một mức thì mức đó thay cỡ chữ của máy.
/// Cỡ chữ gốc của máy luôn đọc được qua [TextScaleScope.systemOf] (màn Cỡ chữ cần hiện).
class TextScaleScope extends ConsumerWidget {
  const TextScaleScope({super.key, required this.child});
  final Widget child;

  /// Cỡ chữ của máy (trước khi áp dụng cỡ riêng); nếu không có phạm vi này thì lấy cỡ hiện tại của `MediaQuery`.
  static TextScaler systemOf(BuildContext context) => context.getInheritedWidgetOfExactType<_SystemTextScale>()?.scaler ?? MediaQuery.textScalerOf(context);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percent = ref.watch(textScaleProvider);
    final system = MediaQuery.textScalerOf(context);
    final data = percent == null ? MediaQuery.of(context) : MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(percent / 100));
    return _SystemTextScale(scaler: system, child: MediaQuery(data: data, child: child));
  }
}

class _SystemTextScale extends InheritedWidget {
  const _SystemTextScale({required this.scaler, required super.child});
  final TextScaler scaler;

  @override
  bool updateShouldNotify(_SystemTextScale old) => old.scaler != scaler;
}
