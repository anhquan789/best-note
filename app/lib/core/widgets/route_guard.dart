import 'package:flutter/widgets.dart';

/// Màn / bảng / hộp thoại chứa [context] còn ở trên cùng. Hỏi trước khi `pop()` SAU một thao tác chờ (Q318): người dùng có thể đã tự đóng,
/// mà lớp đang trượt đi vẫn còn `mounted`, nên chỉ kiểm `mounted` thì `pop()` đóng nhầm màn phía dưới. Không ở trên cùng thì đừng đóng, và
/// báo kết quả hỏng ở trang (SnackBar) thay vì trong lớp đã đóng.
bool isOnTop(BuildContext context) => context.mounted && (ModalRoute.of(context)?.isCurrent ?? true);
