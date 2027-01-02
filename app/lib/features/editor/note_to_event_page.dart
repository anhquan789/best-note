import '../../core/state/prefs.dart';
import '../../core/state/now.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/utils/quick_parse.dart' show QuickLang;
import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import '../../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/event_route.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/meeting/text_to_event.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/editor_providers.dart';
import '../../data/providers/meeting_mode_providers.dart';
import '../../data/repositories/calendar_repository.dart';
import 'meeting_mode_strings.dart';
import 'note_to_event_sheet.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-NOTE-TOEVENT (Gói WP-05) — gạch chấm các cụm ngày giờ tiếng Việt/Nhật trong ghi chú; chạm một cụm để tạo sự kiện.
/// Phân tích chỉ chạy trên máy; ngày giờ mơ hồ ("5h") thì hỏi lại sáng hay chiều.
class NoteToEventPage extends ConsumerStatefulWidget {
  const NoteToEventPage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<NoteToEventPage> createState() => _NoteToEventPageState();
}

class _NoteToEventPageState extends ConsumerState<NoteToEventPage> {
  NoteDocument? _doc;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final d = await ref.read(noteDocumentsRepositoryProvider).load(widget.noteId);
      if (mounted) setState(() => _doc = d);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _create(String line, DateHit hit, int hitStart) async {
    final doc = _doc!;
    final labels = ref.read(calendarLabelsProvider);
    final input = await showToEventSheet(context, hit: hit, initialTitle: suggestEventTitle(line, hit, hitStart, doc.title.trim()), labels: labels);
    if (input == null || !mounted) return;
    final offline = ref.read(offlineProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final strings = context.edMeet;
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      final e = await ref.read(eventFromHitProvider)(title: input.title, hit: hit, minute: input.minute, length: input.length, colorIndex: input.colorIndex);
      showAppSnackBar(messenger..hideCurrentSnackBar(), offline ? offlineCopy(l10n, container.read(syncBlockProvider), strings.savedOffline, saved: true) : strings.createdEvent(e.title), action: SnackBarAction(label: strings.view, onPressed: () => router.push(eventPath(e.id))));
    } on CalendarException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.edMeet.toEventTitle, backLabel: context.edMeet.back, onBack: () => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}')),
          Expanded(child: _body(t, canEdit, offline)),
        ]),
      ),
    );
  }

  Widget _body(AppTokens t, bool canEdit, bool offline) {
    if (_failed) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(context.edMeet.loadError, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700)),
          const SizedBox(height: AppTokens.s4),
          PillButton(label: context.edMeet.retry, kind: BtnKind.tonal, expand: false, onTap: _load),
        ]),
      );
    }
    final doc = _doc;
    if (doc == null) return const Center(child: CircularProgressIndicator());
    final now = viewerWall(ref.read(clockProvider)(), ref.read(profileTzProvider));
    var n = 0;
    final rows = <Widget>[];
    for (final b in doc.blocks) {
      if (b.kind == DocBlockKind.table || b.text.trim().isEmpty) continue;
      final hits = parseDateHits(b.text, now, lang: QuickLang.fromCode(context.l10n.localeName));
      final heading = b.kind == DocBlockKind.heading;
      final base = ts(heading ? t.ink : t.ink2, heading ? AppTokens.tH : AppTokens.tBody, w: heading ? FontWeight.w700 : FontWeight.w400, h: 1.5);
      final spans = <InlineSpan>[];
      var at = 0;
      for (final h in hits) {
        if (h.start > at) spans.add(TextSpan(text: b.text.substring(at, h.start)));
        final idx = n++;
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Semantics(
            button: canEdit,
            label: context.edMeet.hitLabel(h.text),
            excludeSemantics: true, enabled: canEdit, onTap: canEdit ? () => _create(b.text, h, h.start) : null,
            child: GestureDetector(
              key: Key('toevent-hit-$idx'),
              onTap: canEdit ? () => _create(b.text, h, h.start) : null,
              child: Text(h.text, style: base.copyWith(color: t.primary, fontWeight: FontWeight.w700, decoration: TextDecoration.underline, decorationStyle: TextDecorationStyle.dotted, decorationColor: t.primary)),
            ),
          ),
        ));
        at = h.end;
      }
      if (at < b.text.length) spans.add(TextSpan(text: b.text.substring(at)));
      rows.add(Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: Text.rich(TextSpan(style: base, children: spans))));
    }
    return ListView(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s8), children: [
      Semantics(header: true, child: Text(doc.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
      const SizedBox(height: AppTokens.s3),
      if (offline) ...[NoteBox(key: Key('toevent-offline'), icon: 'cloud_off', tone: NoteTone.warn, text: offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.edMeet.toEventOffline)), const SizedBox(height: AppTokens.s3)],
      if (!canEdit) ...[NoteBox(key: Key('toevent-viewer'), icon: 'lock', text: context.edMeet.toEventViewer), const SizedBox(height: AppTokens.s3)],
      if (n == 0)
        NoteBox(key: Key('toevent-empty'), icon: 'calendar', text: context.edMeet.noMatch)
      else
        NoteBox(icon: 'calendar', text: context.edMeet.toEventHint),
      const SizedBox(height: AppTokens.s4),
      ...rows,
    ]);
  }
}
