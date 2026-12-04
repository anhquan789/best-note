import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/need_network_sheet.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/gcal/gcal.dart';
import '../../data/providers/gcal_providers.dart';
import 'gcal_page.dart' show GcalUnavailable;
import 'gcal_strings.dart';
import 'gcal_widgets.dart';

/// SCR-GCAL-OVERLAY (Gói WP-17) — Lịch có lớp Google: sự kiện Google CHỈ ĐỌC (huy hiệu G, không sửa/xóa), chỉ chủ tài khoản thấy,
/// bật/tắt lớp, làm mới, đường vào quản lý kết nối. Kết nối hỏng thì có banner "có thể đã cũ".
class GcalOverlayPage extends ConsumerWidget {
  const GcalOverlayPage({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    if (ref.read(offlineProvider)) {
      await showNeedNetworkSheet(context, verb: GcalStrings.refreshVerb);
      return;
    }
    try {
      await ref.read(gcalProvider.notifier).refresh();
    } on GcalActionException {
      if (context.mounted) {
        await showNeedNetworkSheet(context, verb: GcalStrings.refreshVerb);
      }
    }
  }

  void _detail(
    BuildContext context,
    ExternalEvent e,
    GcalCalendar? cal,
    String tz,
  ) {
    showEventSheet<void>(context, (ctx) {
      final t = ctx.tokens;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: Column(
            key: const Key('gcal-ev-detail'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const GBadge(),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        e.title,
                        style: ts(
                          t.ink,
                          AppTokens.tXl,
                          w: FontWeight.w800,
                          h: 1.25,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.s3),
              Text(_when(e, tz), style: ts(t.ink2, AppTokens.tBody)),
              if (e.location.isNotEmpty)
                Text(e.location, style: ts(t.ink2, AppTokens.tBody)),
              if (cal != null) Text(cal.name, style: ts(t.ink3, AppTokens.tSm)),
              const SizedBox(height: AppTokens.s3),
              const NoteBox(
                tone: NoteTone.info,
                icon: 'lock',
                text: GcalStrings.detailReadOnly,
              ),
              const SizedBox(height: AppTokens.s4),
              PillButton(
                label: GcalStrings.close,
                kind: BtnKind.tonal,
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      );
    });
  }

  static String _when(ExternalEvent e, String tz) {
    if (e.allDay) {
      return '${GcalStrings.dayLabel(e.startUtc)} · ${GcalStrings.allDay}';
    }
    final a = wallTime(e.startUtc, tz), b = wallTime(e.endUtc, tz);
    return '${GcalStrings.dayLabel(a)} · ${GcalStrings.hm(a)}–${GcalStrings.hm(b)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final s = ref.watch(gcalProvider);
    final available = ref.watch(gcalGatewayProvider) != null;
    final tz = ref.watch(viewerTzProvider);
    final now = ref.watch(clockProvider)().toUtc();
    final events = overlayEvents(
      s,
      from: now.subtract(const Duration(days: 1)),
      to: now.add(const Duration(days: 60)),
    );
    final calOf = {for (final c in s.calendars) c.id: c};
    final n = ref.read(gcalProvider.notifier);

    final days = <String, List<ExternalEvent>>{};
    for (final e in events) {
      final d = e.allDay ? e.startUtc : wallTime(e.startUtc, tz);
      days.putIfAbsent(GcalStrings.dayLabel(d), () => []).add(e);
    }

    final List<Widget> body;
    if (!available) {
      body = const [GcalUnavailable()];
    } else if (s.status == GcalStatus.disconnected) {
      body = [
        StateBlock(
          art: const ToneArt(icon: 'calendar', tone: NoteTone.neutral),
          title: GcalStrings.overlayConnectTitle,
          text: GcalStrings.overlayConnectText,
          actions: [
            KeyedSubtree(
              key: const Key('gcal-overlay-connect'),
              child: PillButton(
                label: GcalStrings.connect,
                onTap: () => context.push('/settings/gcal'),
              ),
            ),
          ],
        ),
      ];
    } else {
      body = [
        if (isStale(s))
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.s3),
            child: Semantics(
              button: true,
              child: InkWell(
                key: const Key('gcal-stale-banner'),
                borderRadius: BorderRadius.circular(AppTokens.rLg),
                onTap: () => context.push('/settings/gcal'),
                child: Container(
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  padding: const EdgeInsets.all(AppTokens.s3),
                  decoration: BoxDecoration(
                    color: t.warnSoft,
                    borderRadius: BorderRadius.circular(AppTokens.rLg),
                  ),
                  child: Row(
                    children: [
                      AppIcon('alert', color: t.warn),
                      const SizedBox(width: AppTokens.s3),
                      Expanded(
                        child: Text(
                          GcalStrings.staleBanner,
                          style: ts(
                            t.warn,
                            AppTokens.tSm,
                            w: FontWeight.w700,
                            h: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        GcalCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon('lock', color: t.ink2),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      GcalStrings.whoSees,
                      style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800),
                    ),
                    Text(
                      GcalStrings.whoSeesText,
                      style: ts(t.ink2, AppTokens.tSm, h: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.s3),
        GcalCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.s4,
            vertical: AppTokens.s1,
          ),
          child: GcalSwitchRow(
            id: 'gcal-layer',
            title: GcalStrings.layerTitle,
            hint: GcalStrings.layerHint,
            value: s.layerVisible,
            onChanged: n.setLayerVisible,
          ),
        ),
        const SizedBox(height: AppTokens.s3),
        if (!s.layerVisible)
          const NoteBox(
            tone: NoteTone.neutral,
            icon: 'eye',
            text: '${GcalStrings.layerOff}\n${GcalStrings.layerOffText}',
          )
        else if (isStale(s) && s.hideStale)
          const NoteBox(
            tone: NoteTone.neutral,
            icon: 'eye',
            text: GcalStrings.staleHidden,
          )
        else if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTokens.s4),
            child: Text(
              GcalStrings.emptyEvents,
              textAlign: TextAlign.center,
              style: ts(t.ink3, AppTokens.tBody),
            ),
          )
        else
          for (final entry in days.entries) ...[
            GcalHead(entry.key),
            GcalCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < entry.value.length; i++) ...[
                    if (i > 0) Divider(height: 1, color: t.line),
                    _EventRow(
                      event: entry.value[i],
                      calendar: calOf[entry.value[i].calendarId],
                      tz: tz,
                      faded: isStale(s),
                      onTap: () => _detail(
                        context,
                        entry.value[i],
                        calOf[entry.value[i].calendarId],
                        tz,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        const SizedBox(height: AppTokens.s5),
        KeyedSubtree(
          key: const Key('gcal-refresh'),
          child: PillButton(
            label: GcalStrings.refresh,
            kind: BtnKind.tonal,
            leading: 'refresh',
            onTap: () => _refresh(context, ref),
          ),
        ),
        const SizedBox(height: AppTokens.s2),
        KeyedSubtree(
          key: const Key('gcal-manage'),
          child: PillButton(
            label: GcalStrings.manage,
            kind: BtnKind.text,
            onTap: () => context.push('/settings/gcal'),
          ),
        ),
      ];
    }
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(
        title: GcalStrings.overlayTitle,
        backLabel: GcalStrings.back,
        fallbackRoute: '/calendar',
        children: [
          KeyedSubtree(
            key: const Key('gcal-overlay'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: body,
            ),
          ),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({
    required this.event,
    required this.calendar,
    required this.tz,
    required this.faded,
    required this.onTap,
  });
  final ExternalEvent event;
  final GcalCalendar? calendar;
  final String tz;
  final bool faded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color =
        t.eventColors[(calendar?.colorIndex ?? 0) % t.eventColors.length];
    return Opacity(
      opacity: faded ? 0.6 : 1,
      child: InkWell(
        key: Key('gcal-ev-${event.id}'),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.s4,
            vertical: AppTokens.s3,
          ),
          child: Row(
            children: [
              Container(
                width: AppTokens.s1,
                height: AppTokens.s8,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppTokens.s1),
                ),
              ),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: ts(
                        t.ink,
                        AppTokens.tBody,
                        w: FontWeight.w700,
                        h: 1.3,
                      ),
                    ),
                    Text(_sub(), style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.s2),
              const GBadge(size: AppTokens.s6),
            ],
          ),
        ),
      ),
    );
  }

  String _sub() {
    final when = event.allDay
        ? GcalStrings.allDay
        : '${GcalStrings.hm(wallTime(event.startUtc, tz))}–${GcalStrings.hm(wallTime(event.endUtc, tz))}';
    return calendar == null ? when : '$when · ${calendar!.name}';
  }
}
