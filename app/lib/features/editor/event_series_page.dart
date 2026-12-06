import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/series_strings.dart';
import '../../core/widgets/series_timeline.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/providers/event_note_source_providers.dart';

/// SCR-EVN-SERIES (Gói WP-09, lát 2) — các lần họp của chuỗi chứa ghi chú này, mỗi lần một ghi chú; mở hoặc tạo ghi chú cho từng lần.
class EventNoteSeriesPage extends ConsumerWidget {
  const EventNoteSeriesPage({super.key, required this.noteId});
  final String noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final source = ref.watch(eventNoteSourceProvider(noteId));
    final offline = ref.watch(offlineProvider);
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: SeriesStrings.title, backLabel: SeriesStrings.prevBack, onBack: () => context.canPop() ? context.pop() : context.go('/notes/edit/$noteId')),
          if (offline) const Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: NoteBox(icon: 'cloud_off', tone: NoteTone.warn, text: SeriesStrings.offlineBanner)),
          Expanded(
            child: source == null
                ? StateBlock(art: AppIcon('note', size: AppTokens.s10, color: t.ink3), title: SeriesStrings.notInEvent, text: '')
                : SeriesTimelineView(eventId: source.event.id, currentNoteId: noteId, onOpenNote: (id) => context.push('/notes/edit/$id')),
          ),
        ]),
      ),
    );
  }
}
