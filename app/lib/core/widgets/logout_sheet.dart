import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../router/guards.dart';
import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';
import '../theme/app_motion.dart';
import '../state/haptics.dart';
import '../../l10n/l10n.dart';

/// SCR-AUTH-LOGOUT — bottom sheet: cảnh báo thay đổi chưa đồng bộ, đồng bộ rồi đăng xuất hoặc bỏ.
/// TODO(M1): đọc số thay đổi chưa gửi từ hàng đợi Drift; đăng xuất thật bằng Firebase Auth và xóa dữ liệu cục bộ.
Future<void> showLogoutSheet(BuildContext context, {bool clean = false}) {
  final router = GoRouter.of(context);
  final session = ProviderScope.containerOf(context).read(sessionProvider.notifier);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: context.tokens.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl)),
    ),
    builder: (_) =>
        _LogoutSheet(clean: clean, onDone: () {
      session.signOut();
      router.go('/login');
    }),
  );
}

class _LogoutSheet extends StatefulWidget {
  const _LogoutSheet({required this.clean, required this.onDone});
  final bool clean;
  final VoidCallback onDone;

  @override
  State<_LogoutSheet> createState() => _LogoutSheetState();
}

class _LogoutSheetState extends State<_LogoutSheet> {
  /// Ba mục minh họa dữ liệu trên máy (biểu tượng, nhãn mẫu theo ngôn ngữ); nhãn lấy lúc dựng.
  static const _icons = ['note', 'checklist', 'note'];
  static const _count = 3;
  late int _n = widget.clean ? 0 : _count;
  bool _ack = false, _busy = false, _done = false;
  int get _total => widget.clean ? 0 : _count;

  void _finish() {
    ProviderScope.containerOf(context).read(hapticsProvider).success();
    setState(() => _done = true);
    Timer(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onDone();
    });
  }

  Future<void> _sync() async {
    if (_busy) return;
    setState(() => _busy = true);
    while (_n > 0) {
      await Future<void>.delayed(const Duration(milliseconds: 520));
      if (!mounted) return;
      setState(() => _n--);
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mounted) _finish();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: t.surface3,
                borderRadius: BorderRadius.circular(AppTokens.rGrab),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.s3),
          if (_done) _doneView(t) else ..._main(t),
        ],
      ),
    );
  }

  Widget _doneView(AppTokens t) => SizedBox(
    width: double.infinity,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.s6),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.success, shape: BoxShape.circle),
            child: AppIcon('check', size: 32, color: t.onColor),
          ),
          const SizedBox(height: AppTokens.s4),
          Text(context.l10n.logoutDoneTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s2),
          Text(
            context.l10n.logoutDoneText,
            style: ts(t.ink3, AppTokens.tSm),
          ),
        ],
      ),
    ),
  );

  List<Widget> _main(AppTokens t) {
    final clean = widget.clean;
    final pending = _n > 0;
    final cleared = _n == 0;
    final lead = clean
        ? context.l10n.logoutCleanText
        : context.l10n.logoutDirtyText;
    final canOut = !_busy && (clean || !pending || _ack);
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.dangerSoft,
              borderRadius: BorderRadius.circular(AppTokens.rLg),
            ),
            child: AppIcon('logout', color: t.danger),
          ),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.logoutTitle,
                  style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25),
                ),
                const SizedBox(height: AppTokens.s2),
                Text(lead, style: ts(t.ink2, AppTokens.tSm)),
              ],
            ),
          ),
        ],
      ),
      if (!clean) ...[
        const SizedBox(height: AppTokens.s4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          decoration: BoxDecoration(
            color: cleared ? t.successSoft : t.warnSoft,
            borderRadius: BorderRadius.circular(AppTokens.rLg),
          ),
          child: Row(
            children: [
              SizedBox(
                width: AppTokens.d34,
                child: Text(
                  '$_n',
                  textAlign: TextAlign.center,
                  style: ts(
                    cleared ? t.success : t.warn,
                    AppTokens.tDisplay,
                    w: FontWeight.w800,
                    h: 1,
                  ),
                ),
              ),
              const SizedBox(width: AppTokens.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cleared ? context.l10n.logoutAllSynced : context.l10n.logoutUnsynced(_n),
                      style: ts(
                        cleared ? t.success : t.warn,
                        AppTokens.tBody,
                        w: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppTokens.s2),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppTokens.rPill),
                      child: LinearProgressIndicator(
                        value: (_total - _n) / _total,
                        minHeight: 8,
                        backgroundColor: t.ink.withValues(alpha: .1),
                        color: cleared ? t.success : t.warn,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.s3),
        for (var i = 0; i < _count; i++)
          AnimatedOpacity(
            duration: context.motion.slow,
            opacity: i < _n ? 1 : 0,
            child: SizedBox(
              height: i < _n ? AppTokens.d42 : 0,
              child: i < _n
                  ? Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: t.surface2,
                            borderRadius: BorderRadius.circular(AppTokens.d10),
                          ),
                          child: AppIcon.sm(_icons[i], color: t.ink2),
                        ),
                        const SizedBox(width: AppTokens.s3),
                        Expanded(
                          child: Text(
                            [context.l10n.logoutSample1, context.l10n.logoutSample2, context.l10n.logoutSample3][i],
                            overflow: TextOverflow.ellipsis,
                            style: ts(t.ink, AppTokens.tSm),
                          ),
                        ),
                      ],
                    )
                  : null,
            ),
          ),
        if (pending)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _busy ? null : () => setState(() => _ack = !_ack),
            child: Padding(
              padding: const EdgeInsets.only(top: AppTokens.s2),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _ack ? t.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppTokens.d7),
                      border: Border.all(
                        color: _ack ? t.primary : t.ink3,
                        width: 2,
                      ),
                    ),
                    child: _ack
                        ? AppIcon('check', size: 18, color: t.primaryInk)
                        : null,
                  ),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(
                    child: Text(
                      context.l10n.logoutAck,
                      style: ts(t.ink, AppTokens.tSm),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
      const SizedBox(height: AppTokens.s4),
      if (!clean) ...[
        PillButton(
          label: _busy ? context.l10n.logoutSyncing : context.l10n.logoutSyncAndOut,
          leading: _busy ? null : 'cloud_sync',
          onTap: _busy ? null : _sync,
        ),
        const SizedBox(height: AppTokens.s2),
      ],
      PillButton(
        label: clean ? context.l10n.logoutSignOut : context.l10n.logoutDiscard(_n),
        kind: clean ? BtnKind.primary : BtnKind.dangerSoft,
        leading: 'logout',
        onTap: canOut
            ? () {
                setState(() => _busy = true);
                _finish();
              }
            : null,
      ),
      const SizedBox(height: AppTokens.s2),
      PillButton(
        label: context.l10n.logoutCancel,
        kind: BtnKind.text,
        onTap: _busy ? null : () => Navigator.of(context).pop(),
      ),
    ];
  }
}
