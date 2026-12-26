import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/series_timeline.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-MEET-SERIES (Gói WP-09, lát 2) — dòng thời gian các lần họp của một chuỗi họp lặp, mở từ sự kiện.
class MeetingSeriesPage extends ConsumerWidget {
  const MeetingSeriesPage({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.l10n.seriesMeetTitle, backLabel: context.l10n.seriesBack, onBack: () => context.canPop() ? context.pop() : context.go('/calendar')),
          if (offline) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: NoteBox(icon: 'cloud_off', tone: NoteTone.warn, text: offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.seriesOfflineBanner))),
          Expanded(child: SeriesTimelineView(eventId: eventId, onOpenNote: (id) => context.push('/notes/edit/$id'))),
        ]),
      ),
    );
  }
}
