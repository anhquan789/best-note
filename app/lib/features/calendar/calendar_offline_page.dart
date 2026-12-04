import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/calendar/offline_queue.dart';
import '../../data/db/outbox_op.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/providers/sync_providers.dart';
import '../../data/sync/sync_coordinator.dart';
import 'calendar_offline_strings.dart';
import 'quick_event_sheet.dart';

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
    final items = offlineItems(queue, titleOf: (id) => calendar?.eventById(id)?.title ?? '', fallbackTitle: CalendarOfflineStrings.deletedFallback);
    final waiting = items.where((i) => i.state == OfflineItemState.waiting).length;
    final rejected = items.where((i) => i.state == OfflineItemState.rejected).firstOrNull;
    final syncing = status?.mode == SyncMode.syncing;

    final String pill, hint;
    final String icon;
    final Color fg, bg;
    if (syncing) {
      (pill, hint, icon, fg, bg) = (CalendarOfflineStrings.syncing, CalendarOfflineStrings.syncingHint, 'refresh', t.info, t.infoSoft);
    } else if (offline) {
      (pill, hint, icon, fg, bg) = (CalendarOfflineStrings.offlinePill(waiting), CalendarOfflineStrings.offlineHint, 'cloud_off', t.warn, t.warnSoft);
    } else if (waiting > 0) {
      (pill, hint, icon, fg, bg) = (CalendarOfflineStrings.pendingPill(waiting), CalendarOfflineStrings.syncingHint, 'cloud_sync', t.warn, t.warnSoft);
    } else {
      (pill, hint, icon, fg, bg) = (CalendarOfflineStrings.allSynced, CalendarOfflineStrings.okHint, 'check', t.success, t.successSoft);
    }

    Widget syncButton() {
      if (syncing) return const PillButton(label: CalendarOfflineStrings.sending, kind: BtnKind.outline);
      if (offline) return const PillButton(label: CalendarOfflineStrings.waitNetwork, kind: BtnKind.outline, leading: 'cloud_off');
      return PillButton(label: CalendarOfflineStrings.syncNow, leading: 'refresh', onTap: () => ref.read(syncNowActionProvider)());
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
            child: Row(children: [
              _IconBtn(icon: 'arrow_left', label: CalendarOfflineStrings.back, onTap: () => context.canPop() ? context.pop() : context.go('/calendar')),
              Expanded(child: Semantics(header: true, child: Text(CalendarOfflineStrings.title, style: ts(t.ink, 20, w: FontWeight.w800)))),
              _IconBtn(icon: 'cloud_sync', label: CalendarOfflineStrings.queue, onTap: () => context.push('/notes/sync/pending')),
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
                        Text(pill, style: ts(fg, 16, w: FontWeight.w800, h: 1.3)),
                        Text(hint, style: ts(fg, 12, h: 1.4)),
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
                  Expanded(child: Text(CalendarOfflineStrings.cache(calendar.from, calendar.to), style: ts(t.ink3, 12, h: 1.45))),
                ]),
              ],
              const SizedBox(height: AppTokens.s3),
              if (items.isEmpty)
                Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s4), child: Text(CalendarOfflineStrings.empty, textAlign: TextAlign.center, style: ts(t.ink3, 14)))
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
              if (rejected != null) ...[
                const SizedBox(height: AppTokens.s3),
                NoteBox(tone: NoteTone.danger, icon: 'alert', text: '${rejected.title}\n${CalendarOfflineStrings.rejected(rejected.error)}'),
              ],
              const SizedBox(height: AppTokens.s4),
              if (canEdit) ...[
                PillButton(label: CalendarOfflineStrings.create, kind: BtnKind.tonal, leading: 'plus', onTap: () => showQuickEvent(context, day: DateUtils.dateOnly(ref.read(clockProvider)()))),
                const SizedBox(height: AppTokens.s3),
              ],
              syncButton(),
              if (!canEdit) Padding(padding: const EdgeInsets.only(top: AppTokens.s3), child: Text(CalendarOfflineStrings.viewOnly, style: ts(t.ink3, 12, h: 1.45))),
              Padding(padding: const EdgeInsets.only(top: AppTokens.s4), child: Text(CalendarOfflineStrings.foot, style: ts(t.ink3, 12, h: 1.45))),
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
    final hm = '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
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
              Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, 16, w: FontWeight.w600, h: 1.4)),
              Text(CalendarOfflineStrings.kind(item.kind, hm), style: ts(t.ink3, 14, h: 1.4)),
            ]),
          ),
          const SizedBox(width: AppTokens.s2),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.s1),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Text(CalendarOfflineStrings.state(item.state), style: ts(fg, 12, w: FontWeight.w700)),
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
      excludeSemantics: true,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink)))),
    );
  }
}
