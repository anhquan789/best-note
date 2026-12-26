import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/app_lock_providers.dart';
import '../../data/security/app_lock.dart';
import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';
import '../../l10n/l10n.dart';

/// Lớp khóa ứng dụng bọc cả app: vào nền là che nội dung NGAY (trước khi hệ điều hành chụp ảnh đa nhiệm); quay lại quá thời gian chờ thì khóa
/// và tự hỏi xác thực của hệ điều hành; nút "Mở khóa" để hỏi lại. Che bằng nền đặc, không để lộ nội dung phía sau cho trình đọc màn hình.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> with WidgetsBindingObserver {
  UnlockResult? _last;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    final n = ref.read(appLockProvider.notifier);
    switch (s) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        n.onBackgrounded();
      case AppLifecycleState.resumed:
        n.onResumed();
        if (ref.read(appLockProvider).locked) _unlock();
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() => _busy = true);
    final r = await ref.read(appLockProvider.notifier).unlock();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _last = r;
    });
  }

  String? _error(UnlockResult? r, DateTime? retry) => switch (r) {
        UnlockResult.failed => context.l10n.appLockFailed,
        UnlockResult.tooManyAttempts => context.l10n.appLockTooMany,
        UnlockResult.unavailable => context.l10n.appLockUnavailable,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appLockProvider);
    if (!s.obscure) return widget.child;
    final t = context.tokens;
    final err = _error(_last, s.retryAfter);
    return Stack(children: [
      ExcludeSemantics(child: widget.child),
      Positioned.fill(
        // Lớp này nằm ngoài mọi Scaffold: cần Material để có kiểu chữ mặc định (không thì chữ bị gạch chân vàng).
        child: Material(
          type: MaterialType.transparency,
          child: Container(
          key: const Key('app-lock-cover'),
          color: t.bg,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(AppTokens.s6),
          child: s.locked
              ? Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: AppTokens.d72, height: AppTokens.d72, alignment: Alignment.center, decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rXl)), child: AppIcon('lock', size: 32, color: t.primary)),
                  const SizedBox(height: AppTokens.s4),
                  Semantics(header: true, child: Text(context.l10n.appLockLockedTitle, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800))),
                  const SizedBox(height: AppTokens.s2),
                  Text(context.l10n.appLockLockedSub, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
                  if (err != null) ...[
                    const SizedBox(height: AppTokens.s3),
                    Text(err, key: const Key('app-lock-error'), textAlign: TextAlign.center, style: ts(t.danger, AppTokens.tSm, w: FontWeight.w700)),
                  ],
                  const SizedBox(height: AppTokens.s6),
                  PillButton(key: const Key('app-lock-unlock'), label: _busy ? context.l10n.appLockAuthenticating : context.l10n.appLockUnlock, leading: 'unlock', onTap: _busy ? null : _unlock),
                ])
              : const SizedBox.shrink(),
          ),
        ),
      ),
    ]);
  }
}
