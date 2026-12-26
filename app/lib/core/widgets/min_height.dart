import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Giữ [child] một chiều cao tối thiểu: khi chỗ còn lại thấp hơn (máy xoay ngang mở bàn phím) thì cuộn thay vì tràn. Đủ chỗ thì bố cục y như
/// không có nó. Cây widget không đổi theo chiều cao nên ô đang nhập không mất tiêu điểm khi bàn phím hiện.
class MinHeightPage extends StatelessWidget {
  const MinHeightPage({super.key, required this.child, this.minHeight = AppTokens.minPageH});
  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(child: SizedBox(height: math.max(box.maxHeight, minHeight), child: child)),
      );
}
