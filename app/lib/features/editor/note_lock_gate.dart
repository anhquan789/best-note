import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/note_lock_providers.dart';
import '../../data/security/app_lock.dart';
import '../../data/security/note_lock.dart';
import 'note_lock_strings.dart';

/// Chặn mở một ghi chú đã bật khóa (SCR-NOTE-LOCK): chưa mở khóa thì CHỈ hiện màn hình khóa (không dựng nội dung, không lộ gì cho trình đọc màn hình).
/// Đã mở khóa thì app vào nền là che nội dung ngay (màn hình đa nhiệm không lộ ghi chú) và khóa lại ghi chú đặt "Ngay".
/// Ghi chú đặt "Ngay" luôn đòi xác thực mỗi lần mở.
class NoteLockGate extends ConsumerStatefulWidget {
  const NoteLockGate({super.key, required this.noteId, required this.child});
  final String noteId;
  final Widget child;

  @override
  ConsumerState<NoteLockGate> createState() => _NoteLockGateState();
}

class _NoteLockGateState extends ConsumerState<NoteLockGate> with WidgetsBindingObserver {
  UnlockResult? _last;
  bool _busy = false, _cover = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final s = ref.read(noteLockSettingsProvider)[widget.noteId];
    if (s != null && s.enabled && s.relock == NoteRelock.immediately) ref.read(noteLockSessionProvider).lockNow(widget.noteId);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final enabled = ref.read(noteLockSettingsProvider)[widget.noteId]?.enabled ?? false;
    if (!enabled) return;
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        setState(() => _cover = true);
        ref.read(noteLockActionsProvider).onBackgrounded();
      case AppLifecycleState.resumed:
        setState(() => _cover = false);
        ref.read(noteLockTickProvider.notifier).bump();
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() => _busy = true);
    final r = await ref.read(noteLockActionsProvider).unlock(widget.noteId);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _last = r;
    });
  }

  String? _error() => switch (_last) {
        UnlockResult.failed => NoteLockStrings.failed,
        UnlockResult.tooManyAttempts => NoteLockStrings.tooMany,
        UnlockResult.unavailable => NoteLockStrings.unavailableAuth,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(noteIsLockedProvider(widget.noteId));
    final t = context.tokens;
    final enabled = ref.watch(noteLockSettingsProvider)[widget.noteId]?.enabled ?? false;
    if (!enabled) return widget.child;
    if (!locked && !_cover) return widget.child;
    final err = _error();
    return Stack(children: [
      if (!locked) ExcludeSemantics(child: widget.child),
      Positioned.fill(
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            key: const Key('note-lock-cover'),
            color: t.bg,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(AppTokens.s6),
            child: locked
                ? Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: AppTokens.s10 * 2, height: AppTokens.s10 * 2, alignment: Alignment.center, decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rXl)), child: AppIcon('lock', size: AppTokens.s8, color: t.primary)),
                    const SizedBox(height: AppTokens.s4),
                    Semantics(header: true, child: Text(NoteLockStrings.lockedTitle, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800))),
                    const SizedBox(height: AppTokens.s2),
                    Text(NoteLockStrings.lockedText, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
                    if (err != null) ...[const SizedBox(height: AppTokens.s3), Text(err, key: const Key('note-lock-error'), textAlign: TextAlign.center, style: ts(t.danger, AppTokens.tSm, w: FontWeight.w700))],
                    const SizedBox(height: AppTokens.s6),
                    PillButton(key: const Key('note-lock-unlock'), label: _busy ? NoteLockStrings.authenticating : NoteLockStrings.unlock, leading: 'unlock', onTap: _busy ? null : _unlock),
                    const SizedBox(height: AppTokens.s2),
                    PillButton(key: const Key('note-lock-back'), label: NoteLockStrings.back, kind: BtnKind.text, onTap: () => context.canPop() ? context.pop() : context.go('/notes')),
                  ])
                : const SizedBox.shrink(),
          ),
        ),
      ),
    ]);
  }
}
