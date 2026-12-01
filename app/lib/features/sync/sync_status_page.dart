import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/db/outbox_op.dart';
import '../../data/providers/sync_providers.dart';
import '../../data/sync/sync_coordinator.dart';
import 'sync_text.dart';

/// SCR-SYNC-STATUS — trung tâm đồng bộ: trạng thái, các thay đổi đang chờ, những gì cần xem.
/// Trạng thái: chờ gửi, đang đồng bộ, đã đồng bộ, ngoại tuyến, lỗi (+ đang tải / không đọc được).
/// TODO: các dòng "Cần xem" chưa mở được màn chi tiết (SYNC-PENDING/CONFLICT/REJECTED làm ở các PR sau); khối "Thử các trạng thái" của prototype là công cụ demo nên không dựng.
class SyncStatusPage extends ConsumerWidget {
  const SyncStatusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final status = ref.watch(syncStatusProvider);
    final queue = ref.watch(syncQueueProvider).asData?.value ?? const <OutboxOp>[];
    final now = ref.watch(clockProvider)();
    final tz = ref.watch(viewerTzProvider);

    final Widget body = status.when(
      skipLoadingOnRefresh: false,
      loading: () => const KeyedSubtree(key: ValueKey('sync-loading'), child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: 'Chưa đọc được trạng thái đồng bộ',
        text: 'Thay đổi của bạn vẫn an toàn trên máy. Hãy thử lại sau ít giây.',
        actions: [PillButton(label: 'Thử lại', kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(syncStatusProvider))],
      ),
      data: (s) => _Content(
        status: s,
        queue: queue,
        now: now,
        tz: tz,
        onSync: ref.read(syncNowActionProvider),
        onOpenConflict: () async {
          final ids = await ref.read(conflictOpIdsProvider.future);
          if (ids.isNotEmpty && context.mounted) context.push('/notes/sync/conflict/${ids.first}');
        },
        onOpenRejected: () async {
          final ids = await ref.read(rejectedOpIdsProvider.future);
          if (ids.isNotEmpty && context.mounted) context.push('/notes/sync/rejected/${ids.first}');
        },
      ),
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
            child: Row(children: [
              Semantics(
                button: true,
                label: 'Quay lại',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/notes'),
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Text('Trung tâm đồng bộ', style: ts(t.ink, 17, w: FontWeight.w700))),
            ]),
          ),
          Expanded(child: SingleChildScrollView(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: body)))),
        ]),
      ),
    );
  }
}

(Color, Color) _toneColors(AppTokens t, NoteTone tone) => switch (tone) {
      NoteTone.neutral => (t.surface2, t.ink2),
      NoteTone.info => (t.infoSoft, t.info),
      NoteTone.warn => (t.warnSoft, t.warn),
      NoteTone.danger => (t.dangerSoft, t.danger),
      NoteTone.ok => (t.successSoft, t.success),
    };

class _Content extends StatelessWidget {
  const _Content({required this.status, required this.queue, required this.now, required this.tz, required this.onSync, required this.onOpenConflict, required this.onOpenRejected});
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
    final head = syncHeadline(status);
    final (modeColor, icon, progress) = switch (mode) {
      SyncMode.pending => (t.warn, 'cloud', .25),
      SyncMode.syncing => (t.info, 'cloud_sync', .5),
      SyncMode.synced => (t.success, 'check', 1.0),
      SyncMode.offline => (t.warn, 'cloud_off', .08),
      SyncMode.error => (t.danger, 'alert', 1.0),
    };
    final action = switch (mode) {
      SyncMode.pending => PillButton(label: 'Đồng bộ ngay', leading: 'refresh', onTap: onSync),
      SyncMode.syncing => const PillButton(label: 'Đang đồng bộ…', kind: BtnKind.outline),
      SyncMode.synced => PillButton(label: 'Kiểm tra lại', kind: BtnKind.tonal, leading: 'refresh', onTap: onSync),
      SyncMode.offline => const PillButton(label: 'Chờ có mạng', kind: BtnKind.outline, leading: 'cloud_off'),
      SyncMode.error => PillButton(label: 'Thử lại', leading: 'refresh', onTap: onSync),
    };
    return Column(children: [
      const SizedBox(height: 16),
      Semantics(
        liveRegion: true,
        container: true,
        child: Column(children: [
          _Ring(color: modeColor, track: t.surface3, progress: progress, icon: icon, spin: mode == SyncMode.syncing),
          const SizedBox(height: 16),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(head.title, textAlign: TextAlign.center, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.25))),
          Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 0), child: Text(head.text, textAlign: TextAlign.center, style: ts(t.ink2, 16, h: 1.45))),
        ]),
      ),
      Padding(padding: const EdgeInsets.all(16), child: action),
      _Header('Thay đổi đang chờ'),
      _Group(children: [
        if (queue.isEmpty)
          _Row(icon: 'check', tone: NoteTone.ok, title: 'Không có thay đổi nào đang chờ', subtitle: '', trailing: null)
        else
          for (final op in queue) _QueueRow(op: op, mode: mode),
      ]),
      _Header('Cần xem'),
      _Group(children: [
        _Row(rowKey: 'queue', icon: 'arrow_up', tone: NoteTone.warn, title: 'Hàng đợi chưa đồng bộ', subtitle: 'Giữ an toàn trên máy', trailing: _Count(status.pending, NoteTone.warn)),
        _Row(rowKey: 'conflict', icon: 'repeat', tone: NoteTone.info, title: 'Xung đột cần gộp', subtitle: 'Gộp để không mất chữ nào', trailing: _Count(status.conflicts, NoteTone.warn), onTap: status.conflicts > 0 ? onOpenConflict : null),
        _Row(rowKey: 'rejected', icon: 'lock', tone: NoteTone.danger, title: 'Thay đổi bị từ chối', subtitle: 'Thường do hết quyền sửa', trailing: _Count(status.rejected, NoteTone.danger), onTap: status.rejected > 0 ? onOpenRejected : null),
      ]),
      _Header('Dữ liệu trên máy'),
      const _Group(children: [
        _Row(icon: 'cloud', tone: NoteTone.ok, title: 'Xem được khi ngoại tuyến', subtitle: 'Ghi chú và lịch đã lưu trên máy', trailing: null),
        _Row(icon: 'cloud_off', tone: NoteTone.neutral, title: 'Thao tác cần mạng', subtitle: 'Biết trước việc nào làm được ngay', trailing: null),
      ]),
      Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 32), child: Align(alignment: Alignment.centerLeft, child: Text(formatLastSynced(status.lastSyncedAt, now, tz), style: ts(t.ink3, 12)))),
    ]);
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Align(alignment: Alignment.centerLeft, child: Text(text.toUpperCase(), style: ts(t.ink3, 12, w: FontWeight.w700, ls: .72))),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      child: Column(children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) Divider(height: 1, thickness: 1, color: t.line), children[i]],
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({this.rowKey, required this.icon, required this.tone, required this.title, required this.subtitle, required this.trailing, this.onTap});
  final String? rowKey;
  final String icon, title, subtitle;
  final NoteTone tone;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg) = _toneColors(t, tone);
    final row = ConstrainedBox(
      key: rowKey == null ? null : ValueKey('sync-row-$rowKey'),
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Container(width: 40, height: 40, alignment: Alignment.center, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: AppIcon(icon, color: fg)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, 16, w: FontWeight.w600)),
              if (subtitle.isNotEmpty) Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink3, 14)),
            ]),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          if (onTap != null) ...[const SizedBox(width: 4), AppIcon('chevron_r', color: t.ink3)],
        ]),
      ),
    );
    return onTap == null ? row : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: row);
  }
}

class _Count extends StatelessWidget {
  const _Count(this.n, this.tone);
  final int n;
  final NoteTone tone;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg) = n == 0 ? (t.surface2, t.ink2) : _toneColors(t, tone);
    return Container(
      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Text('$n', style: ts(fg, 12, w: FontWeight.w800, h: 1)),
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({required this.op, required this.mode});
  final OutboxOp op;
  final SyncMode mode;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final d = describeOp(op);
    final (label, tone, chipIcon) = switch (mode) {
      SyncMode.syncing => ('Đang gửi', NoteTone.info, 'refresh'),
      SyncMode.error => ('Lỗi · sẽ thử lại', NoteTone.danger, 'alert'),
      _ => ('Chờ gửi', NoteTone.warn, 'clock'),
    };
    final (bg, fg) = _toneColors(t, tone);
    return _Row(
      icon: d.icon,
      tone: d.tone,
      title: d.title,
      subtitle: d.subtitle,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          AppIcon.sm(chipIcon, color: fg),
          const SizedBox(width: 4),
          Text(label, style: ts(fg, 12, w: FontWeight.w700, h: 1.3)),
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
      width: 176,
      height: 176,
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
