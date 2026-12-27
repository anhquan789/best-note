import 'dart:math' as math;

import '../../core/state/today.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/db/outbox_op.dart';
import '../../data/providers/auth_providers.dart' show firebaseInitErrorProvider, firebaseReadyProvider;
import '../../data/providers/sync_providers.dart';
import '../../data/sync/sync_coordinator.dart';
import '../../core/widgets/sync_text.dart';
import 'sync_widgets.dart';

/// SCR-SYNC-STATUS — trung tâm đồng bộ: trạng thái, các thay đổi đang chờ, những gì cần xem.
/// Trạng thái: chờ gửi, đang đồng bộ, đã đồng bộ, ngoại tuyến, lỗi (+ đang tải / không đọc được).
class SyncStatusPage extends ConsumerWidget {
  const SyncStatusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final status = ref.watch(syncStatusProvider);
    final queue = ref.watch(syncQueueProvider).asData?.value ?? const <OutboxOp>[];
    final now = watchToday(ref);
    // Chỉ đọc khi đã có trạng thái: chưa đăng nhập/đang tải thì không mở DB vì con số này.
    final shared = status.hasValue ? ref.watch(sharedRejectedCountProvider).asData?.value ?? 0 : 0;
    final sharedConflicts = status.hasValue ? ref.watch(sharedConflictCountProvider).asData?.value ?? 0 : 0;
    final tz = ref.watch(viewerTzProvider);

    final Widget body = status.when(
      skipLoadingOnRefresh: false,
      loading: () => const KeyedSubtree(key: ValueKey('sync-loading'), child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: context.l10n.syncStatusLoadFail,
        text: context.l10n.syncQueueLoadFailBody,
        actions: [PillButton(label: context.l10n.syncRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(syncStatusProvider))],
      ),
      data: (s) => _Content(
        status: s.withShared(rejected: shared, conflicts: sharedConflicts),
        ownRejected: s.rejected,
        queue: queue,
        now: now,
        tz: tz,
        onSync: ref.read(syncNowActionProvider),
        block: ref.watch(syncBlockProvider),
        firebaseReady: ref.watch(firebaseReadyProvider),
        firebaseInitError: ref.watch(firebaseInitErrorProvider),
        onEnable: () => ref.read(syncOptInProvider.notifier).enable(),
        onOpenConflict: () async {
          final ids = await ref.read(conflictOpIdsProvider.future);
          if (ids.isEmpty) return;
          await ref.read(syncOpOpenerProvider)(ids.first);
          if (context.mounted) context.push('/notes/sync/conflict/${ids.first}');
        },
        onOpenRejected: () async {
          final ids = await ref.read(rejectedOpIdsProvider.future);
          if (ids.isEmpty) return;
          await ref.read(syncOpOpenerProvider)(ids.first);
          if (context.mounted) context.push('/notes/sync/rejected/${ids.first}');
        },
      ),
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s2, AppTokens.s1),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.syncBack,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/notes'),
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Text(context.l10n.syncCenterTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
            ]),
          ),
          Expanded(child: SingleChildScrollView(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: body)))),
        ]),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.status, required this.queue, required this.now, required this.tz, required this.onSync, required this.onOpenConflict, required this.onOpenRejected, required this.block, required this.onEnable, required this.firebaseReady, required this.firebaseInitError, required this.ownRejected});
  final int ownRejected;

  /// Vì sao chưa đồng bộ (khi `status.mode == disabled`) và hành động "Bật đồng bộ".
  final SyncBlock block;
  final VoidCallback onEnable;

  /// Firebase đã khởi tạo chưa và lỗi khởi tạo (nếu có): để nói đúng lý do chưa có tài khoản thật.
  final bool firebaseReady;
  final String? firebaseInitError;
  final SyncStatus status;
  final List<OutboxOp> queue;
  final DateTime now;
  final String tz;
  final Future<void> Function() onSync;
  final Future<void> Function() onOpenConflict, onOpenRejected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final mode = status.mode;
    final head = syncHeadline(context.l10n, status);
    final (modeColor, icon, progress) = switch (mode) {
      SyncMode.pending => (t.warn, 'cloud', .25),
      SyncMode.syncing => (t.info, 'cloud_sync', .5),
      SyncMode.synced => (t.success, 'check', 1.0),
      SyncMode.offline => (t.warn, 'cloud_off', .08),
      SyncMode.error => (t.danger, 'alert', 1.0),
      SyncMode.disabled => (t.ink3, 'cloud_off', .0),
    };
    final action = switch (mode) {
      SyncMode.pending => PillButton(label: context.l10n.syncSyncNow, leading: 'refresh', onTap: onSync),
      SyncMode.syncing => PillButton(label: context.l10n.syncSyncingBtn, kind: BtnKind.outline),
      SyncMode.synced => PillButton(label: context.l10n.syncRecheck, kind: BtnKind.tonal, leading: 'refresh', onTap: onSync),
      SyncMode.offline => PillButton(label: context.l10n.syncWaitNetwork, kind: BtnKind.outline, leading: 'cloud_off'),
      SyncMode.error => PillButton(label: context.l10n.syncRetry, leading: 'refresh', onTap: onSync),
      // Chỉ nút "Bật đồng bộ" khi bật được ngay; cần tài khoản/đồng ý/máy chủ thì không có nút (lý do nằm ở lời giải thích).
      SyncMode.disabled => block == SyncBlock.disabled ? PillButton(key: const Key('sync-enable'), label: context.l10n.syncEnableBtn, leading: 'cloud', onTap: onEnable) : const SizedBox.shrink(),
    };
    final headText = mode == SyncMode.disabled
        ? switch (block) {
            SyncBlock.notRealAccount => firebaseReady ? context.l10n.syncHeadDisabledAccountText : context.l10n.syncHeadDisabledFirebaseText,
            SyncBlock.noConsent => context.l10n.syncHeadDisabledConsentText,
            SyncBlock.noServer => context.l10n.syncHeadDisabledNoServerText,
            _ => head.text,
          }
        : head.text;
    // Lý do kỹ thuật thật: lỗi gần nhất khi đồng bộ lỗi, hoặc lỗi khởi tạo Firebase khi chưa có tài khoản thật vì Firebase.
    final detail = mode == SyncMode.error ? status.errorDetail : (mode == SyncMode.disabled && block == SyncBlock.notRealAccount && !firebaseReady ? firebaseInitError : null);
    return Column(children: [
      const SizedBox(height: AppTokens.s4),
      Semantics(
        liveRegion: true,
        container: true,
        child: Column(children: [
          _Ring(color: modeColor, track: t.surface3, progress: progress, icon: icon, spin: mode == SyncMode.syncing),
          const SizedBox(height: AppTokens.s4),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4), child: Text(head.title, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
          Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s1, AppTokens.s5, 0), child: Text(headText, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tBody, h: 1.45))),
          if (detail != null) _ErrorDetail(detail: detail),
        ]),
      ),
      Padding(padding: const EdgeInsets.all(AppTokens.s4), child: action),
      SyncSectionHeader(context.l10n.syncWaitingSection),
      SyncGroup(children: [
        if (queue.isEmpty)
          SyncRow(icon: 'check', tone: NoteTone.ok, title: context.l10n.syncWaitingNone, subtitle: '', trailing: null)
        else
          for (final op in queue) SyncQueueRow(op: op, mode: mode),
      ]),
      if (queue.length >= syncQueueShown && status.pending > queue.length)
        Padding(key: const Key('sync-queue-more'), padding: const EdgeInsets.all(AppTokens.s4), child: Text(context.l10n.syncQueueMore(status.pending - queue.length), style: ts(t.ink3, AppTokens.tSm))),
      SyncSectionHeader(context.l10n.syncNeedsReviewSection),
      SyncGroup(children: [
        SyncRow(rowKey: 'queue', icon: 'arrow_up', tone: NoteTone.warn, title: context.l10n.syncUnsyncedQueueRow, subtitle: context.l10n.syncKeptSafeSub, trailing: SyncCount(status.pending, NoteTone.warn), onTap: () => context.push('/notes/sync/pending')),
        SyncRow(rowKey: 'conflict', icon: 'repeat', tone: NoteTone.info, title: context.l10n.syncConflictsRow, subtitle: context.l10n.syncConflictsRowSub, trailing: SyncCount(status.conflicts, NoteTone.warn), onTap: status.conflicts > 0 ? onOpenConflict : null),
        SyncRow(rowKey: 'rejected', icon: 'lock', tone: NoteTone.danger, title: context.l10n.syncRejectedTitle, subtitle: status.rejected > ownRejected ? context.l10n.syncRejectedSharedSub : context.l10n.syncRejectedRowSub, trailing: SyncCount(status.rejected, NoteTone.danger), onTap: status.rejected > 0 ? onOpenRejected : null),
      ]),
      SyncSectionHeader(context.l10n.syncOnDeviceSection),
      SyncGroup(children: [
        SyncRow(icon: 'cloud', tone: NoteTone.ok, title: context.l10n.syncViewOfflineRow, subtitle: context.l10n.syncViewOfflineSub, trailing: null),
        SyncRow(icon: 'cloud_off', tone: NoteTone.neutral, title: context.l10n.syncNeedsNetRow, subtitle: context.l10n.syncNeedsNetSub, trailing: null),
      ]),
      Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s8), child: Align(alignment: Alignment.centerLeft, child: Text(formatLastSynced(context.l10n, status.lastSyncedAt, now, tz), style: ts(t.ink3, AppTokens.tXs)))),
    ]);
  }
}

/// Khung chi tiết kỹ thuật (chọn và sao chép được) dưới lời giải thích, để biết nguyên nhân thật chứ không chỉ "Chưa đồng bộ được".
class _ErrorDetail extends StatelessWidget {
  const _ErrorDetail({required this.detail});
  final String detail;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, 0),
      child: Container(
        key: const Key('sync-error-detail'),
        width: double.infinity,
        padding: const EdgeInsets.all(AppTokens.s3),
        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.l10n.syncErrorDetailLabel, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
          const SizedBox(height: AppTokens.s1),
          SelectableText(detail, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
        ]),
      ),
    );
  }
}

/// Vòng tròn tiến trình lớn của trung tâm đồng bộ; biểu tượng xoay khi đang đồng bộ.
class _Ring extends StatefulWidget {
  const _Ring({required this.color, required this.track, required this.progress, required this.icon, required this.spin});
  final Color color, track;
  final double progress;
  final String icon;
  final bool spin;

  @override
  State<_Ring> createState() => _RingState();
}

class _RingState extends State<_Ring> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: AppMotion.spin);
  bool _reduced = false;

  void _sync() {
    final should = widget.spin && !_reduced;
    if (should && !_c.isAnimating) _c.repeat();
    if (!should && _c.isAnimating) _c.stop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(_Ring old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = AppIcon(widget.icon, size: 44, color: widget.color);
    return SizedBox(
      width: AppTokens.d176,
      height: AppTokens.d176,
      child: Stack(alignment: Alignment.center, children: [
        CustomPaint(size: const Size(176, 176), painter: _RingPainter(widget.color, widget.track, widget.progress)),
        widget.spin && !_reduced ? RotationTransition(turns: _c, child: icon) : icon,
      ]),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.color, this.track, this.progress);
  final Color color, track;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(arc, 0, math.pi * 2, false, base);
    canvas.drawArc(arc, -math.pi / 2, math.pi * 2 * progress.clamp(0.0, 1.0), false, base
      ..color = color
      ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.color != color || old.track != track || old.progress != progress;
}
