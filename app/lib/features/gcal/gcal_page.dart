import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/gcal/gcal.dart';
import '../../data/providers/gcal_providers.dart';
import 'gcal_strings.dart';
import 'gcal_widgets.dart';

/// SCR-GCAL-CONNECT và SCR-GCAL-ERROR (Gói WP-17) — kết nối Lịch Google CHỈ ĐỌC, chọn lịch, và xử lý hết hạn/thu hồi/Google lỗi.
/// Một route, đổi theo trạng thái kết nối. Release chưa có cổng thật nên báo "chưa khả dụng".
class GcalPage extends ConsumerStatefulWidget {
  const GcalPage({super.key});

  @override
  ConsumerState<GcalPage> createState() => _GcalPageState();
}

class _GcalPageState extends ConsumerState<GcalPage> {
  GcalActionError? _err;
  bool _busy = false;

  Future<void> _run(Future<void> Function() f) async {
    if (_busy) return;
    setState(() => _busy = true);
    GcalActionError? err;
    try {
      await f();
    } on GcalActionException catch (e) {
      err = e.error;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _err = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(gcalProvider);
    final available = ref.watch(gcalGatewayProvider) != null;
    final offline = ref.watch(offlineProvider);
    final n = ref.read(gcalProvider.notifier);
    final List<Widget> body;
    if (!available) {
      body = [_Unavailable()];
    } else if (s.status == GcalStatus.disconnected) {
      body = switch (_err) {
        GcalActionError.cancelled => _cancelled(onRetry: () => _run(n.connect)),
        GcalActionError.blocked => _blocked(onRetry: () => _run(n.connect)),
        _ => _intro(offline: offline, onConnect: () => _run(n.connect)),
      };
    } else if (s.status == GcalStatus.connected) {
      body = _connected(s);
    } else {
      body = _error(s, offline: offline);
    }
    final title =
        !available ||
            s.status == GcalStatus.disconnected ||
            s.status == GcalStatus.connected
        ? context.gs.settingsTitle
        : context.gs.errorScreenTitle;
    return Scaffold(
      backgroundColor: context.tokens.bg,
      body: SubpageScaffold(
        title: title,
        backLabel: context.gs.back,
        children: body,
      ),
    );
  }

  List<Widget> _intro({
    required bool offline,
    required VoidCallback onConnect,
  }) {
    final t = context.tokens;
    final failed =
        _err == GcalActionError.failed || _err == GcalActionError.needsNetwork;
    return [
      Column(
        key: const Key('gcal-intro'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const GBadge(size: AppTokens.touchLg),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Text(
                  context.gs.oneWay,
                  style: ts(t.ink2, AppTokens.tSm, h: 1.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s4),
          Semantics(
            header: true,
            child: Text(
              context.gs.introTitle,
              style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25),
            ),
          ),
          const SizedBox(height: AppTokens.s2),
          Text(
            context.gs.introText,
            style: ts(t.ink2, AppTokens.tBody, h: 1.5),
          ),
          GcalHead(context.gs.stepsHead),
          GcalCard(
            child: Column(
              children: [
                for (var i = 0; i < context.gs.steps.length; i++)
                  GcalPoint(
                    leadingText: '${i + 1}',
                    title: context.gs.steps[i].$1,
                    text: context.gs.steps[i].$2,
                  ),
              ],
            ),
          ),
          GcalHead(context.gs.willHead),
          GcalCard(
            child: Column(
              children: [for (final w in context.gs.will) GcalPoint(title: w)],
            ),
          ),
          GcalHead(context.gs.willNotHead),
          GcalCard(
            child: Column(
              children: [
                for (final w in context.gs.willNot)
                  GcalPoint(title: w, icon: 'x'),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.s3),
          Text(context.gs.scopeNote, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s4),
          if (offline)
            Padding(
              padding: EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(
                tone: NoteTone.warn,
                icon: 'cloud_off',
                text: context.gs.needNetConnect,
              ),
            ),
          if (failed)
            Padding(
              padding: EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(
                key: Key('gcal-connect-failed'),
                tone: NoteTone.danger,
                icon: 'alert',
                text: context.gs.connectFailed,
              ),
            ),
          KeyedSubtree(
            key: const Key('gcal-connect'),
            child: PillButton(
              label: context.gs.continueGoogle,
              onTap: offline || _busy ? null : onConnect,
            ),
          ),
          const SizedBox(height: AppTokens.s2),
          KeyedSubtree(
            key: const Key('gcal-later'),
            child: PillButton(
              label: context.gs.later,
              kind: BtnKind.text,
              onTap: () => context.go('/settings'),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _cancelled({required VoidCallback onRetry}) => [
    StateBlock(
      key: const Key('gcal-cancelled'),
      art: const ToneArt(icon: 'calendar', tone: NoteTone.neutral),
      title: context.gs.cancelledTitle,
      text: context.gs.cancelledText,
      actions: [
        KeyedSubtree(
          key: const Key('gcal-retry'),
          child: PillButton(
            label: context.gs.retry,
            onTap: _busy ? null : onRetry,
          ),
        ),
        KeyedSubtree(
          key: const Key('gcal-later'),
          child: PillButton(
            label: context.gs.later,
            kind: BtnKind.text,
            onTap: () => context.go('/settings'),
          ),
        ),
      ],
    ),
  ];

  List<Widget> _blocked({required VoidCallback onRetry}) {
    final t = context.tokens;
    return [
      StateBlock(
        key: const Key('gcal-blocked'),
        art: const ToneArt(icon: 'lock', tone: NoteTone.warn),
        title: context.gs.blockedTitle,
        text: context.gs.blockedText,
        actions: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.s2),
            child: Text(
              context.gs.blockedHint,
              textAlign: TextAlign.center,
              style: ts(t.ink3, AppTokens.tSm, h: 1.4),
            ),
          ),
          KeyedSubtree(
            key: const Key('gcal-retry'),
            child: PillButton(
              label: context.gs.otherAccount,
              onTap: _busy ? null : onRetry,
            ),
          ),
          KeyedSubtree(
            key: const Key('gcal-later'),
            child: PillButton(
              label: context.gs.later,
              kind: BtnKind.text,
              onTap: () => context.go('/settings'),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _connected(GcalState s) {
    final t = context.tokens;
    final n = ref.read(gcalProvider.notifier);
    return [
      Column(
        key: const Key('gcal-connected'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GcalCard(
            child: Row(
              children: [
                const GBadge(size: AppTokens.touchLg),
                const SizedBox(width: AppTokens.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.gs.connectedTitle,
                        style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700),
                      ),
                      Text(
                        s.account?.email ?? '',
                        style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          GcalHead(context.gs.pickHead),
          GcalCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.s4,
              vertical: AppTokens.s2,
            ),
            child: Column(
              children: [
                for (var i = 0; i < s.calendars.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: t.line),
                  GcalSwitchRow(
                    id: 'gcal-cal-${s.calendars[i].id}',
                    title: s.calendars[i].name,
                    value: s.calendars[i].selected,
                    onChanged: (_) => n.toggleCalendar(s.calendars[i].id),
                    leading: Container(
                      width: AppTokens.s3,
                      height: AppTokens.s3,
                      decoration: BoxDecoration(
                        color:
                            t.eventColors[s.calendars[i].colorIndex %
                                t.eventColors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTokens.s2),
          Text(context.gs.pickHint, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s3),
          NoteBox(
            tone: NoteTone.info,
            icon: 'lock',
            text: context.gs.onlyMe,
          ),
          const SizedBox(height: AppTokens.s4),
          KeyedSubtree(
            key: const Key('gcal-open-calendar'),
            child: PillButton(
              label: context.gs.viewOnCalendar,
              leading: 'calendar',
              onTap: () => context.push('/calendar/google'),
            ),
          ),
          const SizedBox(height: AppTokens.s2),
          KeyedSubtree(
            key: const Key('gcal-manage-disconnect'),
            child: PillButton(
              label: context.gs.disconnectLink,
              kind: BtnKind.dangerSoft,
              onTap: () => context.push('/settings/gcal/disconnect'),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _error(GcalState s, {required bool offline}) {
    final t = context.tokens;
    final n = ref.read(gcalProvider.notifier);
    return [
      Column(
        key: const Key('gcal-error'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GcalCard(
            tint: t.warnSoft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIcon('alert', color: t.warn),
                const SizedBox(width: AppTokens.s3),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.gs.errorTitle(s.status),
                          style: ts(
                            t.warn,
                            AppTokens.tBody,
                            w: FontWeight.w800,
                            h: 1.3,
                          ),
                        ),
                        Text(
                          context.gs.errorText(s.status),
                          style: ts(t.warn, AppTokens.tSm, h: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.s3),
          NoteBox(
            tone: NoteTone.ok,
            icon: 'check',
            text: context.gs.workspaceOk,
          ),
          const SizedBox(height: AppTokens.s3),
          GcalCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.s4,
              vertical: AppTokens.s2,
            ),
            child: GcalSwitchRow(
              id: 'gcal-hide-stale',
              title: context.gs.hideStale,
              hint: context.gs.hideStaleHint,
              value: s.hideStale,
              onChanged: n.setHideStale,
            ),
          ),
          const SizedBox(height: AppTokens.s4),
          if (_err != null && _err != GcalActionError.needsNetwork)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(
                tone: NoteTone.danger,
                icon: 'alert',
                text: context.gs.reconnectFailed,
              ),
            ),
          Text(
            context.gs.reconnectHint,
            style: ts(t.ink2, AppTokens.tSm, h: 1.45),
          ),
          const SizedBox(height: AppTokens.s3),
          if (offline)
            Padding(
              padding: EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(
                tone: NoteTone.warn,
                icon: 'cloud_off',
                text: context.gs.needNetReconnect,
              ),
            ),
          KeyedSubtree(
            key: const Key('gcal-reconnect'),
            child: PillButton(
              label: context.gs.reconnect,
              leading: 'refresh',
              onTap: offline || _busy ? null : () => _run(n.reconnect),
            ),
          ),
          const SizedBox(height: AppTokens.s2),
          KeyedSubtree(
            key: const Key('gcal-to-calendar'),
            child: PillButton(
              label: context.gs.toCalendar,
              kind: BtnKind.tonal,
              onTap: () => context.go('/calendar'),
            ),
          ),
          const SizedBox(height: AppTokens.s2),
          KeyedSubtree(
            key: const Key('gcal-disconnect-link'),
            child: PillButton(
              label: context.gs.dropIt,
              kind: BtnKind.dangerSoft,
              onTap: () => context.push('/settings/gcal/disconnect'),
            ),
          ),
        ],
      ),
    ];
  }
}

class _Unavailable extends StatelessWidget {
  @override
  Widget build(BuildContext context) => StateBlock(
    key: Key('gcal-unavailable'),
    art: ToneArt(icon: 'cloud_off', tone: NoteTone.neutral),
    title: context.gs.unavailableTitle,
    text: context.gs.unavailableText,
  );
}

/// Dùng chung cho các màn Lịch Google khác.
class GcalUnavailable extends StatelessWidget {
  const GcalUnavailable({super.key});
  @override
  Widget build(BuildContext context) => _Unavailable();
}
