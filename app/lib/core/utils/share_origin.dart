import 'package:flutter/widgets.dart';

/// Hình chữ nhật của widget (toạ độ màn hình) để làm `sharePositionOrigin`: trên iPad bảng chia sẻ là popover neo vào nút bấm
/// và bị lỗi nếu thiếu. null khi chưa dựng/không có ngữ cảnh (điện thoại không cần).
Rect? shareOriginOf(BuildContext? context) {
  final box = context?.findRenderObject();
  if (box is! RenderBox || !box.hasSize || !box.attached) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}
