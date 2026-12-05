import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/ids.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/meeting/meeting_agenda.dart';
import '../../data/meeting/meeting_capture.dart';
import '../../data/meeting/meeting_timer.dart';
import '../../data/models/member.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/editor_providers.dart';
import '../../data/providers/meeting_mode_providers.dart';
import '../../data/providers/members_providers.dart';
import 'meeting_mode_sheets.dart';
import 'meeting_mode_strings.dart';

/// SCR-EVN-MEETING (Gói WP-09) — bấm giờ chương trình họp, ghi nhanh quyết định và việc vào ghi chú họp, rồi xem tóm tắt.
/// Đồng hồ tính từ `clockProvider` (kiểm thử được); người chỉ xem vẫn xem được đồng hồ nhưng không ghi được.
class MeetingModePage extends ConsumerStatefulWidget {
  const MeetingModePage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<MeetingModePage> createState() => _MeetingModePageState();
}

class _MeetingModePageState extends ConsumerState<MeetingModePage> {
  NoteDocument? _doc;
  MeetingTimer? _timer;
  Timer? _tick;
  bool _failed = false, _allowPop = false, _saved = false;
  int _decisions = 0, _tasks = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  DateTime _now() => ref.read(clockProvider)().toUtc();

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final d = await ref.read(noteDocumentsRepositoryProvider).load(widget.noteId);
      if (!mounted) return;
      setState(() {
        _doc = d;
        _timer = MeetingTimer.start(agendaOrDefault(d), _now());
      });
      _tick ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  bool get _finished => _timer?.status == TimerStatus.finished;

  void _toast(String s) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(s)));

  Future<bool> _apply(NoteDocument Function(NoteDocument) f) async {
    try {
      final saved = await ref.read(meetingNoteEditProvider)(widget.noteId, f);
      if (mounted) setState(() => _doc = saved);
      return true;
    } on MeetingModeException catch (e) {
      if (mounted) _toast(e.message);
      return false;
    }
  }

  Future<void> _decision() async {
    final text = await showMeetingDecisionSheet(context);
    if (text == null || !mounted) return;
    if (await _apply((d) => addDecision(d, text, newId: newUuid)) && mounted) {
      setState(() => _decisions++);
      _toast(MeetingModeStrings.decisionSaved);
    }
  }

  Future<void> _task() async {
    final now = ref.read(clockProvider)();
    List<Member> members;
    try {
      members = await ref.read(membersProvider.future);
    } catch (_) {
      members = const []; // chưa nạp được danh sách: vẫn thêm việc được, chỉ không giao
    }
    if (!mounted) return;
    final input = await showMeetingTaskSheet(context, members: members, today: DateTime(now.year, now.month, now.day));
    if (input == null || !mounted) return;
    if (await _apply((d) => addMeetingTask(d, input.text, assignee: input.assignee, due: input.due, newId: newUuid)) && mounted) {
      setState(() => _tasks++);
      _toast(MeetingModeStrings.taskSaved);
    }
  }

  String _summary() {
    final t = _timer!, now = _now();
    return summaryText(_doc!.title, t.items, [for (var i = 0; i < t.items.length; i++) t.elapsedOf(i, now)], decisions: _decisions, tasks: _tasks);
  }

  Future<void> _confirmExit() async {
    if (_timer == null || _finished) return _leave();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(MeetingModeStrings.exitTitle),
        content: const Text(MeetingModeStrings.exitBody),
        actions: [
          TextButton(key: const Key('meeting-exit-stay'), onPressed: () => Navigator.of(ctx).pop(false), child: const Text(MeetingModeStrings.stay)),
          TextButton(key: const Key('meeting-exit-leave'), onPressed: () => Navigator.of(ctx).pop(true), child: const Text(MeetingModeStrings.leave)),
        ],
      ),
    );
    if (ok == true) _leave();
  }

  void _leave() {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}');
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return PopScope(
      canPop: _allowPop || _finished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Row(children: [
              Expanded(child: SubpageBar(title: MeetingModeStrings.title, backLabel: MeetingModeStrings.back, onBack: _confirmExit)),
              if (_timer != null && !_finished)
                Padding(padding: const EdgeInsets.only(right: AppTokens.s3), child: KeyedSubtree(key: const Key('meeting-finish'), child: PillButton(label: MeetingModeStrings.finish, kind: BtnKind.tonal, expand: false, small: true, onTap: () => setState(() => _timer = _timer!.finish(_now()))))),
            ]),
            Expanded(child: _body(t)),
          ]),
        ),
      ),
    );
  }

  Widget _body(AppTokens t) {
    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s6),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(MeetingModeStrings.loadError, key: const Key('meeting-error'), style: ts(t.ink, AppTokens.tH, w: FontWeight.w700), textAlign: TextAlign.center),
            const SizedBox(height: AppTokens.s4),
            KeyedSubtree(key: const Key('meeting-retry'), child: PillButton(label: MeetingModeStrings.retry, kind: BtnKind.tonal, expand: false, onTap: _load)),
          ]),
        ),
      );
    }
    final timer = _timer, doc = _doc;
    if (timer == null || doc == null) return const Center(child: CircularProgressIndicator());
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final now = _now();
    return ListView(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s8), children: [
      Semantics(header: true, child: Text(doc.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
      const SizedBox(height: AppTokens.s3),
      if (offline) ...[const NoteBox(key: Key('meeting-offline'), icon: 'cloud_off', tone: NoteTone.warn, text: MeetingModeStrings.offline), const SizedBox(height: AppTokens.s3)],
      if (!canEdit) ...[const NoteBox(key: Key('meeting-viewer-note'), icon: 'lock', text: MeetingModeStrings.viewerNotice), const SizedBox(height: AppTokens.s3)],
      if (_finished) ..._summary_(t, timer, now, canEdit) else ..._running(t, timer, now, canEdit),
    ]);
  }

  List<Widget> _running(AppTokens t, MeetingTimer timer, DateTime now, bool canEdit) {
    final i = timer.index, item = timer.items[i];
    final elapsed = timer.elapsedOf(i, now), over = timer.overrun(i, now);
    final fraction = item.planned.inSeconds == 0 ? 1.0 : (elapsed.inSeconds / item.planned.inSeconds).clamp(0.0, 1.0);
    final paused = timer.status == TimerStatus.paused;
    final last = i == timer.items.length - 1;
    return [
      Container(
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: over > Duration.zero ? t.danger : t.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(MeetingModeStrings.itemOf(i + 1, timer.items.length), style: ts(t.ink3, AppTokens.tSm, w: FontWeight.w600)),
          const SizedBox(height: AppTokens.s1),
          Text(item.title, maxLines: 3, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w700)),
          const SizedBox(height: AppTokens.s3),
          Semantics(
            liveRegion: false,
            label: MeetingModeStrings.clock(elapsed),
            excludeSemantics: true,
            child: Text(MeetingModeStrings.clock(elapsed), key: const Key('meeting-time'), style: ts(over > Duration.zero ? t.danger : t.ink, AppTokens.tDisplay, w: FontWeight.w800).copyWith(fontFamily: AppTokens.fontMono, fontFamilyFallback: AppTokens.fontMonoFallback)),
          ),
          const SizedBox(height: AppTokens.s2),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.rPill),
            child: LinearProgressIndicator(value: fraction, minHeight: AppTokens.s2, backgroundColor: t.surface3, color: over > Duration.zero ? t.danger : t.primary),
          ),
          const SizedBox(height: AppTokens.s2),
          Text(over > Duration.zero ? MeetingModeStrings.over(MeetingModeStrings.clock(over)) : paused ? MeetingModeStrings.paused : MeetingModeStrings.planned(item.planned.inMinutes), style: ts(over > Duration.zero ? t.danger : t.ink2, AppTokens.tSm, w: FontWeight.w600)),
        ]),
      ),
      const SizedBox(height: AppTokens.s3),
      Row(children: [
        Expanded(child: KeyedSubtree(key: const Key('meeting-pause'), child: PillButton(label: paused ? MeetingModeStrings.resume : MeetingModeStrings.pause, kind: BtnKind.outline, leading: paused ? 'check' : 'clock', onTap: () => setState(() => _timer = paused ? timer.resume(_now()) : timer.pause(_now()))))),
        const SizedBox(width: AppTokens.s2),
        Expanded(child: KeyedSubtree(key: const Key('meeting-next'), child: PillButton(label: last ? MeetingModeStrings.finishMeeting : MeetingModeStrings.next, onTap: () => setState(() => _timer = timer.next(_now()))))),
      ]),
      if (canEdit) ...[
        const SizedBox(height: AppTokens.s3),
        Row(children: [
          Expanded(child: KeyedSubtree(key: const Key('meeting-decision'), child: PillButton(label: MeetingModeStrings.decision, kind: BtnKind.tonal, leading: 'note', onTap: _decision))),
          const SizedBox(width: AppTokens.s2),
          Expanded(child: KeyedSubtree(key: const Key('meeting-task'), child: PillButton(label: MeetingModeStrings.addTask, kind: BtnKind.tonal, leading: 'checklist', onTap: _task))),
        ]),
        const SizedBox(height: AppTokens.s2),
        Text(MeetingModeStrings.counts(_decisions, _tasks), key: const Key('meeting-count'), style: ts(t.ink2, AppTokens.tSm)),
      ],
      const SizedBox(height: AppTokens.s5),
      Semantics(header: true, child: Text(MeetingModeStrings.agenda, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700))),
      const SizedBox(height: AppTokens.s2),
      for (var k = 0; k < timer.items.length; k++) _agendaRow(t, timer, k, now),
    ];
  }

  Widget _agendaRow(AppTokens t, MeetingTimer timer, int k, DateTime now) {
    final cur = k == timer.index, done = k < timer.index;
    return Container(
      key: Key('meeting-agenda-$k'),
      constraints: const BoxConstraints(minHeight: AppTokens.touch),
      padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
      child: Row(children: [
        AppIcon.sm(done ? 'check' : cur ? 'clock' : 'note', color: done ? t.success : cur ? t.primary : t.ink3),
        const SizedBox(width: AppTokens.s3),
        Expanded(child: Text(timer.items[k].title, style: ts(cur ? t.ink : t.ink2, AppTokens.tBody, w: cur ? FontWeight.w700 : FontWeight.w400))),
        const SizedBox(width: AppTokens.s2),
        Text('${MeetingModeStrings.clock(timer.elapsedOf(k, now))} / ${timer.items[k].planned.inMinutes}′', style: ts(t.ink3, AppTokens.tSm)),
      ]),
    );
  }

  List<Widget> _summary_(AppTokens t, MeetingTimer timer, DateTime now, bool canEdit) {
    final lines = _summary().split('\n');
    return [
      Container(
        key: const Key('meeting-summary'),
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(header: true, child: Text(MeetingModeStrings.summaryTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800))),
          const SizedBox(height: AppTokens.s3),
          for (final l in lines.skip(1)) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s2), child: Text(l, style: ts(t.ink, AppTokens.tBody, h: 1.4))),
        ]),
      ),
      const SizedBox(height: AppTokens.s4),
      Row(children: [
        Expanded(
          child: KeyedSubtree(
            key: const Key('meeting-share'),
            child: PillButton(
              label: MeetingModeStrings.share,
              kind: BtnKind.outline,
              leading: 'link',
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: _summary()));
                if (mounted) _toast(MeetingModeStrings.copied);
              },
            ),
          ),
        ),
        if (canEdit) ...[
          const SizedBox(width: AppTokens.s2),
          Expanded(
            child: KeyedSubtree(
              key: const Key('meeting-save'),
              child: PillButton(
                label: _saved ? MeetingModeStrings.savedToNote : MeetingModeStrings.saveToNote,
                leading: 'check',
                onTap: _saved
                    ? null
                    : () async {
                        final text = _summary();
                        if (await _apply((d) => appendSummary(d, text, newId: newUuid)) && mounted) {
                          setState(() => _saved = true);
                          _toast(MeetingModeStrings.savedToNote);
                        }
                      },
              ),
            ),
          ),
        ],
      ]),
      const SizedBox(height: AppTokens.s2),
      KeyedSubtree(key: const Key('meeting-done'), child: PillButton(label: MeetingModeStrings.done, kind: BtnKind.text, onTap: _leave)),
    ];
  }
}
