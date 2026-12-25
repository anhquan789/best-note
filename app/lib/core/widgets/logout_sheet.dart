import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/db/daos/outbox_dao.dart';
import '../../data/db/outbox_op.dart';
import '../../data/providers/auth_providers.dart';
import '../../data/providers/database_providers.dart';
import '../../data/providers/sync_providers.dart';
import '../../data/sync/sync_coordinator.dart';
import 'sync_text.dart';
import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';
import '../state/haptics.dart';
import '../../l10n/l10n.dart';
import 'sheet_parts.dart';

/// SCR-AUTH-LOGOUT — bottom sheet: nói đúng còn gì chưa gửi (hàng đợi của MỌI không gian), đồng bộ thật rồi đăng xuất, hoặc đăng xuất
/// và giữ nguyên trên máy. Đăng xuất KHÔNG xóa dữ liệu máy (Q204; chủ dự án chưa chọn xóa).
Future<void> showLogoutSheet(BuildContext context) {
  final router = GoRouter.of(context);
  final auth = ProviderScope.containerOf(context).read(authControllerProvider.notifier);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: context.tokens.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl)),
    ),
    builder: (_) => _LogoutSheet(onDone: () async {
      await auth.signOut();
      router.go('/login');
    }),
  );
}

/// Số mục chưa gửi liệt kê trong hộp thoại.
const _shownItems = 3;

class _LogoutSheet extends ConsumerStatefulWidget {
  const _LogoutSheet({required this.onDone});
  final Future<void> Function() onDone;

  @override
  ConsumerState<_LogoutSheet> createState() => _LogoutSheetState();
}

class _LogoutSheetState extends ConsumerState<_LogoutSheet> {
  OutboxCounts? _counts;
  List<OutboxOp> _items = const [];
  bool _ack = false, _busy = false, _done = false, _failed = false;

  /// Phiên chỉ trên máy không có gì để gửi đi đâu nên không đếm.
  bool get _localOnly => ref.read(syncBlockProvider) == SyncBlock.notRealAccount;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  /// Cùng nguồn đếm với Trung tâm đồng bộ: cá nhân và chờ gửi nơi khác, cộng bị từ chối và xung đột ở không gian chung.
  Future<OutboxCounts> _allCounts(OutboxDao outbox) async {
    final c = await outbox.countsWithElsewhere();
    return OutboxCounts(
      pending: c.own.pending + c.pendingElsewhere,
      conflict: c.own.conflict + await outbox.countElsewhere(OutboxStatus.conflict),
      rejected: c.own.rejected + await outbox.countRejectedElsewhere(),
    );
  }

  Future<OutboxCounts> _load() async {
    final outbox = ref.read(baseDatabaseProvider).outbox;
    final c = _localOnly ? const OutboxCounts(pending: 0, conflict: 0, rejected: 0) : await _allCounts(outbox);
    final items = c.total == 0 ? const <OutboxOp>[] : await outbox.unsentAll(limit: _shownItems);
    if (mounted) {
      setState(() {
        _counts = c;
        _items = items;
      });
    }
    return c;
  }

  void _finish() {
    ref.read(hapticsProvider).success();
    setState(() => _done = true);
    final onDone = widget.onDone;
    Timer(const Duration(milliseconds: 1300), () {
      if (mounted) Navigator.of(context).pop();
      unawaited(onDone()); // kể cả khi người dùng đã tự đóng hộp thoại: đã báo "Đã đăng xuất" thì phải đăng xuất
    });
  }

  /// Chạy lượt đồng bộ THẬT. Chỉ đăng xuất khi nó chạy được, không lỗi và không còn thao tác nào chưa lên máy chủ.
  Future<void> _sync() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    var ok = false;
    try {
      final coordinator = ref.read(syncCoordinatorProvider);
      final report = await coordinator.syncNow();
      final left = await _load();
      ok = report != null && coordinator.status.mode != SyncMode.error && left.total == 0;
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    if (ok) return _finish();
    setState(() {
      _busy = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + bottom),
      child: SingleChildScrollView(
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetGrabber(),
          const SizedBox(height: AppTokens.s3),
          if (_done) _doneView(t) else ..._main(t),
        ],
        ),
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
            width: AppTokens.d72,
            height: AppTokens.d72,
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
    final l = context.l10n;
    final c = _counts;
    final block = ref.watch(syncBlockProvider);
    final syncing = block == SyncBlock.none;
    final unsent = c?.total ?? 0;
    final review = (c?.conflict ?? 0) + (c?.rejected ?? 0);
    final lead = block == SyncBlock.notRealAccount
        ? l.logoutLocalText
        : !syncing
            ? l.logoutOffText
            : unsent == 0
                ? l.logoutCleanText
                : l.logoutDirtyText;
    final canOut = c != null && !_busy && (unsent == 0 || _ack);
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppTokens.touch,
            height: AppTokens.touch,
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
                Text(l.logoutTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
                const SizedBox(height: AppTokens.s2),
                if (c != null) Text(lead, style: ts(t.ink2, AppTokens.tSm)),
              ],
            ),
          ),
        ],
      ),
      if (unsent > 0) ...[
        const SizedBox(height: AppTokens.s4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.logoutUnsynced(unsent), style: ts(t.warn, AppTokens.tBody, w: FontWeight.w800)),
              if (review > 0) Text(l.logoutNeedsReview(review), style: ts(t.ink, AppTokens.tSm)),
              if (_busy) ...[
                const SizedBox(height: AppTokens.s2),
                LinearProgressIndicator(minHeight: AppTokens.s2, backgroundColor: t.surface2, color: t.warn),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppTokens.s3),
        for (final op in _items)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppTokens.d42),
            child: Row(
              children: [
                Container(
                  width: AppTokens.s8,
                  height: AppTokens.s8,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.d10)),
                  child: AppIcon.sm(describeOp(l, op).icon, color: t.ink2),
                ),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: Text(describeOp(l, op).title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tSm))),
              ],
            ),
          ),
        if (_failed) ...[
          const SizedBox(height: AppTokens.s2),
          Semantics(liveRegion: true, child: Text(l.logoutSyncFailed, style: ts(t.danger, AppTokens.tSm, w: FontWeight.w700))),
        ],
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _ack,
          onChanged: _busy ? null : (v) => setState(() => _ack = v ?? false),
          title: Text(l.logoutAck, style: ts(t.ink, AppTokens.tSm)),
        ),
      ] else if (_failed) ...[
        const SizedBox(height: AppTokens.s3),
        Semantics(liveRegion: true, child: Text(l.logoutSyncFailed, style: ts(t.danger, AppTokens.tSm, w: FontWeight.w700))),
      ],
      const SizedBox(height: AppTokens.s4),
      if (syncing && (c?.pending ?? 0) > 0) ...[
        PillButton(
          label: _busy ? l.logoutSyncing : l.logoutSyncAndOut,
          leading: _busy ? null : 'cloud_sync',
          onTap: _busy ? null : _sync,
        ),
        const SizedBox(height: AppTokens.s2),
      ],
      PillButton(
        label: unsent == 0 ? l.logoutSignOut : l.logoutKeepOut(unsent),
        kind: unsent == 0 ? BtnKind.primary : BtnKind.dangerSoft,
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
        label: l.logoutCancel,
        kind: BtnKind.text,
        onTap: _busy ? null : () => Navigator.of(context).pop(),
      ),
    ];
  }
}
