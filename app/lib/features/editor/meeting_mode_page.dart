import '../../core/widgets/late_toast.dart';
import '../../core/state/today.dart';
import 'dart:async';

import '../../l10n/error_l10n.dart';
import '../../l10n/l10n.dart';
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
import '../../core/widgets/discard_dialog.dart';
import '../../core/widgets/gone_banner.dart';
import '../../data/providers/database_providers.dart';
import '../../data/providers/silent_reload.dart';
import '../../data/providers/meeting_mode_providers.dart';
import '../../data/providers/workspace_admin_providers.dart';
import '../../data/providers/workspace_guard_providers.dart';
import '../../data/repositories/note_documents_repository.dart';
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
  var _fate = NoteFate.active;
  /// Thay đổi chưa ghi được vì ghi chú đã vào thùng rác hay mất: giữ lại để ghi sau khi khôi phục (Q291).
  final _pending = <({NoteDocument Function(NoteDocument) edit, VoidCallback onSaved})>[];
  late final NoteDocumentsRepository _repo = ref.read(noteDocumentsRepositoryProvider);
  late final String _wid = ref.read(currentWorkspaceIdProvider);

  @override
  void initState() {
    super.initState();
    _wid; // chốt không gian lúc mở
    _load();
  }

  @override
  void dispose() {
    _tick?.cancel();
    _reload.dispose();
    super.dispose();
  }

  DateTime _now() => ref.read(clockProvider)().toUtc();

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final d = await _repo.load(widget.noteId);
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

  /// Ghi [f] vào ghi chú rồi gọi [onSaved]. Ghi chú không còn dùng được thì giữ [f] lại và hiện dải báo.
  Future<void> _apply(NoteDocument Function(NoteDocument) f, VoidCallback onSaved) async {
    await _checkFate();
    if (!mounted) return;
    final item = (edit: f, onSaved: onSaved);
    if (_fate != NoteFate.active) return setState(() => _pending.add(item));
    final gone = LateToast(context);
    try {
      final saved = await ref.read(meetingNoteEditProvider)(widget.noteId, f);
      if (!mounted) return;
      setState(() => _doc = saved);
      onSaved();
    } on MeetingModeException catch (e) {
      if (!mounted) return gone.show(gone.l10n.errMsg(e.message));
      await _checkFate();
      if (!mounted) return;
      if (_fate != NoteFate.active) return setState(() => _pending.add(item));
      _toast(context.l10n.errMsg(e.message));
    }
  }

  late final _reload = SilentReload<NoteFate>(load: _readFate, apply: (f) => unawaited(_onFate(f)));

  Future<NoteFate> _readFate() async {
    final repo = _repo;
    return repo is! NoteFateSource || _doc == null ? NoteFate.active : (repo as NoteFateSource).fate(widget.noteId);
  }

  Future<void> _checkFate() async => _onFate(await _readFate());

  Future<void> _onFate(NoteFate fate) async {
    if (!mounted || fate == _fate) return;
    setState(() => _fate = fate);
    if (fate == NoteFate.active) await _flush();
  }

  Future<void> _flush() async {
    while (_pending.isNotEmpty && mounted && _fate == NoteFate.active) {
      final item = _pending.removeAt(0);
      await _apply(item.edit, item.onSaved);
    }
  }

  Future<void> _restore() async {
    await (_repo as NoteFateSource).restore(widget.noteId);
    await _checkFate();
  }

  /// Ghi chú đã bị xóa hẳn: giữ nội dung (kèm phần chưa ghi được) thành ghi chú mới.
  Future<void> _keepAsNew() async {
    // Mất quyền vào không gian: tạo ở đó sẽ thành thao tác chờ mồ côi.
    if (ref.read(lostWorkspaceIdsProvider).contains(_wid)) throw const DocumentException('', noAccess: true);
    var doc = _doc!;
    for (final p in _pending) {
      doc = p.edit(doc);
    }
    final copy = await _repo.create(doc.copyWith(id: ref.read(noteIdProvider)(), revision: 0, folderId: ''));
    if (!mounted) return;
    _pending.clear();
    setState(() => _allowPop = true);
    context.go('/notes/edit/${copy.id}');
  }

  Future<void> _decision() async {
    final text = await showMeetingDecisionSheet(context);
    if (text == null || !mounted) return;
    await _apply((d) => addDecision(d, text, newId: newUuid), () {
      setState(() => _decisions++);
      _toast(context.edMeet.decisionSaved);
    });
  }

  Future<void> _task() async {
    final today = readViewerToday(ref);
    List<Member> members;
    try {
      members = await ref.read(membersProvider.future);
    } catch (_) {
      members = const []; // chưa nạp được danh sách: vẫn thêm việc được, chỉ không giao
    }
    if (!mounted) return;
    final input = await showMeetingTaskSheet(context, members: members, today: today);
    if (input == null || !mounted) return;
    await _apply((d) => addMeetingTask(d, input.text, assignee: input.assignee, due: input.due, newId: newUuid), () {
      setState(() => _tasks++);
      _toast(context.edMeet.taskSaved);
    });
  }

  String _summary() {
    final t = _timer!, now = _now();
    return summaryText(_doc!.title, t.items, [for (var i = 0; i < t.items.length; i++) t.elapsedOf(i, now)], decisions: _decisions, tasks: _tasks);
  }

  Future<void> _confirmExit() async {
    if (_pending.isNotEmpty) {
      if (await confirmDiscard(context) && mounted) {
        _pending.clear();
        _leave();
      }
      return;
    }
    if (_timer == null || _finished) return _leave();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.edMeet.exitTitle),
        content: Text(ctx.edMeet.exitBody),
        actions: [
          TextButton(key: const Key('meeting-exit-stay'), onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.edMeet.stay)),
          TextButton(key: const Key('meeting-exit-leave'), onPressed: () => Navigator.of(ctx).pop(true), child: Text(ctx.edMeet.leave)),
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
    ref.listen(localWriteTickProvider, (_, _) => _reload.request());
    return PopScope(
      canPop: _allowPop || (_finished && _pending.isEmpty),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Row(children: [
              Expanded(child: SubpageBar(title: context.edMeet.title, backLabel: context.edMeet.back, onBack: _confirmExit)),
              if (_timer != null && !_finished)
                Padding(padding: const EdgeInsets.only(right: AppTokens.s3), child: KeyedSubtree(key: const Key('meeting-finish'), child: PillButton(label: context.edMeet.finish, kind: BtnKind.tonal, expand: false, small: true, onTap: () => setState(() => _timer = _timer!.finish(_now()))))),
            ]),
            if (_fate != NoteFate.active)
              GoneBanner(purged: _fate == NoteFate.purged, unsaved: _pending.isNotEmpty, canEdit: ref.watch(currentRoleProvider).canEdit, onRestore: _restore, onKeep: _keepAsNew, onClose: _confirmExit),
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
            Text(context.edMeet.loadError, key: const Key('meeting-error'), style: ts(t.ink, AppTokens.tH, w: FontWeight.w700), textAlign: TextAlign.center),
            const SizedBox(height: AppTokens.s4),
            KeyedSubtree(key: const Key('meeting-retry'), child: PillButton(label: context.edMeet.retry, kind: BtnKind.tonal, expand: false, onTap: _load)),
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
      if (offline) ...[NoteBox(key: Key('meeting-offline'), icon: 'cloud_off', tone: NoteTone.warn, text: context.edMeet.offline), const SizedBox(height: AppTokens.s3)],
      if (!canEdit) ...[NoteBox(key: Key('meeting-viewer-note'), icon: 'lock', text: context.edMeet.viewerNotice), const SizedBox(height: AppTokens.s3)],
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
          Text(context.edMeet.itemOf(i + 1, timer.items.length), style: ts(t.ink3, AppTokens.tSm, w: FontWeight.w600)),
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
          Text(over > Duration.zero ? context.edMeet.over(MeetingModeStrings.clock(over)) : paused ? context.edMeet.paused : context.edMeet.planned(item.planned.inMinutes), style: ts(over > Duration.zero ? t.danger : t.ink2, AppTokens.tSm, w: FontWeight.w600)),
        ]),
      ),
      const SizedBox(height: AppTokens.s3),
      Row(children: [
        Expanded(child: KeyedSubtree(key: const Key('meeting-pause'), child: PillButton(label: paused ? context.edMeet.resume : context.edMeet.pause, kind: BtnKind.outline, leading: paused ? 'check' : 'clock', onTap: () => setState(() => _timer = paused ? timer.resume(_now()) : timer.pause(_now()))))),
        const SizedBox(width: AppTokens.s2),
        Expanded(child: KeyedSubtree(key: const Key('meeting-next'), child: PillButton(label: last ? context.edMeet.finishMeeting : context.edMeet.next, onTap: () => setState(() => _timer = timer.next(_now()))))),
      ]),
      if (canEdit) ...[
        const SizedBox(height: AppTokens.s3),
        Row(children: [
          Expanded(child: KeyedSubtree(key: const Key('meeting-decision'), child: PillButton(label: context.edMeet.decision, kind: BtnKind.tonal, leading: 'note', onTap: _decision))),
          const SizedBox(width: AppTokens.s2),
          Expanded(child: KeyedSubtree(key: const Key('meeting-task'), child: PillButton(label: context.edMeet.addTask, kind: BtnKind.tonal, leading: 'checklist', onTap: _task))),
        ]),
        const SizedBox(height: AppTokens.s2),
        Text(context.edMeet.counts(_decisions, _tasks), key: const Key('meeting-count'), style: ts(t.ink2, AppTokens.tSm)),
      ],
      const SizedBox(height: AppTokens.s5),
      Semantics(header: true, child: Text(context.edMeet.agenda, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700))),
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
          Semantics(header: true, child: Text(context.edMeet.summaryTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800))),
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
              label: context.edMeet.share,
              kind: BtnKind.outline,
              leading: 'link',
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: _summary()));
                if (mounted) _toast(context.edMeet.copied);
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
                label: _saved ? context.edMeet.savedToNote : context.edMeet.saveToNote,
                leading: 'check',
                onTap: _saved
                    ? null
                    : () async {
                        final text = _summary();
                        await _apply((d) => appendSummary(d, text, newId: newUuid), () {
                          setState(() => _saved = true);
                          _toast(context.edMeet.savedToNote);
                        });
                      },
              ),
            ),
          ),
        ],
      ]),
      const SizedBox(height: AppTokens.s2),
      KeyedSubtree(key: const Key('meeting-done'), child: PillButton(label: context.edMeet.done, kind: BtnKind.text, onTap: _confirmExit)),
    ];
  }
}
