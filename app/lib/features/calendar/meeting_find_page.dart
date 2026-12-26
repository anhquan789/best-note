import '../../core/widgets/min_height.dart';
import 'package:flutter/material.dart';
import '../../core/state/today.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/meeting/meeting_search.dart';
import '../../data/models/member.dart';
import '../../data/models/tag.dart';
import '../../data/providers/meeting_providers.dart';
import '../../data/providers/members_providers.dart';
import '../../data/providers/tags_providers.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';

/// SCR-MEET-FIND (Gói WP-10, lát 2) — Tìm toàn văn trong ghi chú của các cuộc họp (180 ngày trước, 30 ngày sau): bỏ dấu, không phân biệt hoa/thường,
/// tiếng Nhật theo chuỗi; bộ lọc thời gian, người tham dự (phải có mặt cả), thẻ (một trong), chỉ họp lặp; tô sáng chỗ khớp ở tên và đoạn trích;
/// chạm kết quả mở ghi chú. Mọi vai trò dùng được (chỉ đọc), dùng được khi ngoại tuyến (chỉ ghi chú đã tải).
/// Trạng thái: default, trống/không khớp, đang tải, lỗi, ngoại tuyến.
class MeetingFindPage extends ConsumerStatefulWidget {
  const MeetingFindPage({super.key});

  @override
  ConsumerState<MeetingFindPage> createState() => _MeetingFindPageState();
}

class _MeetingFindPageState extends ConsumerState<MeetingFindPage> {
  final _query = TextEditingController();
  var _filters = const MeetingFindFilters();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  String _dateName(MeetingDateRange r) => _dateNameOf(context.l10n, r);

  static String _dateNameOf(AppLocalizations l, MeetingDateRange r) => switch (r) {
        MeetingDateRange.any => l.meetFindAnyTime,
        MeetingDateRange.last7 => l.meetFindDays7,
        MeetingDateRange.last30 => l.meetFindDays30,
        MeetingDateRange.lastWeek => l.meetFindLastWeek,
      };

  Future<void> _openFilters(List<MeetingNote> notes, Map<String, Member> members, Map<String, Tag> tags, DateTime today) async {
    final r = await showEventSheet<MeetingFindFilters>(
      context,
      (_) => _FilterSheet(initial: _filters, notes: notes, query: _query.text, members: members, tags: tags, today: today),
    );
    if (r != null && mounted) setState(() => _filters = r);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final async = ref.watch(meetingNotesProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final tz = ref.watch(viewerTzProvider);
    final recent = ref.watch(meetingRecentSearchesProvider);
    final members = {for (final m in ref.watch(membersProvider).asData?.value ?? const <Member>[]) m.id: m};
    final tags = {for (final g in ref.watch(tagsProvider).asData?.value ?? const <Tag>[]) g.id: g};
    final now = watchToday(ref);
    final today = DateTime(now.year, now.month, now.day);
    final notes = async.asData?.value;
    final q = _query.text;
    final hits = notes == null ? const <MeetingHit>[] : findMeetingNotes(notes, query: q, filters: _filters, today: today);
    final hasQuery = q.trim().isNotEmpty, hasFilter = _filters.count > 0;

    Widget removable(Key k, String what, Widget label, VoidCallback onRemove) => Semantics(
          button: true,
          label: context.l10n.meetFindRemoveFilter(what),
          excludeSemantics: true, onTap: onRemove,
          child: GestureDetector(
            key: k,
            behavior: HitTestBehavior.opaque,
            onTap: onRemove,
            child: _Chip(on: true, children: [label, const SizedBox(width: AppTokens.s1), AppIcon.sm('x', color: t.primary)]),
          ),
        );
    Text chipText(String s) => Text(s, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700));

    final active = <Widget>[
      Semantics(
        button: true,
        label: hasFilter ? context.l10n.meetFindFiltersWithCount(_filters.count) : context.l10n.meetFindFilters,
        excludeSemantics: true, enabled: notes != null, onTap: notes == null ? null : () => _openFilters(notes, members, tags, today),
        child: GestureDetector(
          key: const Key('mf-filters'),
          behavior: HitTestBehavior.opaque,
          onTap: notes == null ? null : () => _openFilters(notes, members, tags, today),
          child: _Chip(on: hasFilter, children: [
            AppIcon.sm('filter', color: hasFilter ? t.primary : t.ink2),
            const SizedBox(width: AppTokens.s1),
            Text(hasFilter ? context.l10n.meetFindFiltersWithCount(_filters.count) : context.l10n.meetFindFilters, style: ts(hasFilter ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w700)),
          ]),
        ),
      ),
      if (_filters.date != MeetingDateRange.any) removable(const Key('mf-x-date'), _dateName(_filters.date), chipText(_dateName(_filters.date)), () => setState(() => _filters = _filters.copyWith(date: MeetingDateRange.any))),
      for (final id in _filters.attendeeIds)
        removable(Key('mf-x-p-$id'), members[id]?.name ?? id, chipText((members[id]?.name ?? id).split(' ').last), () => setState(() => _filters = _filters.copyWith(attendeeIds: {..._filters.attendeeIds}..remove(id)))),
      for (final id in _filters.tagIds) removable(Key('mf-x-t-$id'), '#${tags[id]?.name ?? id}', chipText('#${tags[id]?.name ?? id}'), () => setState(() => _filters = _filters.copyWith(tagIds: {..._filters.tagIds}..remove(id)))),
      if (_filters.recurringOnly) removable(const Key('mf-x-ser'), context.l10n.meetFindRecurring, chipText(context.l10n.meetFindRecurring), () => setState(() => _filters = _filters.copyWith(recurringOnly: false))),
    ];

    Widget body;
    if (notes == null) {
      body = async.hasError
          ? StateBlock(
              art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
              title: context.l10n.meetFindErrorTitle,
              text: '',
              actions: [PillButton(label: context.l10n.meetFindRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(meetingNotesProvider))],
            )
          : const NotesSkeleton();
    } else if (notes.isEmpty) {
      body = StateBlock(art: const ToneArt(icon: 'note', tone: NoteTone.neutral), title: context.l10n.meetFindNoNotesTitle, text: context.l10n.meetFindNoNotesText);
    } else {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!hasQuery && !hasFilter && recent.isNotEmpty) ...[
          Text(context.l10n.meetFindRecent, style: ts(t.ink3, AppTokens.tSm, w: FontWeight.w700)),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final r in recent)
              GestureDetector(
                key: Key('mf-recent-$r'),
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _query.text = r),
                child: _Chip(on: false, children: [AppIcon.sm('clock', color: t.ink2), const SizedBox(width: AppTokens.s1), Text(r, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700))]),
              ),
          ]),
          const SizedBox(height: AppTokens.s3),
        ],
        Semantics(
          liveRegion: true,
          child: Text(
            key: const Key('mf-summary'),
            hasQuery || hasFilter ? (hits.isEmpty ? '' : context.l10n.meetFindSummary(hits.length)) : context.l10n.meetFindAll,
            style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700),
          ),
        ),
        const SizedBox(height: AppTokens.s2),
        if (hits.isEmpty)
          StateBlock(
            art: const ToneArt(icon: 'search', tone: NoteTone.neutral),
            title: context.l10n.meetFindEmptyTitle,
            text: context.l10n.meetFindEmptyText,
            actions: hasFilter ? [PillButton(key: const Key('mf-clear-filters'), label: context.l10n.meetFindClearFilters, kind: BtnKind.tonal, expand: false, onTap: () => setState(() => _filters = const MeetingFindFilters()))] : const [],
          )
        else
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
            child: Column(children: [
              for (var i = 0; i < hits.length; i++) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                _Result(
                  hit: hits[i],
                  when: '${labels.dayLabel(hits[i].note.entry.day)} · ${labels.hm(wallTime(hits[i].note.entry.event.startUtc!, tz))}',
                  members: members,
                  tags: tags,
                  onTap: () {
                    ref.read(meetingRecentSearchesProvider.notifier).add(q);
                    context.push('/notes/edit/${hits[i].note.noteId}');
                  },
                ),
              ],
            ]),
          ),
      ]);
    }

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: MinHeightPage(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.meetFindBack,
                excludeSemantics: true, onTap: () => context.canPop() ? context.pop() : context.go('/calendar/meetings'),
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => context.canPop() ? context.pop() : context.go('/calendar/meetings'), child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink)))),
              ),
              Expanded(child: Semantics(header: true, child: Text(context.l10n.meetFindTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800)))),
            ]),
          ),
          if (offline)
            Container(
              margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s2),
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Row(children: [AppIcon.sm('cloud_off', color: t.warn), const SizedBox(width: AppTokens.s2), Expanded(child: Text(context.l10n.meetFindOffline, style: ts(t.warn, AppTokens.tSm, w: FontWeight.w600, h: 1.4)))]),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0),
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              padding: const EdgeInsets.only(left: AppTokens.s4),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Row(children: [
                AppIcon.sm('search', color: t.ink3),
                const SizedBox(width: AppTokens.s2),
                Expanded(
                  child: Semantics(
                    label: context.l10n.meetFindField,
                    textField: true,
                    child: TextField(
                      key: const Key('mf-field'),
                      controller: _query,
                      autocorrect: false,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (v) => ref.read(meetingRecentSearchesProvider.notifier).add(v),
                      style: ts(t.ink, AppTokens.tBody),
                      decoration: InputDecoration.collapsed(hintText: context.l10n.meetFindHint, hintStyle: ts(t.ink3, AppTokens.tBody)),
                    ),
                  ),
                ),
                if (q.isNotEmpty)
                  Semantics(
                    button: true,
                    label: context.l10n.meetFindClear,
                    excludeSemantics: true, onTap: () => setState(_query.clear),
                    child: GestureDetector(
                      key: const Key('mf-clear'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(_query.clear),
                      child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm('x', color: t.ink2))),
                    ),
                  )
                else
                  const SizedBox(width: AppTokens.s4),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTokens.s3),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              child: Semantics(container: true, label: context.l10n.meetFindFiltersGroup, child: Row(children: [for (var i = 0; i < active.length; i++) ...[if (i > 0) const SizedBox(width: AppTokens.s2), active[i]]])),
            ),
          ),
          Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s8), children: [body])),
        ])),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.on, required this.children});
  final bool on;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
      decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: on ? Border.all(color: t.primary, width: 2) : null),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

/// Văn bản với các khoảng [ranges] được tô sáng bằng token (kết quả tìm).
class _Highlighted extends StatelessWidget {
  const _Highlighted(this.text, this.ranges, this.style, {this.maxLines});
  final String text;
  final List<(int, int)> ranges;
  final TextStyle style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final spans = <InlineSpan>[];
    var pos = 0;
    for (final (a, b) in ranges) {
      if (a < pos || b > text.length) continue;
      if (a > pos) spans.add(TextSpan(text: text.substring(pos, a)));
      spans.add(TextSpan(text: text.substring(a, b), style: TextStyle(backgroundColor: t.accentSoft, color: t.ink)));
      pos = b;
    }
    if (pos < text.length) spans.add(TextSpan(text: text.substring(pos)));
    return Text.rich(TextSpan(style: style, children: spans), maxLines: maxLines, overflow: maxLines == null ? null : TextOverflow.ellipsis);
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.hit, required this.when, required this.members, required this.tags, required this.onTap});
  final MeetingHit hit;
  final String when;
  final Map<String, Member> members;
  final Map<String, Tag> tags;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final n = hit.note;
    final color = t.eventColors[n.entry.event.colorIndex % t.eventColors.length];
    return Semantics(
      button: true,
      label: context.l10n.meetFindResultLabel(n.title, when),
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        key: Key('mf-hit-${n.noteId}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg + AppTokens.s6),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(width: AppTokens.s1, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppTokens.rGrab))),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _Highlighted(n.title, hit.titleRanges, ts(t.ink, AppTokens.tBody, w: FontWeight.w700), maxLines: 2),
                  const SizedBox(height: AppTokens.sHalf),
                  Text('$when${n.recurring ? ' · ${context.l10n.meetFindRecurring}' : ''}', style: ts(t.ink3, AppTokens.tXs)),
                  const SizedBox(height: AppTokens.s1),
                  _Highlighted(hit.snippet, hit.snippetRanges, ts(t.ink2, AppTokens.tSm, h: 1.5), maxLines: 3),
                  if (n.attendeeIds.isNotEmpty || n.tagIds.isNotEmpty) ...[
                    const SizedBox(height: AppTokens.s2),
                    Wrap(spacing: AppTokens.s1, runSpacing: AppTokens.s1, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      for (final id in n.attendeeIds.take(4))
                        if (members[id] != null) SheetAvatar(initial: members[id]!.initial, colorIndex: members[id]!.colorIndex, size: AppTokens.s6),
                      for (final id in n.tagIds)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
                          decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                          child: Text('#${tags[id]?.name ?? id}', style: ts(t.ink2, AppTokens.tXs, w: FontWeight.w700)),
                        ),
                    ]),
                  ],
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial, required this.notes, required this.query, required this.members, required this.tags, required this.today});
  final MeetingFindFilters initial;
  final List<MeetingNote> notes;
  final String query;
  final Map<String, Member> members;
  final Map<String, Tag> tags;
  final DateTime today;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late var _f = widget.initial;

  Set<String> get _people => {for (final n in widget.notes) ...n.attendeeIds};
  Set<String> get _tagIds => {for (final n in widget.notes) ...n.tagIds};

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final count = findMeetingNotes(widget.notes, query: widget.query, filters: _f, today: widget.today).length;

    Widget pill(Key k, String label, bool on, VoidCallback tap, {Widget? lead}) => Semantics(
          button: true,
          selected: on,
          label: label,
          excludeSemantics: true, onTap: tap,
          child: GestureDetector(
            key: k,
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: _Chip(on: on, children: [if (lead != null) ...[lead, const SizedBox(width: AppTokens.s1)], Text(label, style: ts(on ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w700))]),
          ),
        );
    Widget section(String s) => Padding(padding: const EdgeInsets.only(top: AppTokens.s4, bottom: AppTokens.s2), child: Text(s, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)));

    final people = _people.where(widget.members.containsKey).toList()..sort((a, b) => widget.members[a]!.name.compareTo(widget.members[b]!.name));
    final tagIds = _tagIds.toList()..sort((a, b) => (widget.tags[a]?.name ?? a).compareTo(widget.tags[b]?.name ?? b));
    return SheetFrame(
      title: context.l10n.meetFindFilters,
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        section(context.l10n.meetFindSheetDate),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          for (final r in MeetingDateRange.values) pill(Key('mf-d-${r.name}'), _MeetingFindPageState._dateNameOf(context.l10n, r), _f.date == r, () => setState(() => _f = _f.copyWith(date: r))),
        ]),
        section(context.l10n.meetFindSheetPeople),
        if (people.isEmpty)
          Text(context.l10n.meetFindNoPeople, style: ts(t.ink3, AppTokens.tSm))
        else
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final id in people)
              pill(Key('mf-p-$id'), widget.members[id]!.name, _f.attendeeIds.contains(id), () => setState(() => _f = _f.copyWith(attendeeIds: _toggle(_f.attendeeIds, id))), lead: SheetAvatar(initial: widget.members[id]!.initial, colorIndex: widget.members[id]!.colorIndex, size: AppTokens.s6)),
          ]),
        section(context.l10n.meetFindSheetTags),
        if (tagIds.isEmpty)
          Text(context.l10n.meetFindNoTags, style: ts(t.ink3, AppTokens.tSm))
        else
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final id in tagIds) pill(Key('mf-t-$id'), '#${widget.tags[id]?.name ?? id}', _f.tagIds.contains(id), () => setState(() => _f = _f.copyWith(tagIds: _toggle(_f.tagIds, id)))),
          ]),
        section(context.l10n.meetFindSheetType),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          child: Row(children: [
            Expanded(child: Text(context.l10n.meetFindRecurringOnly, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
            Switch(
              key: const Key('mf-ser'),
              value: _f.recurringOnly,
              onChanged: (v) => setState(() => _f = _f.copyWith(recurringOnly: v)),
              activeTrackColor: t.primary,
              activeThumbColor: t.primaryInk,
              inactiveTrackColor: t.surface3,
              inactiveThumbColor: t.ink3,
            ),
          ]),
        ),
      ]),
      actions: Row(children: [
        Expanded(child: PillButton(key: const Key('mf-clear-sheet'), label: context.l10n.meetFindClearSheet, kind: BtnKind.outline, onTap: () => setState(() => _f = const MeetingFindFilters()))),
        const SizedBox(width: AppTokens.s2),
        Expanded(flex: 2, child: PillButton(key: const Key('mf-apply'), label: context.l10n.meetFindShow(count), onTap: () => Navigator.of(context).pop(_f))),
      ]),
    );
  }

  static Set<String> _toggle(Set<String> s, String id) => s.contains(id) ? ({...s}..remove(id)) : {...s, id};
}
