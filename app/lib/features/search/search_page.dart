import '../../core/state/today.dart';
import '../../core/widgets/min_height.dart';
import '../../core/widgets/note_time_text.dart';
import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/utils/event_route.dart';
import '../../core/widgets/card_segment.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/calendar_event.dart';
import '../../data/models/folder.dart';
import '../../data/models/note.dart';
import '../../data/models/tag.dart';
import '../../data/providers/analytics_providers.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/providers/folders_providers.dart';
import '../../data/providers/workspace_admin_providers.dart' show currentWorkspaceProvider;
import '../../data/providers/tags_providers.dart';
import '../../data/repositories/notes_repository.dart';
import '../../data/providers/notes_providers.dart';
import 'search_logic.dart';
import 'search_providers.dart';
import '../../core/widgets/skeleton.dart';
import '../../l10n/l10n.dart';

/// SCR-SRCH-HOME — tìm chung, hai tab Ghi chú / Sự kiện. Trạng thái: default, loading, empty (không kết quả),
/// error, noaccess, ngoại tuyến. [noAccess] chỉ để thử trạng thái (prototype `?state=noaccess`).
/// Ghi chú: tìm trong tiêu đề, toàn văn ([noteBodiesProvider]) và thẻ; ghi chú khóa chỉ khớp tiêu đề.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, this.noAccess = false, this.initialEvents = false});
  final bool noAccess;

  /// Mở sẵn tab Sự kiện (khi vào từ Lịch).
  final bool initialEvents;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _ctrl = TextEditingController();
  late bool _events = widget.initialEvents;
  String _folder = '', _tag = '';

  /// Kết quả của lần lọc trước, kèm đầu vào của nó: vẽ lại mà đầu vào không đổi (di con trỏ, đổi trạng thái khác) thì không lọc và xếp lại (Q309).
  (Object, Object, String, String, String, Object?)? _noteKey;
  List<SearchHit> _noteHits = const [];
  (Object, Object, String, Object)? _eventKey;
  List<EventHit> _eventHits = const [];

  @override
  void initState() {
    super.initState();
    ref.read(analyticsSinkProvider).log('feature_used', {'feature': 'search'});
    _ctrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go('/notes');

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final notes = ref.watch(notesProvider);
    final q = _ctrl.text;

    List<Widget> body;
    if (widget.noAccess) {
      body = [SliverToBoxAdapter(child: StateBlock(
        art: ToneArt(icon: 'lock', tone: NoteTone.danger),
        title: context.l10n.searchNoPermTitle,
        text: context.l10n.searchNoPermText,
      ))];
    } else {
      body = notes.when(
        skipLoadingOnRefresh: false,
        loading: () => const [SliverToBoxAdapter(child: NotesSkeleton())],
        error: (e, _) => [SliverToBoxAdapter(child: StateBlock(
          art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
          title: context.l10n.searchErrorTitle,
          text: e is NotesLoadException ? context.l10n.errMsg(e.message) : context.l10n.searchErrorText,
          actions: [PillButton(label: context.l10n.searchRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(notesProvider))],
        ))],
        data: (snap) => _events ? [SliverToBoxAdapter(child: _filters()), ..._eventsTab(t, snap, q)] : _notesTab(t, snap, q),
      );
    }

    final tabsVisible = !widget.noAccess && (notes.hasValue);
    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: MinHeightPage(child: Column(children: [
          _Header(onBack: _back),
          _SearchField(controller: _ctrl, onSubmit: (v) => ref.read(recentSearchesProvider.notifier).add(v)),
          if (offline) const _OfflineHint(),
          if (tabsVisible) _Tabs(events: _events, onChanged: (v) => setState(() => _events = v)),
          Expanded(child: CustomScrollView(slivers: [...body, const SliverToBoxAdapter(child: SizedBox(height: AppTokens.s8))])),
        ])),
      ),
    );
  }

  /// Chip lọc dùng chung hai tab: "Tất cả" (mặc định), "Chỉ lịch" (tab Sự kiện), rồi thư mục và thẻ (chỉ áp cho ghi chú).
  Widget _filters() => _Filters(
        folders: ref.watch(foldersProvider).asData?.value ?? const <Folder>[],
        tags: ref.watch(tagsProvider).asData?.value ?? const <Tag>[],
        calendarOnly: _events,
        folder: _events ? '' : _folder,
        tag: _events ? '' : _tag,
        onAll: () => setState(() {
          _events = false;
          _folder = _tag = '';
        }),
        onCalendar: () => setState(() => _events = true),
        onFolder: (id) => setState(() {
          _folder = !_events && _folder == id ? '' : id;
          _events = false;
        }),
        onTag: (id) => setState(() {
          _tag = !_events && _tag == id ? '' : id;
          _events = false;
        }),
      );

  /// Tab Sự kiện: tìm trong sự kiện lịch đã tải (tiêu đề, địa điểm, tiêu đề ghi chú liên kết); bấm một dòng mở `SCR-CAL-EVENT`.
  List<Widget> _eventsTab(AppTokens t, NotesSnapshot snap, String q) {
    final cal = ref.watch(calendarProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final tz = ref.watch(viewerTzProvider);
    return cal.when(
      skipLoadingOnRefresh: false,
      loading: () => const [SliverToBoxAdapter(child: NotesSkeleton())],
      error: (e, _) => [
        SliverToBoxAdapter(
          child: StateBlock(
            art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
            title: context.l10n.searchErrorTitle,
            text: context.l10n.searchErrorText,
            actions: [PillButton(label: context.l10n.searchRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(calendarProvider))],
          ),
        ),
      ],
      data: (data) {
        // Đặt trước nhánh "chưa gõ" để xóa ô tìm không bỏ kết quả đã tính.
        final all = ref.watch(searchableEventsProvider).asData?.value ?? data.events;
        final nearest = ref.watch(nearestOccurrencesProvider);
        final away = ref.watch(eventDaysAwayProvider);
        CalendarEvent shown(CalendarEvent e) => nearest[e.id] ?? e;
        if (q.trim().isEmpty) {
          return [
            SliverToBoxAdapter(
              child: StateBlock(art: const ToneArt(icon: 'calendar', tone: NoteTone.info), title: context.l10n.searchEventsEmptyTitle, text: context.l10n.searchEventsEmptyText),
            ),
          ];
        }
        // Tìm trong MỌI sự kiện của máy, không chỉ khoảng lịch đang nạp (Q299).
        final key = (all, snap.notes, q, away);
        if (_eventKey != key) {
          _eventKey = key;
          _eventHits = searchEvents(all, q, noteTitles: {for (final n in snap.notes) n.id: n.title}, daysAway: (e) => away[e.id] ?? 0);
        }
        final hits = _eventHits;
        if (hits.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: StateBlock(art: const ToneArt(icon: 'search', tone: NoteTone.neutral), title: context.l10n.searchNoResultTitle(q.trim()), text: context.l10n.searchEventsNoResultText),
            ),
          ];
        }
        return [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s2),
              child: Text(context.l10n.searchResultCount(hits.length), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .7)),
            ),
          ),
          SliverList.builder(
            itemCount: hits.length,
            itemBuilder: (context, i) => CardSegment(
              first: i == 0,
              last: i == hits.length - 1,
              child: Column(children: [
                if (i > 0) Divider(height: 1, color: t.line),
                _EventRow(
                  key: Key('event-hit-${hits[i].event.id}'),
                  hit: hits[i],
                  when: _whenLabel(shown(hits[i].event), labels, tz),
                  onTap: () => context.push(eventPath(hits[i].event.id, at: hits[i].event.isRecurring ? shown(hits[i].event).startUtc ?? shown(hits[i].event).startDate : null)),
                ),
              ]),
            ),
          ),
        ];
      },
    );
  }

  String _whenLabel(CalendarEvent e, CalendarLabels labels, String tz) {
    final year = watchViewerToday(ref).year;
    if (e.allDay) return '${labels.dayInYear(e.startDate!, year)} · ${context.l10n.calAllDayLabel}';
    final s = e.startIn(tz);
    return '${labels.dayInYear(s, year)} · ${labels.hm(s)}';
  }

  /// Kết quả dựng lười (5.000 ghi chú vẫn mở nhanh): phần đầu là một ô, danh sách là SliverList.builder.
  List<Widget> _notesTab(AppTokens t, NotesSnapshot snap, String q) {
    final tags = ref.watch(tagsProvider).asData?.value ?? const <Tag>[];
    // Chưa gõ và chưa chọn bộ lọc: chỉ hiện Gần đây, Thử ngay và dòng quyền riêng tư (theo prototype), không dựng cả danh sách ghi chú.
    final idle = q.trim().isEmpty && _folder.isEmpty && _tag.isEmpty;
    final bodies = ref.watch(noteBodiesProvider);
    final key = (snap.notes, tags, q, _folder, _tag, bodies.value);
    if (!idle && _noteKey != key) {
      _noteKey = key;
      _noteHits = searchNotes(snap.notes, q, folder: _folder, tag: _tag, tagNames: {for (final t in tags) t.id: t.name}, bodies: bodies.value);
    }
    final hits = idle ? const <SearchHit>[] : _noteHits;
    // Toàn văn còn đang nạp thì chưa được nói "không có kết quả".
    final stillLoading = !idle && hits.isEmpty && bodies.isLoading && !bodies.hasValue;
    final recents = ref.watch(recentSearchesProvider);
    final folders = ref.watch(foldersProvider).asData?.value ?? const <Folder>[];
    final folderNames = {for (final f in folders) f.id: f.name};
    return [
      SliverToBoxAdapter(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _filters(),
          if (idle) ...[
            if (recents.isNotEmpty) _Recents(items: recents, onPick: (s) => _ctrl.text = s, onRemove: (s) => ref.read(recentSearchesProvider.notifier).remove(s), onClear: () => ref.read(recentSearchesProvider.notifier).clear()),
            _TryNow(onPick: (s) => _ctrl.text = s),
            _PrivacyNote(workspace: ref.watch(currentWorkspaceProvider)?.name ?? context.l10n.settingsPrefsExportWorkspaceFallback),
          ] else if (stillLoading)
            const NotesSkeleton()
          else if (hits.isEmpty && q.trim().isNotEmpty && bodies.hasError && !bodies.hasValue) // chưa dò được nội dung: không được nói "không có kết quả"
            StateBlock(
              art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
              title: context.l10n.searchErrorTitle,
              text: context.l10n.searchErrorText,
              actions: [PillButton(label: context.l10n.searchRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(noteBodiesProvider))],
            )
          else if (hits.isEmpty)
            StateBlock(
              art: const ToneArt(icon: 'search', tone: NoteTone.neutral),
              title: q.trim().isEmpty ? context.l10n.searchEmptyAllTitle : context.l10n.searchNoResultTitle(q.trim()),
              text: q.trim().isEmpty ? context.l10n.searchEmptyAllText : context.l10n.searchNoResultText,
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s2),
              child: Text(q.trim().isEmpty ? context.l10n.searchAllNotes : context.l10n.searchResultCount(hits.length), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .7)),
            ),
        ]),
      ),
      if (!idle && hits.isNotEmpty)
        SliverList.builder(
          itemCount: hits.length,
          itemBuilder: (context, i) => CardSegment(
            first: i == 0,
            last: i == hits.length - 1,
            child: Column(children: [
              if (i > 0) Divider(height: 1, color: t.line),
              _HitRow(hit: hits[i], folderName: folderNames[hits[i].note.folderId] ?? '', onTap: () => context.push('/notes/edit/${hits[i].note.id}')),
            ]),
          ),
        ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s4, AppTokens.s1),
      child: Row(children: [
        Semantics(
          button: true,
          label: context.l10n.searchBack,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBack,
            child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
          ),
        ),
        Expanded(child: Text(context.l10n.searchTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
      ]),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onSubmit});
  final TextEditingController controller;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s2),
      constraints: const BoxConstraints(minHeight: AppTokens.touch),
      padding: const EdgeInsets.only(left: AppTokens.s4),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
      child: Row(children: [
        AppIcon.sm('search', color: t.ink3),
        const SizedBox(width: AppTokens.s2),
        Expanded(
          child: TextField(
            controller: controller,
            textInputAction: TextInputAction.search,
            onSubmitted: onSubmit,
            autocorrect: false,
            style: ts(t.ink, AppTokens.tBody),
            decoration: InputDecoration.collapsed(hintText: context.l10n.searchHint, hintStyle: ts(t.ink3, AppTokens.tBody)),
          ),
        ),
        if (controller.text.isNotEmpty)
          Semantics(
            button: true,
            label: context.l10n.searchClearQuery,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: controller.clear,
              child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm('x', color: t.ink2))),
            ),
          )
        else
          const SizedBox(width: AppTokens.s4),
      ]),
    );
  }
}

class _OfflineHint extends StatelessWidget {
  const _OfflineHint();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
      padding: const EdgeInsets.all(AppTokens.s3),
      decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppIcon.sm('cloud_off', color: t.warn),
        const SizedBox(width: AppTokens.s2),
        Expanded(child: Text(context.l10n.searchOffline, style: ts(t.warn, AppTokens.tSm, w: FontWeight.w600, h: 1.4))),
      ]),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.events, required this.onChanged});
  final bool events;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget tab(String label, bool on, VoidCallback tap) => Expanded(
          child: Semantics(
            button: true,
            selected: on,
            label: label,
            onTap: tap,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: tap,
              child: Container(
                constraints: const BoxConstraints(minHeight: AppTokens.touch),
                alignment: Alignment.center,
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: on ? t.primary : t.line, width: on ? 3 : 1))),
                child: Text(label, style: ts(on ? t.primary : t.ink2, AppTokens.tBody, w: FontWeight.w700)),
              ),
            ),
          ),
        );
    return Row(children: [tab(context.l10n.searchTabNotes, !events, () => onChanged(false)), tab(context.l10n.searchTabEvents, events, () => onChanged(true))]);
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.folders, required this.tags, required this.calendarOnly, required this.folder, required this.tag, required this.onAll, required this.onCalendar, required this.onFolder, required this.onTag});
  final List<Folder> folders;
  final List<Tag> tags;
  final bool calendarOnly;
  final String folder, tag;
  final VoidCallback onAll, onCalendar;
  final ValueChanged<String> onFolder, onTag;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget chip(String key, String label, bool on, VoidCallback tap, {String? icon}) => Semantics(
          button: true,
          selected: on,
          label: label,
          onTap: tap,
          excludeSemantics: true,
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14, vertical: AppTokens.s2),
                decoration: BoxDecoration(
                  color: on ? t.primarySoft : t.surface2,
                  borderRadius: BorderRadius.circular(AppTokens.rPill),
                  border: on ? Border.all(color: t.primary, width: 1.5) : null,
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[AppIcon.sm(icon, color: on ? t.primary : t.ink2), const SizedBox(width: AppTokens.s1h)],
                  Text(label, style: ts(on ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w600)),
                ]),
              ),
            ),
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
      child: Row(children: [
        chip('filter-all', context.l10n.searchFilterAll, !calendarOnly && folder.isEmpty && tag.isEmpty, onAll),
        const SizedBox(width: AppTokens.s2),
        chip('filter-calendar', context.l10n.searchFilterCalendar, calendarOnly, onCalendar, icon: 'calendar'),
        const SizedBox(width: AppTokens.s2),
        for (final f in folders) ...[chip('filter-folder-${f.id}', f.name, folder == f.id, () => onFolder(f.id), icon: 'folder'), const SizedBox(width: AppTokens.s2)],
        for (final g in tags) ...[chip('filter-tag-${g.id}', '#${g.name}', tag == g.id, () => onTag(g.id)), const SizedBox(width: AppTokens.s2)],
      ]),
    );
  }
}

class _Recents extends StatelessWidget {
  const _Recents({required this.items, required this.onPick, required this.onRemove, required this.onClear});
  final List<String> items;
  final ValueChanged<String> onPick, onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(context.l10n.searchRecent, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .7))),
          Semantics(
            button: true,
            label: context.l10n.searchClearHistory,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClear,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.touch),
                child: Center(child: Text(context.l10n.searchClear, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700))),
              ),
            ),
          ),
        ]),
        for (var i = 0; i < items.length; i++)
          Row(children: [
            Expanded(
              child: Semantics(
                button: true,
                label: items[i],
                excludeSemantics: true,
                onTap: () => onPick(items[i]),
                child: GestureDetector(
                  key: Key('recent-$i'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onPick(items[i]),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppTokens.touch),
                    child: Row(children: [
                      AppIcon.sm('clock', color: t.ink3),
                      const SizedBox(width: AppTokens.s3),
                      Expanded(child: Text(items[i], style: ts(t.ink, AppTokens.tBody))),
                    ]),
                  ),
                ),
              ),
            ),
            Semantics(
              button: true,
              label: context.l10n.searchRecentRemove(items[i]),
              excludeSemantics: true,
              onTap: () => onRemove(items[i]),
              child: GestureDetector(
                key: Key('recent-remove-$i'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onRemove(items[i]),
                child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm('x', color: t.ink2))),
              ),
            ),
          ]),
      ]),
    );
  }
}

/// "Thử ngay": bốn thẻ cú pháp mẫu (không dấu, có dấu, tiếng Nhật, nhiều từ); bấm một thẻ điền câu mẫu vào ô tìm.
class _TryNow extends StatelessWidget {
  const _TryNow({required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final cards = [(l.searchTry0Query, l.searchTry0Hint), (l.searchTry1Query, l.searchTry1Hint), (l.searchTry2Query, l.searchTry2Hint), (l.searchTry3Query, l.searchTry3Hint)];
    Widget card(int i) => Expanded(
          child: Semantics(
            button: true,
            label: '${cards[i].$1}. ${cards[i].$2}',
            excludeSemantics: true,
            onTap: () => onPick(cards[i].$1),
            child: GestureDetector(
              key: Key('try-$i'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onPick(cards[i].$1),
              child: Container(
                constraints: const BoxConstraints(minHeight: AppTokens.touch),
                padding: const EdgeInsets.all(AppTokens.s3),
                decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(cards[i].$1, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)),
                  const SizedBox(height: AppTokens.s1),
                  Text(cards[i].$2, style: ts(t.ink3, AppTokens.tXs, h: 1.35)),
                ]),
              ),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s4, AppTokens.s4, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(header: true, child: Text(l.searchTryNow, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .7))),
        const SizedBox(height: AppTokens.s2),
        IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [card(0), const SizedBox(width: AppTokens.s2), card(1)])),
        const SizedBox(height: AppTokens.s2),
        IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [card(2), const SizedBox(width: AppTokens.s2), card(3)])),
      ]),
    );
  }
}

/// Dòng cuối màn trống: phạm vi tìm theo quyền xem của người dùng ở không gian hiện tại.
class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.workspace});
  final String workspace;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      key: const Key('search-privacy'),
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s5, AppTokens.s4, 0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppIcon.sm('shield', color: t.ink3),
        const SizedBox(width: AppTokens.s2),
        Expanded(child: Text(context.l10n.searchPrivacyScope(workspace), style: ts(t.ink3, AppTokens.tXs, h: 1.4))),
      ]),
    );
  }
}

/// Tô sáng các khoảng [ranges] của [text] (khoảng trỏ vào chính chuỗi này).
TextSpan markedSpan(String text, List<(int, int)> ranges, TextStyle base, AppTokens t) {
  final spans = <TextSpan>[];
  var p = 0;
  for (final (a, b) in ranges) {
    if (a > p) spans.add(TextSpan(text: text.substring(p, a)));
    spans.add(TextSpan(text: text.substring(a, b), style: TextStyle(backgroundColor: t.accentSoft, color: t.ink, fontWeight: FontWeight.w700)));
    p = b;
  }
  if (p < text.length) spans.add(TextSpan(text: text.substring(p)));
  return TextSpan(style: base, children: spans);
}

class _EventRow extends StatelessWidget {
  const _EventRow({super.key, required this.hit, required this.when, required this.onTap});
  final EventHit hit;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final e = hit.event;
    return Semantics(
      button: true,
      label: '${e.title}, $when',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.s4),
            child: SizedBox(
              width: double.infinity,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text.rich(markedSpan(e.title, hit.titleRanges, ts(t.ink, AppTokens.tBody, w: FontWeight.w700), t)),
              const SizedBox(height: AppTokens.s1),
              Text(when, style: ts(t.ink2, AppTokens.tSm)),
              if (e.location.isNotEmpty) ...[
                const SizedBox(height: AppTokens.s1),
                Text.rich(markedSpan(e.location, hit.locationRanges, ts(t.ink3, AppTokens.tSm), t), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
              if (hit.foldedMatch) ...[const SizedBox(height: AppTokens.s1), Text(context.l10n.searchFoldedMatch.replaceFirst(RegExp(r'^[\s·]+'), ''), style: ts(t.ink3, AppTokens.tXs))],
            ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _HitRow extends StatelessWidget {
  const _HitRow({required this.hit, required this.folderName, required this.onTap});
  final SearchHit hit;
  final String folderName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final n = hit.note;
    final snip = snippet(hit.body, hit.bodyRanges);
    return Semantics(
      button: true,
      label: n.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppTokens.touch),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(markedSpan(n.title, hit.titleRanges, ts(t.ink, AppTokens.tBody, w: FontWeight.w700), t)),
            const SizedBox(height: AppTokens.s1),
            if (n.locked)
              Row(children: [
                AppIcon.sm('lock', color: t.ink3),
                const SizedBox(width: AppTokens.s1),
                Text(context.l10n.noteActLockedPreview, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
              ])
            else
              Text.rich(markedSpan(snip.text, snip.ranges, ts(t.ink2, AppTokens.tSm, h: 1.4), t), maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: AppTokens.s1),
            NoteTimeLabel(note: n, builder: (context, label) => Text([if (folderName.isNotEmpty) folderName, label].join(' · ') + (hit.foldedMatch ? context.l10n.searchFoldedMatch : ''), style: ts(t.ink3, AppTokens.tXs))),
          ]),
        ),
      ),
      ),
    );
  }
}
