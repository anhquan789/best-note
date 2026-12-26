import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/app_lock_providers.dart';
import '../../data/providers/database_providers.dart' show currentUserIdProvider;
import '../../data/providers/workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import '../router/guards.dart' show sessionProvider;
import '../theme/app_motion.dart';

/// Hiện SnackBar. Nơi DUY NHẤT được tạo SnackBar có nút (test cấu trúc kiểm).
///
/// Flutter mặc định GIỮ MÃI SnackBar có nút. Ở đây thanh có nút tự tắt sau [AppMotion.toastWithAction] (đang dùng trình đọc màn hình thì
/// ở lại để kịp bấm), và tự gỡ khi đổi không gian, đổi tài khoản, đăng xuất hay khóa app: bấm "Hoàn tác" lúc đó sẽ ghi nhầm chỗ (Q297).
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showAppSnackBar(ScaffoldMessengerState messenger, String message, {SnackBarAction? action, Duration? duration}) {
  if (action == null) {
    return messenger.showSnackBar(duration == null ? SnackBar(content: Text(message)) : SnackBar(content: Text(message), duration: duration));
  }
  final stale = ValueNotifier(false);
  final container = ProviderScope.containerOf(messenger.context, listen: false);
  void gone() => stale.value = true;
  final subs = [
    container.listen(currentWorkspaceIdProvider, (_, _) => gone()),
    container.listen(currentUserIdProvider, (_, _) => gone()),
    container.listen(sessionProvider.select((s) => s.signedIn), (_, _) => gone()),
    container.listen(appLockProvider.select((s) => s.locked), (_, locked) {
      if (locked) gone();
    }),
  ];
  final bar = messenger.showSnackBar(SnackBar(
    content: _RemoveWhenStale(stale: stale, child: Text(message)),
    duration: duration ?? AppMotion.toastWithAction,
    persist: MediaQuery.accessibleNavigationOf(messenger.context),
    action: SnackBarAction(
      label: action.label,
      onPressed: () {
        if (!stale.value) action.onPressed();
      },
    ),
  ));
  bar.closed.whenComplete(() {
    for (final s in subs) {
      s.close();
    }
  });
  return bar;
}

/// Gỡ đúng thanh chứa nó (không gỡ nhầm thông báo khác): chỉ nội dung của thanh ĐANG HIỆN mới được dựng.
class _RemoveWhenStale extends StatefulWidget {
  const _RemoveWhenStale({required this.stale, required this.child});
  final ValueNotifier<bool> stale;
  final Widget child;

  @override
  State<_RemoveWhenStale> createState() => _RemoveWhenStaleState();
}

class _RemoveWhenStaleState extends State<_RemoveWhenStale> {
  /// Nhiều Scaffold chồng nhau cùng dựng một thanh: chỉ một lần gỡ, nếu không sẽ gỡ luôn thanh kế tiếp.
  static final _removed = Expando<bool>();

  @override
  void initState() {
    super.initState();
    widget.stale.addListener(_check);
    _check();
  }

  @override
  void dispose() {
    widget.stale.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!widget.stale.value) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || _removed[widget.stale] == true) return;
        _removed[widget.stale] = true;
        ScaffoldMessenger.of(context).removeCurrentSnackBar();
      })
      ..scheduleFrame();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
