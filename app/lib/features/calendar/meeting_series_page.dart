import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/series_strings.dart';
import '../../core/widgets/series_timeline.dart';
import '../../core/widgets/subpage_bar.dart';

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
          SubpageBar(title: SeriesStrings.meetTitle, backLabel: SeriesStrings.back, onBack: () => context.canPop() ? context.pop() : context.go('/calendar')),
          if (offline) const Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: NoteBox(icon: 'cloud_off', tone: NoteTone.warn, text: SeriesStrings.offlineBanner)),
          Expanded(child: SeriesTimelineView(eventId: eventId, onOpenNote: (id) => context.push('/notes/edit/$id'))),
        ]),
      ),
    );
  }
}
