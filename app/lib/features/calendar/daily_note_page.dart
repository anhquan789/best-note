import '../../core/widgets/late_toast.dart';
import '../../core/widgets/route_guard.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'widgets/range_need.dart';
import '../../data/providers/calendar_providers.dart';
import '../../core/widgets/sync_text.dart';
import '../../core/state/app_state.dart';
import '../../core/state/now.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_dates.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/discard_dialog.dart';
import '../../core/widgets/gone_banner.dart';
import '../../data/daily/daily_note.dart';
import '../../data/models/day_task.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/daily_providers.dart';
import '../../data/providers/database_providers.dart';
import '../../data/providers/workspace_admin_providers.dart';
import '../../data/providers/editor_providers.dart';
import '../../data/providers/silent_reload.dart';
import '../../data/providers/tasks_providers.dart';
import '../../data/repositories/note_documents_repository.dart';
import '../../l10n/l10n.dart';
import 'widgets/day_tasks.dart';
import '../../data/errors/err_code.dart';
import '../../l10n/error_l10n.dart';

/// SCR-DAY-DAILY — ghi chú hằng ngày (Q168): một ghi chú chung cho cả không gian mỗi ngày (mã cố định theo ngày, xem `data/daily/daily_note.dart`).
/// Chưa có thì hiện trạng thái trống (tạo khi chạm nút hoặc chèn mẫu); có rồi thì soạn thẳng, tự lưu sau một nhịp ngắn và khi rời màn.
/// Nút ngày trước/sau hoặc vuốt ngang đổi ngày; dưới ghi chú là các việc gắn với ghi chú này.
class DailyNotePage extends ConsumerStatefulWidget {
  const DailyNotePage({super.key, required this.day});
  final DateTime day;

  @override
  ConsumerState<DailyNotePage> createState() => _DailyNotePageState();
}

class _DailyNotePageState extends ConsumerState<DailyNotePage> {
  late DateTime _day = dayOf(widget.day);

  /// Vận tốc vuốt tối thiểu (px/giây) để tính là đổi ngày.
  static const _swipeVelocity = 300.0;

  /// Ghi chú đang mở đã vào thùng rác hay mất trong khi còn chữ chưa lưu: rời màn hay đổi ngày phải hỏi lại (Q291).
  var _blocked = false;

  Future<bool> _mayLeave() async {
    if (!_blocked) return true;
    if (!await confirmDiscard(context)) return false;
    if (mounted) setState(() => _blocked = false);
    return true;
  }

  Future<void> _shift(int n) async {
    if (await _mayLeave() && mounted) setState(() => _day = addDays(_day, n));
  }

  Future<void> _back() async {
    if (await _mayLeave() && mounted && isOnTop(context)) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final labels = ref.watch(calendarLabelsProvider);
    final today = dayOf(ref.watch(viewerNowProvider));
    final isToday = sameDay(_day, today);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    return PopScope(
      canPop: !_blocked,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Container(
            constraints: const BoxConstraints(minHeight: AppTokens.d56),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
            child: Row(children: [
              if (context.canPop()) _IconBtn(icon: 'arrow_left', label: context.l10n.dayBack, onTap: _back),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
                  child: Semantics(header: true, child: Text('${labels.dayLabel(_day)}${isToday ? ' · ${context.l10n.dayToday}' : ''}', style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.2))),
                ),
              ),
              _IconBtn(icon: 'chevron_l', label: context.l10n.dayPrevDay, onTap: () => _shift(-1)),
              _IconBtn(icon: 'chevron_r', label: context.l10n.dayNextDay, onTap: () => _shift(1)),
            ]),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (d) {
                final v = d.primaryVelocity ?? 0;
                if (v <= -_swipeVelocity) _shift(1);
                if (v >= _swipeVelocity) _shift(-1);
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s8),
                child: _DailyBody(
                  key: ValueKey(dateKey(_day)),
                  day: _day,
                  canEdit: canEdit,
                  mayLeave: _mayLeave,
                  onClose: _back,
                  onBlocked: (v) {
                    if (mounted && v != _blocked) setState(() => _blocked = v);
                  },
                ),
              ),
            ),
          ),
        ]),
      ),
      ),
    );
  }
}

class _DailyBody extends ConsumerStatefulWidget {
  const _DailyBody({super.key, required this.day, required this.canEdit, required this.mayLeave, required this.onClose, required this.onBlocked});
  final DateTime day;
  final bool canEdit;
  final Future<bool> Function() mayLeave;
  final VoidCallback onClose;
  final ValueChanged<bool> onBlocked;

  @override
  ConsumerState<_DailyBody> createState() => _DailyBodyState();
}

enum _Status { none, saved, failed }

class _DailyBodyState extends ConsumerState<_DailyBody> with WidgetsBindingObserver {
  /// Nhịp chờ sau lần gõ cuối trước khi tự lưu.
  static const _debounce = Duration(milliseconds: 600);

  final _ctl = TextEditingController();
  late final NoteDocumentsRepository _repo = ref.read(noteDocumentsRepositoryProvider);
  late final String Function() _newBlockId = ref.read(noteIdProvider);
  late final String _id = dailyNoteId(widget.day);
  late final String _key = dateKey(widget.day);
  NoteDocument? _doc;
  var _loaded = false;
  var _status = _Status.none;
  var _title = '';
  var _gone = false; // bị xóa ở máy khác trong lúc đang mở
  var _fate = NoteFate.active; // khác active: còn chữ chưa lưu mà ghi chú đã vào thùng rác hay bị xóa hẳn (Q291)
  late final String _wid = ref.read(currentWorkspaceIdProvider);
  Timer? _timer;
  late LateToast _toastAfterLeave; // chụp sẵn: lưu nốt lúc rời trang mà hỏng thì vẫn báo
  Future<void> _chain = Future<void>.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _wid; // chốt không gian lúc mở
    _newBlockId; // lần lưu nốt chạy sau khi trang đã đóng, lúc đó không còn đọc được `ref` (Q338)
    _repo.findNote(_id).then((found) async {
      // Có trong kho nhưng provider nói không có: đang ở thùng rác. Không mở ô soạn, chữ gõ vào sẽ lặng lẽ vào thùng rác.
      final d = found == null || !mounted || await ref.read(dailyNoteProvider(_key).future) == null ? null : found;
      if (!mounted) return;
      setState(() {
        _doc = d;
        _gone = found != null && d == null;
        _loaded = true;
        if (d != null) _ctl.text = dailyNoteText(d);
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _toastAfterLeave = LateToast(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _reload.dispose();
    if (widget.canEdit) unawaited(_persist()); // rời màn khi còn chữ chưa lưu thì lưu nốt
    _ctl.dispose();
    super.dispose();
  }

  /// Xuống nền: ghi ngay chữ đang chờ, hệ điều hành có thể đóng app trước khi hẹn giờ chạy (Q293).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.detached || !(_timer?.isActive ?? false)) return;
    _timer!.cancel();
    unawaited(_persist());
  }

  bool get _unsaved {
    final doc = _doc;
    return doc != null && _ctl.text != dailyNoteText(doc);
  }

  late final _reload = SilentReload<NoteFate>(load: _readFate, apply: (f) => unawaited(_onFate(f)));

  Future<NoteFate> _readFate() async {
    final repo = _repo;
    return repo is! NoteFateSource || _doc == null ? NoteFate.active : (repo as NoteFateSource).fate(_id);
  }

  Future<void> _checkFate() async => _onFate(await _readFate());

  /// Ghi chú còn dùng được không. Chỉ giữ chỗ khi có chữ chưa lưu; không có thì theo đường cũ (báo không còn).
  Future<void> _onFate(NoteFate fate) async {
    if (!mounted) return;
    if (fate == NoteFate.active) {
      if (_fate != NoteFate.active) await _resume();
    } else if (_fate != NoteFate.active || _unsaved) {
      _timer?.cancel();
      setState(() => _fate = fate);
      widget.onBlocked(_unsaved);
    }
  }

  Future<void> _resume() async {
    if (!mounted) return;
    setState(() => _fate = NoteFate.active);
    widget.onBlocked(false);
    await _persist();
  }

  Future<void> _restore() async {
    await (_repo as NoteFateSource).restore(_id);
    await _resume();
  }

  /// Ghi chú ngày đã bị xóa hẳn: tạo lại (cùng mã ngày) từ chữ đang có.
  Future<void> _recreate() async {
    final repo = ref.read(keepTextRepositoryProvider)(_wid, _repo);
    if (!identical(repo, _repo)) {
      // Mất quyền ở không gian này: cứu chữ sang không gian cá nhân bằng mã MỚI, vì ở đó có thể đã có ghi chú của chính ngày này.
      final copy = await repo.create(dailyDocument(id: _newBlockId(), title: _title, text: _ctl.text, newBlockId: _newBlockId));
      if (!mounted) return;
      widget.onBlocked(false);
      return context.pushReplacement('/notes/edit/${copy.id}');
    }
    _done(await _repo.create(dailyDocument(id: _id, title: _title, text: _ctl.text, newBlockId: _newBlockId)));
    setState(() => _fate = NoteFate.active);
    widget.onBlocked(false);
  }

  /// Bản mới của ghi chú ngày (kéo về từ máy khác). Đang có chữ chưa lưu thì KHÔNG đè: lượt lưu sẽ xử lý xung đột như thường.
  void _remote(NoteDocument? d) {
    if (!_loaded || (_timer?.isActive ?? false)) return;
    final cur = _doc;
    if (_ctl.text != (cur == null ? '' : dailyNoteText(cur))) return;
    if (d == null) {
      if (cur == null) return;
      setState(() {
        _doc = null;
        _gone = true;
        _ctl.clear();
      });
    } else if (cur == null || d.revision > cur.revision) {
      final at = _ctl.selection;
      final text = dailyNoteText(d);
      setState(() {
        _doc = d;
        _gone = false;
        _ctl.value = TextEditingValue(text: text, selection: at.isValid && at.end <= text.length ? at : TextSelection.collapsed(offset: text.length));
      });
    }
  }

  /// Xếp việc lưu vào hàng đợi để hai lần lưu liên tiếp không chạy chồng (revision phải theo thứ tự).
  Future<void> _persist() {
    if (_fate != NoteFate.active) return _chain;
    final text = _ctl.text;
    return _chain = _chain.then((_) => _save(text)).catchError((Object _) {});
  }

  Future<void> _save(String text) async {
    var doc = _doc;
    try {
      if (doc == null) {
        if (text.trim().isEmpty) return;
        doc = await _repo.create(dailyDocument(id: _id, title: _title, text: text, newBlockId: _newBlockId));
        // Máy khác đã tạo trước (cùng mã): create trả bản có sẵn, nên vẫn phải lưu phần vừa gõ lên bản đó.
        if (dailyNoteText(doc) == text) {
          _done(doc);
          return;
        }
      }
      if (dailyNoteText(doc) == text) return; // không đổi: không ghi (giữ nguyên khối công việc/tiêu đề của ghi chú tạo ở nơi khác)
      NoteDocument edited(NoteDocument base) => base.copyWith(blocks: dailyDocument(id: base.id, title: base.title, text: text, newBlockId: _newBlockId).blocks);
      try {
        _done(await _repo.save(edited(doc)));
      } on DocumentException catch (e) {
        final remote = e.remote;
        if (remote == null) rethrow;
        _done(await _repo.save(edited(remote))); // xung đột: ghi đè lên bản mới nhất bằng văn bản đang soạn
      }
    } catch (e) {
      if (!mounted) return _toastAfterLeave.show(_toastAfterLeave.l10n.errMsg(failCode(e, ErrCode.actionFailed).msg));
      setState(() => _status = _Status.failed);
      await _checkFate();
    }
  }

  void _done(NoteDocument saved) {
    _doc = saved;
    if (!mounted) return;
    ref.invalidate(dailyNoteProvider(_key));
    setState(() => _status = _Status.saved);
  }

  void _onChanged(String _) {
    if (_fate != NoteFate.active) return widget.onBlocked(_unsaved);
    _timer?.cancel();
    _timer = Timer(_debounce, _persist);
  }

  Future<void> _create() async {
    await _persistText('');
    if (mounted) setState(() {});
  }

  /// Tạo ghi chú rỗng (chạm nút "Tạo ghi chú"): khác lần gõ, văn bản rỗng vẫn phải tạo.
  Future<void> _persistText(String text) async {
    final d = await _repo.create(dailyDocument(id: _id, title: _title, text: text, newBlockId: _newBlockId));
    _doc = d;
    _ctl.text = dailyNoteText(d);
    if (mounted) ref.invalidate(dailyNoteProvider(_key));
  }

  Future<void> _insertTemplate(CalendarLabels labels) async {
    final l = context.l10n;
    final tpl = dailyTemplate(labels.dayLabel(widget.day), goals: l.dailyTplGoals, done: l.dailyTplDone, blockers: l.dailyTplBlockers, tomorrow: l.dailyTplTomorrow);
    _timer?.cancel();
    if (_doc == null) {
      await _persistText(tpl);
    } else {
      _ctl.text = dailyInsertTemplate(tpl, _ctl.text);
      await _persist();
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final labels = ref.watch(calendarLabelsProvider);
    final offline = ref.watch(offlineProvider);
    ref.listen(localWriteTickProvider, (_, _) => _reload.request());
    ref.listen(dailyNoteProvider(_key), (_, next) {
      if (!next.isLoading && next.hasValue) _remote(next.value);
    });
    _title = '${l.dayDailyNote} · ${labels.dayLabel(widget.day)}';
    needCalendarRange(context, ref, ref.watch(calendarProvider).asData?.value, widget.day, widget.day);
    final tasks = (ref.watch(tasksProvider).value?.tasks ?? const <DayTask>[]).where((x) => x.noteId == _id).toList();
    final hasNote = _doc != null;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(AppTokens.s3),
        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AppIcon('users', color: t.primary),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.dailyBannerTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
              Text(l.dailyBannerSub, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: AppTokens.s3),
      if (_fate != NoteFate.active) ...[
        GoneBanner(purged: _fate == NoteFate.purged, unsaved: _unsaved, canEdit: widget.canEdit, onRestore: _restore, onKeep: _recreate, onClose: widget.onClose, inset: false),
        const SizedBox(height: AppTokens.s3),
      ],
      if (!_loaded)
        const SizedBox(height: AppTokens.d132)
      else if (_gone)
        NoteBox(tone: NoteTone.neutral, icon: 'trash', text: l.noteStyleNotFoundText)
      else if (!hasNote)
        _Ghost(day: widget.day, labels: labels, canEdit: widget.canEdit, onCreate: _create)
      else ...[
        Container(
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Semantics(
            label: l.dailyEditorLabel,
            textField: true,
            child: TextField(
            key: const Key('daily-editor'),
            controller: _ctl,
            readOnly: !widget.canEdit,
            minLines: 8,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            onChanged: _onChanged,
            style: ts(t.ink, AppTokens.tBody, h: 1.5),
            cursorColor: t.primary,
            decoration: InputDecoration(border: InputBorder.none, isCollapsed: true, hintText: l.dailyHint, hintStyle: ts(t.ink3, AppTokens.tBody)),
          ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppTokens.s2),
          child: Text(
            switch (_status) {
              _Status.saved => offline ? l.dailySavedOffline : l.dailySaved,
              _Status.failed => l.dailySaveFailed,
              _Status.none => '',
            },
            style: ts(_status == _Status.failed ? t.danger : t.ink3, AppTokens.tSm, w: FontWeight.w600),
          ),
        ),
      ],
      if (widget.canEdit && _loaded && !_gone)
        Padding(
          padding: const EdgeInsets.only(top: AppTokens.s2),
          child: Align(alignment: Alignment.centerLeft, child: PillButton(label: l.dailyTemplateBtn, kind: BtnKind.tonal, leading: 'template', expand: false, small: true, height: AppTokens.touch, onTap: () => _insertTemplate(labels))),
        ),
      Padding(
        padding: const EdgeInsets.only(top: AppTokens.s3),
        child: Row(children: [AppIcon.sm('arrow_right', color: t.ink3), const SizedBox(width: AppTokens.s1), Expanded(child: Text(l.dailySwipeHint, style: ts(t.ink3, AppTokens.tSm)))]),
      ),
      Padding(
        padding: const EdgeInsets.only(top: AppTokens.s4, bottom: AppTokens.s2),
        child: Semantics(header: true, child: Text(l.dailyTasksTitle, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800))),
      ),
      if (tasks.isEmpty)
        Text(l.dailyTasksNone, style: ts(t.ink3, AppTokens.tSm, h: 1.4))
      else
        for (final x in tasks) TaskLine(key: ValueKey('daily-task-${x.id}'), task: x, labels: labels, canEdit: widget.canEdit),
      Padding(
        padding: const EdgeInsets.only(top: AppTokens.s4),
        child: Center(child: PillButton(label: l.dailyToCalendar, kind: BtnKind.tonal, leading: 'calendar', expand: false, onTap: () async {
          if (await widget.mayLeave() && context.mounted) context.go('/calendar/date/$_key');
        })),
      ),
    ]);
  }
}

class _Ghost extends StatelessWidget {
  const _Ghost({required this.day, required this.labels, required this.canEdit, required this.onCreate});
  final DateTime day;
  final CalendarLabels labels;
  final bool canEdit;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppTokens.s5),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      child: Column(children: [
        AppIcon('calendar', color: t.ink3),
        const SizedBox(height: AppTokens.s2),
        Text(l.dailyGhostTitle(labels.dayMonth(day)), textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)),
        const SizedBox(height: AppTokens.s2),
        Consumer(builder: (context, ref, _) => Text(canEdit ? teamCopy(ref, l.dailyGhostText, solo: l.dailyGhostTextSolo) : l.dailyGhostViewOnly, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
        if (canEdit) ...[
          const SizedBox(height: AppTokens.s3),
          PillButton(label: l.dailyCreate, kind: BtnKind.primary, leading: 'plus', expand: false, onTap: onCreate),
        ],
      ]),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(button: true, label: label, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink)))));
  }
}
