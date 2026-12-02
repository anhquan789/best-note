import 'package:flutter/material.dart';

import '../../data/calendar/recurrence_edit.dart';

/// Ba lựa chọn phạm vi (chỉ lần này / từ lần này trở đi / tất cả) dùng cho hộp thoại sửa và xóa sự kiện lặp.
class ScopeChooser extends StatelessWidget {
  const ScopeChooser({super.key, required this.value, required this.onChanged, this.enabled = true});
  final EditScope value;
  final ValueChanged<EditScope> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
