import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/guards.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import 'widgets/auth_widgets.dart';
import '../../core/theme/app_motion.dart';
import '../../core/state/haptics.dart';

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
  static const _items = [
    ('note', 'Họp kế hoạch quý 4'),
    ('checklist', 'Danh sách việc tuần này'),
    ('note', '顧客インタビューまとめ'),
  ];
  late int _n = widget.clean ? 0 : _items.length;
  bool _ack = false, _busy = false, _done = false;
  int get _total => widget.clean ? 0 : _items.length;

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
      padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + bottom),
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
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_done) _doneView(t) else ..._main(t),
        ],
      ),
    );
  }

  Widget _doneView(AppTokens t) => SizedBox(
    width: double.infinity,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.success, shape: BoxShape.circle),
            child: AppIcon('check', size: 32, color: t.onColor),
          ),
          const SizedBox(height: 16),
          Text('Đã đăng xuất', style: ts(t.ink, 22, w: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            'Dữ liệu trên máy đã được xóa khỏi thiết bị này.',
            style: ts(t.ink3, 14),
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
        ? 'Mọi thay đổi đã được đồng bộ. Dữ liệu trên máy sẽ được xóa khỏi thiết bị này.'
        : 'Còn thay đổi chưa gửi lên máy chủ. Hãy đồng bộ trước để không mất.';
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
              borderRadius: BorderRadius.circular(16),
            ),
            child: AppIcon('logout', color: t.danger),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đăng xuất khỏi thiết bị này?',
                  style: ts(t.ink, 22, w: FontWeight.w800, h: 1.25),
                ),
                const SizedBox(height: 8),
                Text(lead, style: ts(t.ink2, 14)),
              ],
            ),
          ),
        ],
      ),
      if (!clean) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: cleared ? t.successSoft : t.warnSoft,
            borderRadius: BorderRadius.circular(AppTokens.rLg),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                child: Text(
                  '$_n',
                  textAlign: TextAlign.center,
                  style: ts(
                    cleared ? t.success : t.warn,
                    28,
                    w: FontWeight.w800,
                    h: 1,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cleared ? 'Đã đồng bộ hết' : '$_n thay đổi chưa đồng bộ',
                      style: ts(
                        cleared ? t.success : t.warn,
                        16,
                        w: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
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
        const SizedBox(height: 12),
        for (var i = 0; i < _items.length; i++)
          AnimatedOpacity(
            duration: context.motion.slow,
            opacity: i < _n ? 1 : 0,
            child: SizedBox(
              height: i < _n ? 42 : 0,
              child: i < _n
                  ? Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: t.surface2,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: AppIcon.sm(_items[i].$1, color: t.ink2),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _items[i].$2,
                            overflow: TextOverflow.ellipsis,
                            style: ts(t.ink, 14),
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
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _ack ? t.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: _ack ? t.primary : t.ink3,
                        width: 2,
                      ),
                    ),
                    child: _ack
                        ? AppIcon('check', size: 18, color: t.primaryInk)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Tôi hiểu các thay đổi chưa gửi sẽ mất khi đăng xuất',
                      style: ts(t.ink, 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
      const SizedBox(height: 16),
      if (!clean) ...[
        PillButton(
          label: _busy ? 'Đang đồng bộ…' : 'Đồng bộ rồi đăng xuất',
          leading: _busy ? null : 'cloud_sync',
          onTap: _busy ? null : _sync,
        ),
        const SizedBox(height: 8),
      ],
      PillButton(
        label: clean ? 'Đăng xuất' : 'Đăng xuất, bỏ $_n thay đổi',
        kind: clean ? BtnKind.primary : BtnKind.dangerSoft,
        leading: 'logout',
        onTap: canOut
            ? () {
                setState(() => _busy = true);
                _finish();
              }
            : null,
      ),
      const SizedBox(height: 8),
      PillButton(
        label: 'Hủy',
        kind: BtnKind.text,
        onTap: _busy ? null : () => Navigator.of(context).pop(),
      ),
    ];
  }
}
