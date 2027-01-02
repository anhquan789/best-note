import '../../core/state/today.dart';
import '../../l10n/formats.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/sync_text.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/calendar/offline_queue.dart';
import '../../data/db/outbox_op.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/providers/sync_providers.dart';
import '../../data/sync/sync_coordinator.dart';
import 'quick_event_sheet.dart';
import '../../l10n/l10n.dart';
import 'calendar_l10n.dart';

/// SCR-CAL-OFFLINE (Gói WP-08) — Lịch khi ngoại tuyến: trạng thái đồng bộ, phạm vi dữ liệu đã tải, các thay đổi lịch đang chờ gửi
/// (chờ / cần gộp / bị từ chối), tạo sự kiện khi ngoại tuyến (editor+), đồng bộ ngay khi có mạng. Dữ liệu từ hàng đợi gửi thật.
class CalendarOfflinePage extends ConsumerWidget {
  const CalendarOfflinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final status = ref.watch(syncStatusProvider).asData?.value;
    final calendar = ref.watch(calendarProvider).asData?.value;
    final queue = ref.watch(syncQueueProvider).asData?.value ?? const <OutboxOp>[];
    final items = offlineItems(queue, titleOf: (id) => calendar?.eventById(id)?.title ?? '', colorOf: (id) => calendar?.eventById(id)?.colorIndex, fallbackTitle: context.l10n.calOfflineDeletedFallback);
    final shown = items.where((i) => i.state == OfflineItemState.waiting).length;
    // Danh sách có thể bị cắt (Q363): khi đó số đang chờ lấy từ phép đếm trên cả hàng đợi.
    final total = shown >= syncQueueShown ? ref.watch(syncPendingEventsProvider).asData?.value ?? shown : shown;
    final waiting = total > shown ? total : shown;
    final rejected = items.where((i) => i.state == OfflineItemState.rejected).firstOrNull;
    final syncing = status?.mode == SyncMode.syncing;

    final block = ref.watch(syncBlockProvider);
    final truth = syncPill(context.l10n, block: block, status: status, offline: offline);
    final String pill, hint;
    final String icon;
    final Color fg, bg;
    if (syncing) {
      (pill, hint, icon, fg, bg) = (context.l10n.calOfflineSyncing, context.l10n.calOfflineSyncingHint, 'refresh', t.info, t.infoSoft);
    } else if (offline) {
      (pill, hint, icon, fg, bg) = (context.l10n.calOfflineOfflinePill(waiting), offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.calOfflineOfflineHint), 'cloud_off', t.warn, t.warnSoft);
    } else if (waiting > 0) {
      (pill, hint, icon, fg, bg) = (context.l10n.calOfflinePendingPill(waiting), context.l10n.calOfflineSyncingHint, 'cloud_sync', t.warn, t.warnSoft);
    } else if (truth != null && truth.tone != SyncPillTone.ok) {
      // Chưa đồng bộ được, lỗi, còn mục cần xem hoặc chưa đồng bộ lần nào: không ghi "đã đồng bộ xong" (#626).
      final why = block != SyncBlock.none ? context.l10n.syncHeadDisabledText : (status == null ? '' : syncHeadline(context.l10n, status).text);
      (pill, hint, icon, fg, bg) = (truth.text, why, 'cloud_off', t.warn, t.warnSoft);
    } else {
      (pill, hint, icon, fg, bg) = (context.l10n.calOfflineAllSynced, context.l10n.calOfflineOkHint, 'check', t.success, t.successSoft);
    }

    Widget syncButton() {
      if (syncing) return PillButton(label: context.l10n.calOfflineSending, kind: BtnKind.outline);
      if (block != SyncBlock.none) return PillButton(label: context.l10n.syncHeadDisabled, kind: BtnKind.outline, leading: 'cloud_off');
      if (offline) return PillButton(label: context.l10n.calOfflineWaitNetwork, kind: BtnKind.outline, leading: 'cloud_off');
      return PillButton(label: context.l10n.calOfflineSyncNow, leading: 'refresh', onTap: () => ref.read(syncNowActionProvider)());
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
            child: Row(children: [
              _IconBtn(icon: 'arrow_left', label: context.l10n.calOfflineBack, onTap: () => context.canPop() ? context.pop() : context.go('/calendar')),
              Expanded(child: Semantics(header: true, child: Text(context.l10n.calOfflineTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800)))),
              _IconBtn(icon: 'cloud_sync', label: context.l10n.calOfflineQueue, onTap: () => context.push('/notes/sync/pending')),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s8), children: [
              Semantics(
                liveRegion: true,
                container: true,
                child: Container(
                  padding: const EdgeInsets.all(AppTokens.s4),
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rLg)),
                  child: Row(children: [
                    AppIcon(icon, color: fg),
                    const SizedBox(width: AppTokens.s3),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(pill, style: ts(fg, AppTokens.tBody, w: FontWeight.w800, h: 1.3)),
                        Text(hint, style: ts(fg, AppTokens.tXs, h: 1.4)),
                      ]),
                    ),
                  ]),
                ),
              ),
              if (calendar != null) ...[
                const SizedBox(height: AppTokens.s3),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  AppIcon.sm('info', color: t.ink3),
                  const SizedBox(width: AppTokens.s2),
                  Expanded(child: Text(calendar.local ? context.l10n.calOfflineAll : context.l10n.offlineCache(calendar.from, calendar.to), style: ts(t.ink3, AppTokens.tXs, h: 1.45))),
                ]),
              ],
              const SizedBox(height: AppTokens.s3),
              if (items.isEmpty)
                Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s4), child: Text(context.l10n.calOfflineEmpty, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tSm)))
              else
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
                  child: Column(children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                      _Row(item: items[i]),
                    ],
                  ]),
                ),
              if (waiting > shown)
                Padding(key: const Key('sync-queue-more'), padding: const EdgeInsets.all(AppTokens.s4), child: Text(context.l10n.syncQueueMore(waiting - shown), style: ts(t.ink3, AppTokens.tSm))),
              if (rejected != null) ...[
                const SizedBox(height: AppTokens.s3),
                NoteBox(tone: NoteTone.danger, icon: 'alert', text: '${rejected.title}\n${context.l10n.offlineRejected(rejected.error)}'),
              ],
              const SizedBox(height: AppTokens.s4),
              if (canEdit) ...[
                PillButton(label: context.l10n.calOfflineCreate, kind: BtnKind.tonal, leading: 'plus', onTap: () => showQuickEvent(context, day: readViewerToday(ref))),
                const SizedBox(height: AppTokens.s3),
              ],
              syncButton(),
              if (!canEdit) Padding(padding: const EdgeInsets.only(top: AppTokens.s3), child: Text(context.l10n.calOfflineViewOnly, style: ts(t.ink3, AppTokens.tXs, h: 1.45))),
              Padding(padding: const EdgeInsets.only(top: AppTokens.s4), child: Text(context.l10n.calOfflineFoot, style: ts(t.ink3, AppTokens.tXs, h: 1.45))),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item});
  final OfflineItem item;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final local = item.at.toLocal();
    final hm = formatClock(context.l10n.localeName, local.hour, local.minute);
    final (Color fg, Color bg) = switch (item.state) {
      OfflineItemState.waiting => (t.warn, t.warnSoft),
      OfflineItemState.conflict => (t.info, t.infoSoft),
      OfflineItemState.rejected => (t.danger, t.dangerSoft),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(width: AppTokens.s1, decoration: BoxDecoration(color: palette[item.colorIndex % palette.length], borderRadius: BorderRadius.circular(AppTokens.rGrab))),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600, h: 1.4)),
              Text(context.l10n.offlineKind(item.kind, hm), style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
            ]),
          ),
          const SizedBox(width: AppTokens.s2),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.s1),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Text(context.l10n.offlineState(item.state), style: ts(fg, AppTokens.tXs, w: FontWeight.w700)),
            ),
          ),
        ]),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink)))),
    );
  }
}
