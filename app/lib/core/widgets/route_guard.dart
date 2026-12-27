import 'package:flutter/widgets.dart';

/// Màn / bảng / hộp thoại chứa [context] còn ở trên cùng. Hỏi trước khi `pop()` SAU một thao tác chờ (Q318): người dùng có thể đã tự đóng,
/// mà lớp đang trượt đi vẫn còn `mounted`, nên chỉ kiểm `mounted` thì `pop()` đóng nhầm màn phía dưới. Không ở trên cùng thì đừng đóng;
/// thao tác hỏng thì hỏi [isClosed] để biết báo ở đâu.
bool isOnTop(BuildContext context) => context.mounted && (ModalRoute.of(context)?.isCurrent ?? true);

/// Màn / bảng / hộp thoại chứa [context] đã đóng (kể cả đang trượt đi). Khác `!isOnTop`: chỉ bị lớp khác che thì vẫn CHƯA đóng, nên thao tác hỏng
/// phải trả nó về trạng thái dùng được và hiện lỗi tại chỗ; đã đóng thì báo ở trang.
bool isClosed(BuildContext context) => !context.mounted || !(ModalRoute.of(context)?.isActive ?? true);
