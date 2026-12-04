import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/models/member.dart';
import '../../data/providers/members_providers.dart';
import '../../data/providers/versions_providers.dart';
import '../../data/versions/version_history.dart';
import 'note_version_widgets.dart';
import 'note_versions_strings.dart';

/// SCR-VER-SCRUB (Gói WP-06, lát 2) — thanh trượt dòng thời gian: kéo để xem ghi chú ở từng phiên bản (cột cao = thay đổi nhiều), mốc đầu ngày, tên phiên bản.
/// "Xem chi tiết bản này" mở màn xem/khôi phục. Chỉ đọc với mọi vai trò.
class NoteVersionScrubPage extends ConsumerStatefulWidget {
  const NoteVersionScrubPage({super.key, required this.noteId, this.startAt});
  final String noteId;
  final String? startAt;

  @override
  ConsumerState<NoteVersionScrubPage> createState() => _NoteVersionScrubPageState();
}

class _NoteVersionScrubPageState extends ConsumerState<NoteVersionScrubPage> {
  int? _index;

  void _back() => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}/versions');

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final async = ref.watch(versionHistoryProvider(widget.noteId));
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final members = {for (final m in ref.watch(membersProvider).asData?.value ?? const <Member>[]) m.id: m};
    final Widget body = async.when(
      skipLoadingOnRefresh: true,
      loading: () => const SingleChildScrollView(child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: NoteVersionsStrings.loadError,
        text: NoteVersionsStrings.loadErrorText,
        actions: [PillButton(label: NoteVersionsStrings.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(versionHistoryProvider(widget.noteId)))],
      ),
      data: (list) {
        final points = scrubPoints(list, tz: tz);
        if (points.isEmpty) return StateBlock(art: AppIcon('clock', size: AppTokens.s10, color: t.ink3), title: NoteVersionsStrings.scrubSingle, text: '');
        final start = widget.startAt == null ? -1 : points.indexWhere((p) => p.version.id == widget.startAt);
        final i = (_index ?? (start >= 0 ? start : points.length - 1)).clamp(0, points.length - 1);
        final p = points[i], v = p.version;
        final maxDelta = points.map((x) => x.delta).fold<int>(1, (a, b) => b > a ? b : a);
        final author = members[v.authorId]?.name ?? NoteVersionsStrings.unknownAuthor;
        return Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0),
            child: Column(children: [
              Align(alignment: Alignment.centerLeft, child: Text(NoteVersionsStrings.scrubHint, style: ts(t.ink3, AppTokens.tSm))),
              const SizedBox(height: AppTokens.s2),
              SizedBox(
                height: AppTokens.s10 + AppTokens.s4,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (final x in points)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.sHalf),
                        child: Container(
                          key: Key('scrub-tick-${x.index}'),
                          height: AppTokens.s2 + (AppTokens.s10 + AppTokens.s2) * x.delta / maxDelta,
                          decoration: BoxDecoration(color: x.index == i ? t.primary : (x.startsDay ? t.ink3 : t.line), borderRadius: BorderRadius.circular(AppTokens.rGrab)),
                        ),
                      ),
                    ),
                ]),
              ),
              if (points.length > 1)
                Semantics(
                  label: NoteVersionsStrings.scrubSliderLabel,
                  value: NoteVersionsStrings.scrubPosition(i + 1, points.length),
                  child: Slider(key: const Key('scrub-slider'), min: 0, max: (points.length - 1).toDouble(), divisions: points.length - 1, value: i.toDouble(), activeColor: t.primary, inactiveColor: t.surface3, onChanged: (x) => setState(() => _index = x.round())),
                )
              else
                Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s3), child: Text(NoteVersionsStrings.scrubSingle, key: const Key('scrub-single'), style: ts(t.ink2, AppTokens.tSm))),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s4),
              children: [
                Column(key: const Key('scrub-meta'), crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(NoteVersionsStrings.scrubPosition(i + 1, points.length), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
                  Text(versionWhen(v.createdAt, tz, labels), style: ts(t.ink, AppTokens.tH, w: FontWeight.w700)),
                  Text('$author · ${NoteVersionsStrings.scrubDelta(p.delta, i == 0)}', style: ts(t.ink2, AppTokens.tSm)),
                  if (versionNameChip(context, v, key: const Key('scrub-name')) case final chip?) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: chip),
                ]),
                const SizedBox(height: AppTokens.s3),
                Container(
                  padding: const EdgeInsets.all(AppTokens.s4),
                  decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
                  child: VersionDocView(key: Key('scrub-doc-${v.id}'), doc: v.doc),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3),
            decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
            child: PillButton(key: const Key('scrub-open'), label: NoteVersionsStrings.scrubOpen, kind: BtnKind.tonal, leading: 'clock', onTap: () => context.push('/notes/edit/${widget.noteId}/versions/${v.id}')),
          ),
        ]);
      },
    );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: NoteVersionsStrings.scrubTitle, backLabel: NoteVersionsStrings.toHistory, onBack: _back),
          Expanded(child: body),
        ]),
      ),
    );
  }
}
