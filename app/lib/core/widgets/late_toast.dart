import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../l10n/app_localizations.dart';

/// Chụp messenger và chuỗi TRƯỚC `await`: người dùng rời màn giữa lúc ghi thì kết quả (nhất là lỗi) vẫn báo ở trang đang mở (Q338),
/// vì sau `await` `context` của màn đã đóng không còn dùng được.
class LateToast {
  LateToast(BuildContext context) : messenger = ScaffoldMessenger.of(context), l10n = context.l10n;

  final ScaffoldMessengerState messenger;
  final AppLocalizations l10n;

  void show(String message) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message))); // không có nút nên không cần showAppSnackBar
}
