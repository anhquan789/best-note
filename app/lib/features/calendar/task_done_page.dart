import '../../l10n/formats.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/models/day_task.dart';
import '../../data/models/note_document.dart';
import '../../data/tasks/note_tasks.dart';
import '../../l10n/l10n.dart';

/// Độ trễ lưu của mô phỏng (đủ để thấy trạng thái loading).
const doneSaveLatency = Duration(milliseconds: 400);

enum _Side { calendar, note }

class _Hist {
  const _Hist(this.done, this.by, this.at);
  final bool done;
  final String by, at;
}

/// SCR-DAY-DONE (Gói WP-09, lát 3): đánh dấu hoàn thành ở cả Lịch và Ghi chú — MỘT việc, hai nơi. Mô phỏng dùng đúng logic thật
/// (`applyTaskToDocument` đẩy trạng thái từ việc sang khối ghi chú, `syncTaskFromDocument` kéo ngược lại) với độ trễ lưu để thấy trạng thái loading.
/// Lỗi lưu thì hoàn tác ở cả hai nơi và báo; người chỉ xem/bình luận không tick được; ngoại tuyến vẫn tick (áp dụng trên máy).
class TaskDonePage extends ConsumerStatefulWidget {
  const TaskDonePage({super.key});

  @override
  ConsumerState<TaskDonePage> createState() => _TaskDonePageState();
}

NoteDocument _initialDoc() => const NoteDocument(id: 'demo', title: 'demo', blocks: [DocBlock(id: 'k', kind: DocBlockKind.task, text: 'task')]);
DayTask _initialTask() => DayTask.dated(id: 'dt', title: 'task', dueDate: DateTime(2026, 12, 7), noteId: 'demo', blockId: 'k', revision: 1);

class _TaskDonePageState extends ConsumerState<TaskDonePage> {
  var _task = _initialTask();
  var _doc = _initialDoc();
  _Side? _pending;
  var _failNext = false, _error = false;
  final _hist = <_Hist>[];
  var _clock = 0;

  String _stamp() {
    _clock++;
    final m = 30 + _clock;
    return formatClock(context.l10n.localeName, 9, m);
  }

  Future<void> _tick(_Side side) async {
    if (!ref.read(currentRoleProvider).canEdit || _pending != null) return;
    setState(() {
      _pending = side;
      _error = false;
    });
    await Future<void>.delayed(doneSaveLatency);
    if (!mounted) return;
    setState(() {
      _pending = null;
      if (_failNext) {
        _failNext = false;
        _error = true; // không đổi gì: hoàn tác ở cả hai nơi
        return;
      }
      _apply(side, context.l10n.taskDoneMe);
    });
  }

  /// Đổi trạng thái xong từ [side] rồi đồng bộ sang nơi kia bằng logic thật.
  void _apply(_Side side, String by) {
    final next = !_task.done;
    if (side == _Side.calendar) {
      _task = _task.copyWith(done: next);
      _doc = applyTaskToDocument(_doc, _task);
    } else {
      _doc = _doc.copyWith(blocks: [for (final b in _doc.blocks) b.copyWith(done: next)]);
      _task = syncTaskFromDocument(_task, _doc).task;
    }
    _hist.add(_Hist(next, by, _stamp()));
  }

  void _reset() => setState(() {
        _task = _initialTask();
        _doc = _initialDoc();
        _hist.clear();
        _error = false;
        _failNext = false;
        _pending = null;
        _clock = 0;
      });

  Widget _check(BuildContext context, {required _Side side, required bool done, required bool canEdit}) {
    final t = context.tokens;
    final key = side == _Side.calendar ? 'dn-cal' : 'dn-note';
    final loading = _pending == side;
    return Semantics(
      key: Key('$key-check'),
      button: true,
      checked: done,
      enabled: canEdit && _pending == null,
      label: '${context.l10n.taskDoneTaskTitle}${loading ? '. ${context.l10n.taskDoneSaving}' : ''}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canEdit && _pending == null ? () => _tick(side) : null,
        child: SizedBox(
          width: AppTokens.touch,
          height: AppTokens.touch,
          child: Center(
            child: loading
                ? SizedBox(key: Key('$key-loading'), width: AppTokens.s6, height: AppTokens.s6, child: Padding(padding: const EdgeInsets.all(AppTokens.s1), child: CircularProgressIndicator(strokeWidth: AppTokens.strokeStrong, color: t.primary)))
                : Container(
                    width: AppTokens.s6,
                    height: AppTokens.s6,
                    decoration: BoxDecoration(color: done ? t.primary : null, shape: BoxShape.circle, border: Border.all(color: done ? t.primary : t.ink3, width: AppTokens.strokeStrong)),
                    child: done ? AppIcon('check', size: AppTokens.s4, color: t.primaryInk) : null,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, {required _Side side, required bool done, required bool canEdit}) {
    final t = context.tokens;
    final key = side == _Side.calendar ? 'dn-cal' : 'dn-note';
    return Container(
      key: Key('$key-row'),
      constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      padding: const EdgeInsets.only(right: AppTokens.s3),
      child: Row(children: [
        _check(context, side: side, done: done, canEdit: canEdit),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.l10n.taskDoneTaskTitle, style: ts(done ? t.ink3 : t.ink, AppTokens.tBody, w: FontWeight.w600, h: 1.3).copyWith(decoration: done ? TextDecoration.lineThrough : null)),
              if (side == _Side.calendar) Text(context.l10n.taskDoneTaskSub, style: ts(t.ink3, AppTokens.tXs)),
            ]),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final done = _task.done;
    final noteDone = _doc.blocks.first.done;
    final last = _hist.isEmpty ? null : _hist.last;

    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(
        title: context.l10n.taskDoneTitle,
        backLabel: context.l10n.commonBack,
        fallbackRoute: '/calendar',
        children: [
          if (offline) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('dn-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.taskDoneOffline)),
          Text(context.l10n.taskDoneLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          if (!canEdit) Padding(padding: EdgeInsets.only(top: AppTokens.s3), child: NoteBox(key: Key('dn-viewer'), tone: NoteTone.info, icon: 'lock', text: context.l10n.taskDoneViewer)),
          const SizedBox(height: AppTokens.s4),
          Text(context.l10n.taskDoneCalHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s2),
          _row(context, side: _Side.calendar, done: done, canEdit: canEdit),
          const SizedBox(height: AppTokens.s4),
          Text(context.l10n.taskDoneNoteHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s1),
          Text(context.l10n.taskDoneNoteTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s2),
          _row(context, side: _Side.note, done: noteDone, canEdit: canEdit),
          const SizedBox(height: AppTokens.s4),
          if (_error) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('dn-error'), tone: NoteTone.danger, icon: 'alert', text: context.l10n.taskDoneError)),
          Container(
            key: Key(done ? 'dn-status-done' : 'dn-status-open'),
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(color: done ? t.successSoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
            child: Row(children: [
              AppIcon(done ? 'check' : 'clock', color: done ? t.success : t.ink3),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(done && last != null ? context.l10n.taskDoneDone(last.by, last.at) : (done ? context.l10n.taskDoneDone(context.l10n.taskDoneHa, '09:30') : context.l10n.taskDoneOpen), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
                    Text(context.l10n.taskDoneAssignee, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: AppTokens.s3),
          PillButton(key: const Key('dn-undo'), label: context.l10n.taskDoneUndo, kind: BtnKind.tonal, leading: 'undo', onTap: canEdit && _hist.isNotEmpty && _pending == null ? () => _tick(_Side.calendar) : null),
          const SizedBox(height: AppTokens.s4),
          Text(context.l10n.taskDoneHistHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s2),
          if (_hist.isEmpty)
            Text(context.l10n.taskDoneHistEmpty, style: ts(t.ink3, AppTokens.tSm))
          else
            for (var i = 0; i < _hist.length && i < 4; i++)
              Padding(
                key: Key('dn-hist-$i'),
                padding: const EdgeInsets.only(bottom: AppTokens.s1),
                child: Text(_hist[_hist.length - 1 - i].done ? context.l10n.taskDoneHistDone(_hist[_hist.length - 1 - i].by, _hist[_hist.length - 1 - i].at) : context.l10n.taskDoneHistUndone(_hist[_hist.length - 1 - i].by, _hist[_hist.length - 1 - i].at), style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
              ),
          const SizedBox(height: AppTokens.s5),
          Text(context.l10n.taskDoneLabHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            _Chip(key: const Key('dn-remote'), label: context.l10n.taskDoneRemote, selected: false, onTap: () => setState(() => _apply(_Side.calendar, context.l10n.taskDoneHa))),
            _Chip(key: const Key('dn-fail'), label: context.l10n.taskDoneFailNext, selected: _failNext, onTap: () => setState(() => _failNext = !_failNext)),
          ]),
          const SizedBox(height: AppTokens.s3),
          PillButton(key: const Key('dn-reset'), label: context.l10n.taskDoneReset, kind: BtnKind.outline, onTap: _reset),
        ],
      ),
    );
  }
}

/// Nút chọn dạng viên thuốc (bật/tắt) của phòng thử.
class _Chip extends StatelessWidget {
  const _Chip({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          decoration: BoxDecoration(color: selected ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: selected ? t.primary : t.line)),
          child: Text(label, style: ts(selected ? t.primary : t.ink2, AppTokens.tBody, w: FontWeight.w700)),
        ),
      ),
    );
  }
}
