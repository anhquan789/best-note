import '../../core/widgets/late_toast.dart';
import '../../data/sync/note_size.dart';
import '../../core/utils/paste_split.dart';
import '../../core/state/today.dart';
import '../../core/widgets/route_guard.dart';
import '../../data/errors/err_code.dart';
import 'dart:async';

import '../../l10n/error_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import '../../core/widgets/share_note_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/highlight_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/folder.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/recent_notes_providers.dart';
import '../../data/providers/editor_providers.dart';
import '../../data/providers/last_note_providers.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/notes_prefs.dart' show autoChecklistOf;
import '../../data/providers/sync_providers.dart';
import '../../data/sync/rejected_resolver.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/long_doc.dart';
import '../../core/utils/note_outline.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/utils/attachment_rules.dart';
import '../../data/providers/attachments_providers.dart';
import '../../data/providers/comments_providers.dart';
import '../../core/widgets/unread_badge.dart';
import '../../data/comments/comments.dart';
import 'editor_strings.dart';
import 'event_deleted_card.dart';
import 'event_note_header.dart';
import 'presence_bar.dart';
import 'event_note_strings.dart';
import '../../data/notes/editor_failure.dart';
import 'note_versions_strings.dart';
import 'save_template_sheet.dart';
import '../../core/widgets/gone_banner.dart';
import 'meeting_mode_strings.dart';
import 'note_checkdue_strings.dart';
import 'note_export_strings.dart';
import 'note_lock_gate.dart';
import 'note_lock_strings.dart';
import 'note_links_strings.dart';
import 'note_format_strings.dart';
import 'note_table_block.dart';
import 'note_view_strings.dart';
import 'text_style_sheet.dart';
import 'inline_style_controller.dart';
import '../../core/utils/inline_spans.dart';
import '../../core/utils/calendar_labels.dart';
import '../../data/models/day_task.dart';
import '../../data/models/member.dart';
import '../../data/providers/folders_providers.dart';
import '../../data/providers/members_providers.dart';
import '../../data/providers/note_lock_providers.dart';
import '../../data/providers/reminder_providers.dart' show remindersAvailableProvider;
import '../../data/providers/tasks_providers.dart';
import '../../data/repositories/tasks_repository.dart';
import '../../data/tasks/note_tasks.dart';
import '../../core/widgets/assign_task_sheet.dart';
import '../../data/repositories/note_documents_repository.dart';
import '../../core/state/haptics.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/entry_providers.dart';

/// Điểm vào từ router: làm sạch tham số URL (không đáng tin) rồi mở [EditorPage].
/// `start` ngoài {blank, checklist, template} thành `blank`; `folder` không tồn tại thì bỏ qua.
class EditorRoute extends ConsumerWidget {
  const EditorRoute({super.key, this.noteId = '', this.start = 'blank', this.folderId = '', this.templateId = ''});
  final String noteId, start, folderId, templateId;

  static const validStarts = {'blank', 'checklist', 'template'};
  static String sanitizeStart(String s) => validStarts.contains(s) ? s : 'blank';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folders = ref.watch(foldersProvider);
    if (noteId.isEmpty && folderId.isNotEmpty && !folders.hasValue && !folders.hasError) {
      return ColoredBox(color: context.tokens.bg, child: const SafeArea(child: NotesSkeleton()));
    }
    final list = folders.asData?.value ?? const <Folder>[];
    final kind = sanitizeStart(start);
    final args = EditorArgs(
      noteId: noteId,
      start: kind,
      folderId: list.any((f) => f.id == folderId) ? folderId : '',
      templateId: kind == 'template' ? templateId : '',
    );
    return noteId.isEmpty ? EditorPage(args: args) : NoteLockGate(noteId: noteId, child: EditorPage(args: args));
  }
}

/// SCR-EDIT-NOTE — trình soạn thảo theo khối (tiêu đề, đoạn, tiêu đề mục, việc cần làm), tự lưu, ngoại tuyến vẫn sửa.
/// Trạng thái: default, new, loading, error (thử lại), không có quyền xem, chỉ đọc (người xem/bình luận), ngoại tuyến.
/// TODO(chờ chủ dự án): cộng tác thời gian thực (Yjs), xem docs/R4-SPIKE-REPORT.md;
/// hiện chưa chọn thư viện soạn thảo (flutter_quill hay AppFlowy) nên dùng ô nhập gốc của Flutter, mô hình khối giữ nguyên khi đổi.
class EditorPage extends ConsumerStatefulWidget {
  const EditorPage({super.key, required this.args});
  final EditorArgs args;

  @override
  ConsumerState<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<EditorPage> with WidgetsBindingObserver {
  final _title = TextEditingController();
  /// Tiêu đề chỉ tự nhận con trỏ tới khi đã nhận lần đầu: ô bị dựng lại (đổi giữa thân ngắn và thân dài) không giành lại (Q409).
  bool _titleMayAutofocus = true;
  late final _titleNode = FocusNode()..addListener(_onTitleFocus);
  void _onTitleFocus() {
    if (_titleNode.hasFocus) _titleMayAutofocus = false;
  }

  final _ctrls = <String, InlineStyleController>{};
  final _nodes = <String, FocusNode>{};
  String? _focused;
  final _rowKeys = <String, GlobalKey>{};
  final _scroll = ScrollController();

  // Ghi chú dài (SCR-EDIT-LONG): dựng lười, nhảy tới khối bằng ước lượng rồi hiệu chỉnh.
  final _headKey = GlobalKey();
  final _section = ValueNotifier<String?>(null);
  List<DocBlock>? _longBlocks;
  LongDocLayout? _layout;
  double _rowExtent = 0;
  List<OutlineBlock> _longOutline = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(_onScroll);
    // Ghi nhớ "đã mở" khi nội dung tải được (ghi chú mới chưa có mã thì chờ tới lần mở sau).
    ref.listenManual(editorProvider(widget.args).select((v) => v.asData?.value.doc.id ?? ''), (_, id) {
      if (id.isEmpty || widget.args.noteId.isEmpty) return;
      Future.microtask(() {
        if (mounted) ref.read(recentNotesProvider.notifier).opened(id);
      });
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _section.dispose();
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _title.dispose();
    _titleNode.dispose();
    for (final c in _ctrls.values) {
      c.dispose();
    }
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  /// Bị màn khác che (màn con, bảng trượt) thì tiêu đề bỏ con trỏ: Android ẩn bàn phím không bỏ con trỏ, quay lại sẽ bật lại (Q409).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false && _titleNode.hasFocus) _titleNode.unfocus();
  }

  /// Xuống nền thì hệ điều hành có thể đóng app trước khi hẹn giờ tự lưu chạy: ghi ngay phần đang chờ (Q293).
  /// `flush` không ghi khi không có gì mới và dừng khi lưu lỗi, xung đột hay ghi chú ở thùng rác.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.detached) return;
    unawaited(ref.read(editorProvider(widget.args).notifier).flush());
  }

  /// Ghi nhớ ghi chú vừa sửa cho "Mở lại ghi chú đang sửa dở" (chỉ mã, một lần cho mỗi lần mở màn).
  bool _markedEdited = false;
  void _markEdited(String noteId) {
    if (_markedEdited || noteId.isEmpty) return;
    _markedEdited = true;
    ref.read(lastEditedNoteProvider.notifier).set(noteId);
  }

  InlineStyleController _ctrlFor(DocBlock b) {
    final c = _ctrls.putIfAbsent(b.id, () => InlineStyleController(text: b.text, spans: b.spans));
    if (c.text != b.text) {
      c.text = b.text;
      c.spans = b.spans;
    } else if (!(_nodes[b.id]?.hasFocus ?? false) && !listEquals(c.spans, b.spans)) {
      c.spans = b.spans; // định dạng đổi từ nơi khác (gộp bản, khôi phục); ô đang gõ thì tự giữ định dạng của nó
    }
    return c;
  }

  /// Bật/tắt [flag] (đậm, nghiêng, gạch chân) cho phần chữ đang chọn của khối đang chạm; chưa chọn chữ thì nhắc chọn trước.
  void _toggleInline(int flag) {
    final id = _focused;
    final c = id == null ? null : _ctrls[id];
    final sel = c?.selection;
    if (id == null || c == null || sel == null || !sel.isValid || sel.isCollapsed) return _toast(context.l10n.edInlineSelectFirst);
    c.spans = toggleStyle(c.spans, sel.start, sel.end, flag, c.text.length);
    ref.read(editorProvider(widget.args).notifier).setSpans(id, c.spans);
    _markEdited(ref.read(editorProvider(widget.args)).asData?.value.doc.id ?? '');
  }

  /// Cờ định dạng áp cho CẢ vùng chọn của khối đang chạm (để nút B/I/U hiện trạng thái bật).
  int _activeInline() {
    final c = _focused == null ? null : _ctrls[_focused];
    final sel = c?.selection;
    if (c == null || sel == null || !sel.isValid || sel.isCollapsed) return 0;
    var f = 0;
    for (final flag in [styleBold, styleItalic, styleUnderline]) {
      if (rangeHasStyle(c.spans, sel.start, sel.end, flag)) f |= flag;
    }
    return f;
  }

  Future<void> _keepAsNew() async {
    final id = await ref.read(editorProvider(widget.args).notifier).keepAsNew();
    if (id != null && mounted) context.pushReplacement('/notes/edit/$id');
  }

  FocusNode _nodeFor(String id) => _nodes.putIfAbsent(id, () => FocusNode()..addListener(() => _onFocus(id)));

  void _onFocus(String id) {
    if (_nodes[id]?.hasFocus ?? false) setState(() => _focused = id);
  }

  Future<void> _close() async {
    final notifier = ref.read(editorProvider(widget.args).notifier);
    var saved = true;
    try {
      saved = await notifier.close();
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    if (!saved) {
      // Còn chữ chưa lưu được: không im lặng bỏ. (Offline-first sẽ ghi bản nháp xuống Drift ở M2.)
      final conflict = ref.read(editorProvider(widget.args)).asData?.value.save == SaveStatus.conflict;
      final leave = await showDialog<bool>(context: context, builder: (_) => _LeaveDialog(conflict: conflict));
      if (leave != true || !mounted) return;
    }
    if (mounted && isOnTop(context)) context.canPop() ? context.pop() : context.go('/notes');
  }

  Future<void> _resolveConflict() async {
    final notifier = ref.read(editorProvider(widget.args).notifier);
    final keepMine = await showDialog<bool>(context: context, builder: (_) => _ConflictDialog(remoteTitle: notifier.remote?.title ?? ''));
    if (keepMine == null || !mounted) return;
    await notifier.resolveConflict(keepMine: keepMine);
  }

  /// Giao việc cho khối [b]: mở sheet (điền sẵn nếu đã giao) rồi tạo/cập nhật việc có liên kết tới ghi chú.
  Future<void> _assign(NoteDocument doc, DocBlock b, DayTask? existing, {required bool persisted}) async {
    // Ghi chú mới có mã ngay từ đầu nhưng chưa được lưu: việc gắn vào một ghi chú chưa tồn tại sẽ mồ côi nếu lưu thất bại.
    if (!persisted) {
      _toast(context.l10n.edPageSaveBeforeAssign);
      return;
    }
    final members = await ref.read(membersProvider.future);
    if (!mounted) return;
    final tz = ref.read(viewerTzProvider);
    final today = readViewerToday(ref);
    final r = await showAssignTaskSheet(
      context,
      taskTitle: b.text.trim().isEmpty ? context.l10n.edPageTodo : b.text.trim(),
      members: members,
      initialAssignee: existing?.assigneeId ?? '',
      initialDue: existing?.dayIn(tz) ?? DateTime(today.year, today.month, today.day),
      initialTimeMinutes: existing?.minutesIn(tz),
      today: today,
      canEdit: ref.read(currentRoleProvider).canEdit,
      labels: ref.read(calendarLabelsProvider),
      remindAvailable: ref.read(remindersAvailableProvider),
      initialRemind: existing?.remindMinutes,
    );
    if (r == null || !mounted) return;
    final gone = LateToast(context);
    try {
      await ref.read(tasksProvider.notifier).assignFromBlock(doc, b.id, assigneeId: r.assigneeId, due: r.due, timeMinutes: r.timeMinutes, members: {for (final m in members) m.id}, remindMinutes: r.remindMinutes, setRemind: r.remindChosen);
    } on TaskException catch (e) {
      mounted ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
    }
  }

  // ---- Ghi chú dài ----

  /// Dòng tham chiếu (tính từ mép trên vùng cuộn): hàng cắt qua dòng này quyết định mục đang đọc; thanh mục nằm phía trên nó.
  static const _sectionLine = AppTokens.touch + AppTokens.s3;

  /// Khối được cuộn tới nằm ngay dưới thanh mục, trên dòng tham chiếu.
  static const _revealTop = AppTokens.touch + AppTokens.s2;

  double get _headerExtent {
    final box = _headKey.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? AppTokens.s3 + box.size.height : 0;
  }

  void _onScroll() {
    final layout = _layout;
    if (layout == null || layout.count == 0 || !_scroll.hasClients) return;
    final y = _scroll.position.pixels + _sectionLine - _headerExtent;
    _section.value = y <= 0 ? null : sectionAt(_longOutline, layout.indexAt(y));
  }

  /// Nhảy tới khối [id] kể cả khi chưa được dựng: mọi hàng cao cố định nên vị trí tính chính xác, không dựng các khối phía trên.
  void _revealBlock(String id) {
    final layout = _layout;
    final index = _longBlocks?.indexWhere((b) => b.id == id) ?? -1;
    if (layout == null || index < 0 || !_scroll.hasClients) return;
    _scroll.jumpTo((_headerExtent + layout.offsetOf(index) - _revealTop).clamp(0, _scroll.position.maxScrollExtent));
  }

  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _toBottom() {
    if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
  }

  Widget _longBody(NoteDocument doc, {required List<Widget> head, required Widget Function(NoteDocument, DocBlock, {bool compact}) rowFor}) {
    final t = context.tokens;
    final blocks = doc.blocks;
    final np = ref.watch(notesPrefsProvider);
    final row = longRowExtent(bodySize: MediaQuery.textScalerOf(context).scale(AppTokens.tBody) * np.fontScale / 100, lineHeight: np.lineHeight / 100, padding: AppTokens.s8);
    if (!identical(_longBlocks, blocks) || _rowExtent != row) {
      _longBlocks = blocks;
      _rowExtent = row;
      _longOutline = [for (final b in blocks) OutlineBlock(b.id, b.text, isHeading: b.isHeadingLike)];
      _layout = LongDocLayout([for (final b in blocks) b.isTable ? row * longTableRows : row]);
    }
    final layout = _layout!;
    return Stack(children: [
      CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, 0),
            sliver: SliverToBoxAdapter(
              child: Container(
                key: _headKey,
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s4, AppTokens.s4, 0),
                decoration: BoxDecoration(color: t.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTokens.rLg))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: head),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
            sliver: SliverVariedExtentList.builder(
              itemCount: blocks.length,
              itemExtentBuilder: (i, _) => layout.extentOf(i),
              itemBuilder: (_, i) {
                final b = blocks[i];
                final child = rowFor(doc, b, compact: true);
                return ColoredBox(
                  color: t.surface,
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4), child: b.isTable ? SingleChildScrollView(child: child) : child),
                );
              },
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s4 + AppTokens.touch),
            sliver: SliverToBoxAdapter(
              child: DecoratedBox(
                decoration: BoxDecoration(color: t.surface, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppTokens.rLg))),
                child: const SizedBox(height: AppTokens.s4, width: double.infinity),
              ),
            ),
          ),
        ],
      ),
      Positioned(
        left: AppTokens.s3,
        top: AppTokens.s2,
        right: AppTokens.s3,
        child: ValueListenableBuilder<String?>(
          valueListenable: _section,
          builder: (_, title, _) => title == null
              ? const SizedBox.shrink()
              : Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    label: context.edEd.sectionNow(title),
                    excludeSemantics: true,
                    child: Container(
                      key: const Key('lg-section'),
                      constraints: const BoxConstraints(minHeight: AppTokens.touch),
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                      decoration: BoxDecoration(color: t.ink, borderRadius: BorderRadius.circular(AppTokens.rPill), boxShadow: t.elev2),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        AppIcon.sm('list', color: t.bg),
                        const SizedBox(width: AppTokens.s2),
                        Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.bg, AppTokens.tSm, w: FontWeight.w700))),
                      ]),
                    ),
                  ),
                ),
        ),
      ),
      Positioned(
        left: AppTokens.s4,
        bottom: AppTokens.s4,
        child: Row(children: [
          _JumpButton(keyName: 'lg-top', label: context.edEd.toTop, icon: 'arrow_up', onTap: _toTop),
          const SizedBox(width: AppTokens.s2),
          _JumpButton(keyName: 'lg-bottom', label: context.edEd.toBottom, icon: 'arrow_down', onTap: _toBottom),
        ]),
      ),
    ]);
  }

  /// SCR-NOTE-OUTLINE: mở mục lục, chọn một mục thì cuộn tới tiêu đề đó.
  Future<void> _openOutline(List<OutlineEntry> entries) async {
    final d = context.motion.slow;
    final id = await showEventSheet<String>(context, (_) => _OutlineSheet(entries: entries));
    if (id == null || !mounted) return;
    if (_longBlocks != null) {
      _revealBlock(id);
      return;
    }
    final ctx = _rowKeys[id]?.currentContext;
    if (ctx == null || !ctx.mounted) return;
    await Scrollable.ensureVisible(ctx, duration: d, alignment: .05, curve: AppMotion.standard);
  }

  /// Cuộn tới khối [id] sau khi dựng xong (bảng vừa chèn ở cuối không được nằm khuất sau thanh công cụ).
  void _scrollTo(String id) {
    final d = context.motion.base;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _rowKeys[id]?.currentContext;
      if (ctx == null || !ctx.mounted) return;
      Scrollable.ensureVisible(ctx, duration: d, alignment: .5, curve: AppMotion.standard);
    });
  }

  Future<void> _copyDraft(RejectedChange c) async {
    await Clipboard.setData(ClipboardData(text: c.lines.join('\n')));
    if (mounted) _toast(context.edEd.draftCopied);
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  void _focusLater(String id) => WidgetsBinding.instance.addPostFrameCallback((_) => _nodes[id]?.requestFocus());

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final st = ref.watch(editorProvider(widget.args));
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final notifier = ref.read(editorProvider(widget.args).notifier);
    final role = ref.watch(currentRoleProvider);
    final tasksData = ref.watch(tasksProvider).asData?.value;
    final members = ref.watch(membersProvider).asData?.value ?? const <Member>[];
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
    // Quyền bị hạ lúc ngoại tuyến: thao tác sửa bị từ chối, bản nháp vẫn giữ trên máy.
    // Theo mã THẬT của ghi chú: ghi chú vừa tạo chưa có mã ở đường dẫn.
    final savedId = st.asData?.value.persisted ?? false ? st.asData!.value.doc.id : widget.args.noteId;
    final rejected = savedId.isEmpty ? null : ref.watch(noteRejectedProvider(savedId)).asData?.value;
    // Ghi chú đổi (tích/đổi chữ) thì kéo trạng thái về các việc đã giao từ nó (chỉ khi danh sách việc đã tải).
    ref.listen(editorProvider(widget.args), (prev, next) {
      final d = next.asData?.value.doc;
      if (d == null || d.id.isEmpty || identical(prev?.asData?.value.doc, d) || !ref.read(tasksProvider).hasValue) return;
      unawaited(ref.read(tasksProvider.notifier).syncFromNote(d).then<void>((_) {}, onError: (Object e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e is TaskException ? context.l10n.errMsg(e.message) : context.l10n.errText(ErrCode.taskSaveFailed))));
      }));
    });

    // Tích/bỏ tích việc ở LỊCH thì khối tương ứng trong ghi chú đang mở theo (chỉ trạng thái xong; chiều ngược lại ở trên). Không dội lại: đã khớp thì không đổi.
    ref.listen(tasksProvider, (_, next) {
      final list = next.asData?.value.tasks;
      if (list != null && ref.read(editorProvider(widget.args)).hasValue) notifier.applyLinkedTasks(list);
    });

    Widget? body;
    if (st.isLoading && !st.hasValue) {
      body = const Padding(padding: EdgeInsets.only(top: AppTokens.s4), child: NotesSkeleton());
    } else if (st.hasError && !st.hasValue) {
      final e = st.error!;
      final failure = classifyEditorFailure(e, offline: offline);
      body = switch (failure) {
        EditorFailure.noAccess => StateBlock(
            art: const ToneArt(icon: 'lock', tone: NoteTone.warn),
            title: context.l10n.edPageNoAccessTitle,
            text: context.l10n.edPageNoAccessText,
            actions: [PillButton(label: context.l10n.edPageToNotesList, kind: BtnKind.outline, expand: false, onTap: () => context.go('/notes'))],
          ),
        EditorFailure.notDownloaded => StateBlock(
            key: const Key('editor-not-downloaded'),
            art: const ToneArt(icon: 'cloud_off', tone: NoteTone.warn),
            title: context.edEvn.offlineTitle,
            text: context.edEvn.offlineText,
            actions: [
              PillButton(label: context.edEvn.offlineAction, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(editorProvider(widget.args))),
              PillButton(label: context.edEvn.offlineBack, kind: BtnKind.outline, expand: false, onTap: () => context.go('/notes')),
            ],
          ),
        EditorFailure.generic => StateBlock(
            art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
            title: context.l10n.edPageOpenFailTitle,
            text: e is DocumentException ? context.l10n.errMsg(e.message) : context.l10n.edPageOpenFailText,
            actions: [PillButton(label: context.l10n.edPageRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(editorProvider(widget.args)))],
          ),
      };
    }

    final state = st.asData?.value;
    final doc = state?.doc;
    final outline = doc == null ? const <OutlineEntry>[] : outlineOf([for (final b in doc.blocks) OutlineBlock(b.id, b.text, isHeading: b.isHeadingLike)]);
    final stats = doc == null ? null : readStats([doc.title, for (final b in doc.blocks) b.text]);
    if (doc != null && _title.text != doc.title) _title.text = doc.title;

    final prefs = ref.watch(notesPrefsProvider);
    // Luồng bình luận ĐANG MỞ theo khối (đã xử lý/đã xóa hết không đánh dấu). Chỉ dùng cho ghi chú đã lưu.
    final persisted = state?.persisted ?? false;
    final threads = persisted ? ref.watch(commentThreadsProvider(state!.doc.id)).asData?.value ?? const <CommentThread>[] : const <CommentThread>[];
    final openByBlock = <String, List<CommentThread>>{};
    for (final th in threads) {
      if (!th.resolved && !th.isEmpty) (openByBlock[th.blockId] ??= []).add(th);
    }
    final commentsOn = ref.watch(entryAvailableProvider(Entry.comments));
    void openComments(List<CommentThread> ts) => context.push(ts.length == 1 ? '/notes/edit/${state!.doc.id}/comments/${ts.first.id}' : '/notes/edit/${state!.doc.id}/comments');
    Widget rowFor(NoteDocument doc, DocBlock b, {bool compact = false}) {
      if (b.isTable) {
        return KeyedSubtree(
          key: _rowKeys.putIfAbsent(b.id, GlobalKey.new),
          child: NoteTableBlock(
            key: ValueKey(b.id),
            cells: b.cells,
            headerRow: b.headerRow,
            canEdit: canEdit,
            onCell: (r, c, v) => notifier.tableSetCell(b.id, r, c, v),
            onAddRow: (at) => notifier.tableAddRow(b.id, at),
            onAddCol: (at) => notifier.tableAddCol(b.id, at),
            onDeleteRow: (at) => notifier.tableDeleteRow(b.id, at),
            onDeleteCol: (at) => notifier.tableDeleteCol(b.id, at),
            onHeader: (h) => notifier.tableSetHeader(b.id, h),
            onDeleteTable: () => notifier.remove(b.id),
            onNotice: _toast,
            onFocusCell: () => setState(() => _focused = b.id),
          ),
        );
    }
    return KeyedSubtree(
      key: _rowKeys.putIfAbsent(b.id, GlobalKey.new),
      child: _BlockRow(
        compact: compact,
        openComments: openByBlock[b.id]?.length ?? 0,
        onComments: openByBlock[b.id] == null ? null : () => openComments(openByBlock[b.id]!),
      task: tasksOfNote(tasksData?.tasks ?? const [], doc.id).where((x) => x.blockId == b.id).firstOrNull,
      members: members,
      tz: tz,
      labels: labels,
      onAssign: b.kind == DocBlockKind.task && canAssignTasks(role) ? () => _assign(doc, b, tasksOfNote(tasksData?.tasks ?? const [], doc.id).where((x) => x.blockId == b.id).firstOrNull, persisted: !(state?.isNew ?? true)) : null,
      key: ValueKey(b.id),
      block: b,
      controller: _ctrlFor(b),
      node: _nodeFor(b.id),
      canEdit: canEdit,
      fontScale: prefs.fontScale,
      lineHeight: prefs.lineHeight,
      spell: prefs.spell,
      onChanged: (v) {
        // Đọc thẳng ô nhập (không qua _ctrlFor): `b` là khối của lần dựng trước nên _ctrlFor sẽ ghi chữ và định dạng cũ đè lên ô vừa sửa.
        final ctl = _ctrls[b.id];
        final composing = ctl != null && ctl.value.composing.isValid && !ctl.value.composing.isCollapsed;
        final spans = ctl?.spans;
        // "Gõ [] tự thành checklist" (cài đặt Ghi chú): chỉ đoạn văn thường, và không cắt ngang khi bộ gõ đang soạn dở.
        final auto = prefs.autoChecklist && !composing && b.kind == DocBlockKind.paragraph ? autoChecklistOf(v) : null;
        if (auto != null && !isHugePaste('', v)) {
          notifier.convertToTask(b.id, auto.text, done: auto.done);
        } else {
          notifier.setText(b.id, v, composing: composing, spans: spans);
          // Dán rất dài đã tách khối: đổi chữ của ô NGAY Ở ĐÂY, để lúc dựng lại không sửa bộ điều khiển đang được vẽ (Q326).
          DocBlock? current() => ref.read(editorProvider(widget.args)).asData?.value.doc.blocks.where((x) => x.id == b.id).firstOrNull;
          // Bắt đầu bằng "[ ]": tách trước rồi chỉ dòng đầu thành việc.
          final first = auto == null ? null : autoChecklistOf(current()?.text ?? '');
          if (first != null) notifier.convertToTask(b.id, first.text, done: first.done);
          final kept = current();
          if (ctl != null && kept != null && kept.text != v) {
            ctl.spans = kept.spans;
            ctl.value = TextEditingValue(text: kept.text, selection: TextSelection.collapsed(offset: kept.text.length));
          }
        }
        _markEdited(doc.id);
      },
      onToggle: () {
        ref.read(hapticsProvider).select();
        notifier.toggleDone(b.id);
      },
      onEnter: () => _focusLater(notifier.insertAfter(b.id, DocBlockKind.task)),
      onBlocked: () => _toast(context.edEd.checkBlocked),
    ),
    );
    }

    List<Widget> headOf(NoteDocument doc) => [
        if (state?.persisted ?? false) PresenceBar(noteId: doc.id),
        if (state?.persisted ?? false) EventNoteHeader(noteId: doc.id),
        if (state?.persisted ?? false) EventDeletedCard(noteId: doc.id),
        if (stats != null) _ReadBadges(stats: stats),
        if (state?.persisted ?? false) _AttachChips(noteId: doc.id, hasTasks: doc.blocks.any((b) => b.kind == DocBlockKind.task)),
        if (doc.taskTotal > 0) _Progress(done: doc.taskDone, total: doc.taskTotal),
        TextField(
          controller: _title,
          focusNode: _titleNode,
          readOnly: !canEdit,
          // Ghi chú trống mới: con trỏ bắt đầu ở tiêu đề (Q409). Chỉ một lần lúc mở, quay lại hay xoay máy không giật bàn phím.
          autofocus: _titleMayAutofocus && canEdit && widget.args.noteId.isEmpty && widget.args.start == 'blank',
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (v) {
            notifier.setTitle(v);
            _markEdited(doc.id);
          },
          style: ts(t.ink, AppTokens.tDisplay, w: FontWeight.w800, h: 1.2, ls: -.4),
          decoration: InputDecoration.collapsed(hintText: context.l10n.edPageTitleHint, hintStyle: ts(t.ink3, AppTokens.tDisplay, w: FontWeight.w800, h: 1.2, ls: -.4)),
        ),
        const SizedBox(height: AppTokens.s3),
    ];

    final size = doc == null ? NoteSize.ok : noteSizeOf(doc);
    final isLong = isLongDoc(doc?.blocks.length ?? 0);
    if (!isLong) _longBlocks = null;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: ColoredBox(
        color: t.bg,
        child: SafeArea(
          bottom: false,
          child: Column(children: [
            _Header(title: (doc?.title.trim().isNotEmpty ?? false) ? doc!.title : context.l10n.edPageNewNote, onOutline: outline.isEmpty ? null : () => _openOutline(outline), commentCount: persisted && commentsOn ? openByBlock.values.fold<int>(0, (n, l) => n + l.length) : null, onComments: persisted && commentsOn ? () => context.push('/notes/edit/${widget.args.noteId}/comments') : null, roleChip: doc == null || canEdit ? null : (role == WorkspaceRole.commenter ? context.edEd.chipCommenter : context.edEd.chipViewer), status: state?.save, onBack: _close, onRetry: notifier.retrySave, onConflict: _resolveConflict, onShare: widget.args.isNew || doc == null || !ref.watch(entryAvailableProvider(Entry.noteShare)) ? null : () => showShareNoteSheet(context, noteId: widget.args.noteId, title: doc.title.trim().isNotEmpty ? doc.title : context.edVer.untitled)),
            if (offline) EditorBanner(icon: 'cloud_off', text: offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.edPageOfflineBanner), warn: true),
            if (size == NoteSize.over) EditorBanner(key: const Key('note-size-over'), icon: 'alert', text: context.l10n.edSizeOver, warn: true),
            if (size == NoteSize.near) EditorBanner(key: const Key('note-size-near'), icon: 'alert', text: context.l10n.edSizeNear, warn: true),
            if (state != null && state.fate != NoteFate.active) GoneBanner(purged: state.fate == NoteFate.purged, unsaved: state.save == SaveStatus.failed || state.save == SaveStatus.saving, canEdit: canEdit, onRestore: notifier.restore, onKeep: _keepAsNew, onClose: _close),
            if (doc != null && !canEdit) EditorBanner(icon: 'lock', text: role == WorkspaceRole.commenter ? context.edEd.bannerCommenter : context.edEd.bannerViewer),
            Expanded(
              child: CallbackShortcuts(
                // Ctrl/⌘ + B / I / U khi đang gõ trong một khối (phím tắt toàn app không chạy lúc đang gõ).
                bindings: canEdit
                    ? {
                        for (final meta in [true, false])
                          for (final (key, flag) in [(LogicalKeyboardKey.keyB, styleBold), (LogicalKeyboardKey.keyI, styleItalic), (LogicalKeyboardKey.keyU, styleUnderline)])
                            SingleActivator(key, meta: meta, control: !meta): () => _toggleInline(flag),
                      }
                    : const {},
                child: body != null
                  ? SingleChildScrollView(child: body)
                  : isLong && doc != null
                      ? _longBody(doc, head: [
                          if (!canEdit && rejected != null) _RejectedCard(change: rejected, onCopy: () => _copyDraft(rejected), onDetails: () => context.push('/notes/sync/rejected/${rejected.opId}')),
                          ...headOf(doc),
                        ], rowFor: rowFor)
                      : SingleChildScrollView(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s4),
                      child: Column(children: [
                        if (!canEdit && rejected != null) _RejectedCard(change: rejected, onCopy: () => _copyDraft(rejected), onDetails: () => context.push('/notes/sync/rejected/${rejected.opId}')),
                        Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppTokens.s4),
                        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line), boxShadow: t.elev1),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          ...headOf(doc!),
                          if (!isLong) for (final b in doc.blocks) rowFor(doc, b),
                        ]),
                      ),
                      ]),
                    ),
              ),
            ),
            if (doc != null && canEdit)
              _Toolbar(
                selection: _focused == null ? null : _ctrls[_focused],
                activeInline: _activeInline,
                onInline: _toggleInline,
                onKind: (k) {
                  final id = _focused ?? doc.blocks.last.id;
                  if (doc.blocks.any((b) => b.id == id)) notifier.setKind(id, k);
                },
                onStyle: () {
                  final id = _focused;
                  final b = doc.blocks.where((x) => x.id == id).firstOrNull;
                  if (b == null || b.isTable) return _toast(context.edFmt.touchBlockFirst);
                  showTextStyleSheet(context, args: widget.args, blockId: b.id);
                },
                onTable: () {
                  final id = notifier.insertTable(_focused);
                  setState(() => _focused = id);
                  _scrollTo(id);
                },
                onAdd: () => _focusLater(notifier.insertAfter(_focused, DocBlockKind.paragraph)),
                onUp: () => _focused == null ? _toast(context.l10n.edPageTapBlockFirst) : notifier.move(_focused!, -1),
                onDown: () => _focused == null ? _toast(context.l10n.edPageTapBlockFirst) : notifier.move(_focused!, 1),
                onDelete: () => _focused == null ? _toast(context.l10n.edPageTapBlockFirst) : notifier.remove(_focused!),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Nút tròn nổi "Lên đầu / Xuống cuối" của ghi chú dài.
class _JumpButton extends StatelessWidget {
  const _JumpButton({required this.keyName, required this.label, required this.icon, required this.onTap});
  final String keyName, label, icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        key: Key(keyName),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: AppTokens.touch,
          height: AppTokens.touch,
          decoration: BoxDecoration(color: t.surface, shape: BoxShape.circle, boxShadow: t.elev2, border: Border.all(color: t.line)),
          child: Center(child: AppIcon(icon, color: t.ink)),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.status, required this.onBack, required this.onRetry, required this.onConflict, this.onShare, this.roleChip, this.onOutline, this.commentCount, this.onComments});
  final String title;

  /// Số luồng bình luận chưa xử lý (0 = không hiện số); [onComments] null = ghi chú chưa lưu nên chưa có bình luận.
  final int? commentCount;
  final VoidCallback? onComments;
  final SaveStatus? status;
  final VoidCallback onBack, onRetry, onConflict;

  /// Nhãn quyền khi chỉ đọc ("Chỉ xem" / "Chỉ bình luận"); null khi sửa được.
  final String? roleChip;

  /// null = ghi chú chưa đủ tiêu đề để có mục lục.
  final VoidCallback? onOutline;

  /// null = chưa chia sẻ được (ghi chú mới chưa lưu).
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s2, AppTokens.s1),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
       Row(children: [
        Semantics(
          button: true,
          label: context.l10n.edPageBackToList,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBack,
            child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
          ),
        ),
        Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
        if (onOutline != null)
          Semantics(
            button: true,
            label: context.edEd.outline,
            excludeSemantics: true, onTap: onOutline,
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onOutline, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('list', color: t.ink)))),
          ),
        if (onComments != null)
          Semantics(
            button: true,
            label: context.edEd.commentsUnresolved(commentCount ?? 0),
            excludeSemantics: true, onTap: onComments,
            child: GestureDetector(
              key: const Key('hdr-comments'),
              behavior: HitTestBehavior.opaque,
              onTap: onComments,
              child: SizedBox(
                width: AppTokens.touch,
                height: AppTokens.touch,
                child: Stack(alignment: Alignment.center, children: [
                  AppIcon('comment', color: t.ink),
                  PositionedDirectional(top: AppTokens.s1, end: 0, child: UnreadBadge(count: commentCount ?? 0)),
                ]),
              ),
            ),
          ),
        if (status != null && roleChip == null) _SavePill(status: status!, onRetry: onRetry, onConflict: onConflict),
        if (onShare != null)
          Semantics(
            button: true,
            label: context.l10n.shareShare,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onShare,
              child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('share', color: t.ink))),
            ),
          ),
       ]),
       // Chỉ đọc: nhãn quyền và trạng thái lưu xuống hàng riêng, để tên ghi chú và nhãn không chèn nhau ở màn hẹp, chữ lớn (#583).
       if (roleChip != null)
         Padding(
           padding: const EdgeInsets.only(left: AppTokens.touch),
           child: Wrap(spacing: AppTokens.s1, runSpacing: AppTokens.s1, crossAxisAlignment: WrapCrossAlignment.center, children: [
             _RoleChip(label: roleChip!),
             if (status != null) _SavePill(status: status!, onRetry: onRetry, onConflict: onConflict),
           ]),
         ),
      ]),
    );
  }
}

/// Thẻ "thay đổi bị từ chối" khi quyền bị hạ lúc ngoại tuyến: liệt kê bản nháp còn trên máy, cho sao chép và xem chi tiết.
class _RejectedCard extends StatelessWidget {
  const _RejectedCard({required this.change, required this.onCopy, required this.onDetails});
  final RejectedChange change;
  final VoidCallback onCopy, onDetails;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppTokens.s4),
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(color: t.dangerSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AppIcon.sm('alert', color: t.danger),
          const SizedBox(width: AppTokens.s2),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Semantics(header: true, child: Text(context.edEd.rejectedTitle, style: ts(t.danger, AppTokens.tBody, w: FontWeight.w800, h: 1.3))),
              Text(context.edEd.rejectedText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
            ]),
          ),
        ]),
        const SizedBox(height: AppTokens.s3),
        Text(context.edEd.draftCaption, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s1),
        for (final l in change.lines) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s1), child: Text(l, style: ts(t.ink, AppTokens.tSm, h: 1.45))),
        const SizedBox(height: AppTokens.s2),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          PillButton(label: context.edEd.copyDraft, kind: BtnKind.tonal, leading: 'copy', expand: false, small: true, height: AppTokens.touch, onTap: onCopy),
          PillButton(label: context.edEd.rejectedDetails, kind: BtnKind.text, expand: false, small: true, height: AppTokens.touch, onTap: onDetails),
        ]),
      ]),
    );
  }
}

/// Lối vào Tệp đính kèm (SCR-NOTE-ATTACH) và Ảnh (SCR-NOTE-IMAGE), kèm số lượng; chỉ với ghi chú đã lưu.
class _AttachChips extends ConsumerWidget {
  const _AttachChips({required this.noteId, this.hasTasks = false});
  final String noteId;

  /// Ghi chú có khối việc cần làm: hiện chip "Việc có hạn" (SCR-NOTE-CHECKDUE).
  final bool hasTasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final list = ref.watch(attachmentsProvider(noteId)).asData?.value;
    final files = list?.length ?? 0;
    final images = list?.where((a) => isImageName(a.name)).length ?? 0;
    final locked = ref.watch(noteLockSettingsProvider)[noteId]?.enabled ?? false;
    final dueCount = hasTasks ? tasksOfNote(ref.watch(tasksProvider).asData?.value.tasks ?? const [], noteId).length : 0;
    Widget chip(Key k, String icon, String text, String route) => Semantics(
          button: true,
          label: text,
          excludeSemantics: true, onTap: () => context.push(route),
          child: GestureDetector(
            key: k,
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push(route),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
                decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm(icon, color: t.ink2), const SizedBox(width: AppTokens.s2), Flexible(child: Text(text, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)))]),
              ),
            ),
          ),
        );
    // Gọn đầu trang (Q122): chỉ giữ nhanh Tệp đính kèm, Ảnh, Bình luận; phần còn lại nằm trong menu "Thêm" (cùng khóa kiểm thử như trước).
    final more = <(Key, String, String, String)>[
      if (ref.watch(entryAvailableProvider(Entry.versions))) (const Key('chip-versions'), 'clock', context.edVer.chip, '/notes/edit/$noteId/versions'),
      if (hasTasks) (const Key('chip-checkdue'), 'checklist', context.edDue.chipCount(dueCount), '/notes/edit/$noteId/checkdue'),
      (const Key('chip-links'), 'link', context.edLinks.chip, '/notes/edit/$noteId/links'),
      (const Key('chip-export'), 'download', context.edExp.chip, '/notes/edit/$noteId/export'),
      (const Key('chip-lock'), 'lock', locked ? context.edLock.chipOn : context.edLock.chip, '/notes/edit/$noteId/lock'),
      (const Key('chip-find'), 'search', context.edView.findChip, '/notes/edit/$noteId/find'),
      (const Key('chip-toevent'), 'calendar', context.edMeet.toEventTitle, '/notes/edit/$noteId/toevent'),
      // Không phải một màn: rỗng nghĩa là mở bảng "Lưu thành mẫu" (Q270). Từ Người chỉnh sửa, ghi chú không khóa.
      if (ref.watch(currentRoleProvider).canEdit && !locked) (const Key('chip-savetpl'), 'star', context.l10n.tplSaveTitle, ''),
      (const Key('chip-collapse'), 'chevron_d', context.edView.collapseChip, '/notes/edit/$noteId/collapse'),
    ];
    return Padding(
      key: const Key('attach-chips'),
      padding: const EdgeInsets.only(bottom: AppTokens.s3),
      child: Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
        chip(const Key('chip-attachments'), 'paperclip', context.edEd.attachmentsChip(files), '/notes/edit/$noteId/attachments'),
        chip(const Key('chip-images'), 'image', context.edEd.imagesChip(images), '/notes/edit/$noteId/images'),
        if (ref.watch(entryAvailableProvider(Entry.comments))) chip(const Key('chip-comments'), 'note', context.edEd.commentsChip(ref.watch(openCommentCountProvider(noteId))), '/notes/edit/$noteId/comments'),
        Semantics(
          button: true,
          label: context.l10n.edMoreChip,
          excludeSemantics: true,
          onTap: () => _showMore(context, more),
          child: GestureDetector(
            key: const Key('chip-more'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _showMore(context, more),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
                decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('more_v', color: t.ink2), const SizedBox(width: AppTokens.s2), Text(context.l10n.edMoreChip, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600))]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  /// Menu "Thêm": mọi thao tác ít dùng của ghi chú, mỗi dòng mở đúng trang như nút trước đây.
  void _showMore(BuildContext context, List<(Key, String, String, String)> items) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.tokens.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
      builder: (sheet) {
        final t = sheet.tokens;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SheetGrabber(),
              const SizedBox(height: AppTokens.s3),
              Semantics(header: true, child: Text(sheet.l10n.edMoreTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
              const SizedBox(height: AppTokens.s2),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(children: [
                    for (final (k, icon, text, route) in items)
                      Semantics(
                        button: true,
                        label: text,
                        excludeSemantics: true,
                        onTap: () {
                          Navigator.of(sheet).pop();
                          route.isEmpty ? showSaveTemplateSheet(context, noteId: noteId) : context.push(route);
                        },
                        child: GestureDetector(
                          key: k,
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            Navigator.of(sheet).pop();
                            route.isEmpty ? showSaveTemplateSheet(context, noteId: noteId) : context.push(route);
                          },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: AppTokens.touch),
                            child: Row(children: [
                              AppIcon.sm(icon, color: t.ink2),
                              const SizedBox(width: AppTokens.s3),
                              Expanded(child: Text(text, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))),
                            ]),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: AppTokens.s2),
              KeyedSubtree(key: const Key('more-close'), child: PillButton(label: sheet.l10n.sheetClose, kind: BtnKind.tonal, onTap: () => Navigator.of(sheet).pop())),
            ]),
          ),
        );
      },
    );
  }
}

class _ReadBadges extends StatelessWidget {
  const _ReadBadges({required this.stats});
  final ReadStats stats;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget badge(Key k, String text, Color bg, Color fg) => Container(
          key: k,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.s1),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Text(text, style: ts(fg, AppTokens.tXs, w: FontWeight.w700)),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.s3),
      child: Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
        badge(const Key('ol-words'), context.edEd.words(stats.words), t.surface2, t.ink2),
        if (stats.minutes > 0) badge(const Key('ol-read'), context.edEd.readMinutes(stats.minutes), t.primarySoft, t.primary),
      ]),
    );
  }
}

/// Bảng mục lục (từ 3 tiêu đề): chạm một mục để nhảy tới tiêu đề đó.
class _OutlineSheet extends StatelessWidget {
  const _OutlineSheet({required this.entries});
  final List<OutlineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SheetFrame(
      title: context.edEd.outline,
      body: Column(children: [
        for (final e in entries)
          Semantics(
            button: true,
            label: context.edEd.outlineItem(e.title),
            excludeSemantics: true, onTap: () => Navigator.of(context).pop(e.blockId),
            child: GestureDetector(
              key: Key('ol-item-${e.blockId}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(e.blockId),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppTokens.touch),
                child: Row(children: [
                  AppIcon.sm('chevron_r', color: t.ink3),
                  const SizedBox(width: AppTokens.s2),
                  Expanded(child: Text(e.title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600, h: 1.35))),
                ]),
              ),
            ),
          ),
      ]),
      actions: SheetActions(prefix: 'ol-sheet', canEdit: false, onDone: () {}),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.only(right: AppTokens.s1),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.s1),
      decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.rPill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('lock', color: t.ink2), const SizedBox(width: AppTokens.s1), Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink2, AppTokens.tXs, w: FontWeight.w700)))]),
    );
  }
}

class _SavePill extends StatelessWidget {
  const _SavePill({required this.status, required this.onRetry, required this.onConflict});
  final SaveStatus status;
  final VoidCallback onRetry, onConflict;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (label, bg, fg) = switch (status) {
      SaveStatus.saved => (context.l10n.edPageSaved, t.successSoft, t.success),
      SaveStatus.saving => (context.l10n.edPageSaving, t.surface2, t.ink2),
      SaveStatus.pending => (context.l10n.edPageSavedLocal, t.warnSoft, t.warn),
      SaveStatus.failed => (context.l10n.edPageSaveFailed, t.dangerSoft, t.danger),
      SaveStatus.conflict => (context.l10n.edPageNewVersionPick, t.warnSoft, t.warn),
    };
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.s1h),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
      child: Text(label, style: ts(fg, AppTokens.tXs, w: FontWeight.w700)),
    );
    if (status != SaveStatus.failed && status != SaveStatus.conflict) return Semantics(label: context.l10n.edPageSaveStatus(label), child: pill);
    return Semantics(
      button: true,
      label: status == SaveStatus.failed ? context.l10n.edPageRetrySave : context.l10n.edPagePickVersionToKeep,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: status == SaveStatus.failed ? onRetry : onConflict,
        child: ConstrainedBox(constraints: const BoxConstraints(minHeight: AppTokens.touch), child: Center(child: pill)),
      ),
    );
  }
}


class _Progress extends StatelessWidget {
  const _Progress({required this.done, required this.total});
  final int done, total;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.s3),
      child: Row(children: [
        AppIcon.sm('checklist', color: t.success),
        const SizedBox(width: AppTokens.s2),
        Text(context.l10n.edPageTasksProgress(done, total), style: ts(t.ink2, AppTokens.tXs, w: FontWeight.w700)),
        const SizedBox(width: AppTokens.s2),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.rPill),
            child: LinearProgressIndicator(value: total == 0 ? 0 : done / total, minHeight: 6, backgroundColor: t.surface3, color: t.success),
          ),
        ),
      ]),
    );
  }
}

class _BlockRow extends StatelessWidget {
  const _BlockRow({super.key, this.openComments = 0, this.onComments, required this.block, required this.controller, required this.node, required this.canEdit, required this.onChanged, required this.onToggle, required this.onEnter, required this.onBlocked, this.task, this.members = const [], required this.tz, required this.labels, this.onAssign, this.compact = false, this.fontScale = 100, this.lineHeight = 165, this.spell = true});
  final DocBlock block;

  /// Số luồng bình luận đang mở của đoạn này; > 0 thì đoạn được tô nhạt và có dấu bình luận bấm được.
  final int openComments;
  final VoidCallback? onComments;

  /// Việc đã giao từ khối này (nếu có), thành viên để hiện người nhận, và nút giao việc (null = không có quyền / không phải khối việc).
  final DayTask? task;
  final List<Member> members;
  final String tz;
  final CalendarLabels labels;
  final VoidCallback? onAssign;

  /// Ghi chú dài: tối đa [longRowLines] dòng (phần dư cuộn trong ô) để mọi hàng cao bằng nhau.
  final bool compact;

  /// Cài đặt Ghi chú (SCR-SET-NOTES): cỡ chữ và giãn dòng theo phần trăm, kiểm tra chính tả.
  final int fontScale, lineHeight;
  final bool spell;
  final TextEditingController controller;
  final FocusNode node;
  final bool canEdit;
  final ValueChanged<String> onChanged;
  final VoidCallback onToggle, onEnter, onBlocked;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isTask = block.kind == DocBlockKind.task;
    final style = switch (block.kind) {
      DocBlockKind.heading => ts(t.primary, AppTokens.tH, w: FontWeight.w800, h: 1.3),
      DocBlockKind.subheading => ts(t.ink, AppTokens.tH, w: FontWeight.w700, h: 1.3),
      DocBlockKind.task => ts(block.done ? t.ink3 : t.ink, AppTokens.tBody, h: lineHeight / 100).copyWith(decoration: block.done ? TextDecoration.lineThrough : null),
      DocBlockKind.mono => ts(t.ink, AppTokens.tSm, h: lineHeight / 100).copyWith(fontFamily: AppTokens.fontMono, fontFamilyFallback: AppTokens.fontMonoFallback),
      DocBlockKind.paragraph || DocBlockKind.table => ts(t.ink, AppTokens.tBody, h: lineHeight / 100),
    };
    final field = TextField(
      controller: controller,
      focusNode: node,
      readOnly: !canEdit || block.isForeign,
      maxLines: isTask ? 1 : (compact ? longRowLines : null),
      textInputAction: isTask ? TextInputAction.next : TextInputAction.newline,
      onSubmitted: isTask && canEdit ? (_) => onEnter() : null,
      onChanged: onChanged,
      spellCheckConfiguration: spellCheckFor(enabled: spell, nativeAvailable: WidgetsBinding.instance.platformDispatcher.nativeSpellCheckServiceDefined),
      style: style,
      decoration: InputDecoration.collapsed(
        hintText: switch (block.kind) { DocBlockKind.heading => context.l10n.edPageHeadingHint, DocBlockKind.subheading => context.l10n.edPageSubheadingHint, DocBlockKind.mono => context.l10n.edPageMonoHint, DocBlockKind.task => context.l10n.edPageTodo, DocBlockKind.paragraph || DocBlockKind.table => context.l10n.edPageBodyHint },
        hintStyle: style.copyWith(color: t.ink3, decoration: null),
      ),
    );
    // Cỡ chữ riêng của trình soạn thảo nhân với cỡ chữ hệ thống (token cỡ chữ không đổi).
    final sized = fontScale == 100 ? field : MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(MediaQuery.textScalerOf(context).scale(1) * fontScale / 100)), child: field);
    // Khối của bản app mới hơn: chỉ đọc, nói rõ vì sao (Q328).
    final content = block.isForeign
        ? Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [sized, Text(context.l10n.edBlockNewer, style: ts(t.ink3, AppTokens.tXs))])
        : sized;
    // Tô sáng cả khối (token theo sáng/tối); khối mono có nền riêng khi không tô.
    final fill = t.highlightFill(block.highlight) ?? (openComments > 0 ? t.accentSoft : (block.kind == DocBlockKind.mono ? t.surface2 : null));
    return Padding(
      padding: EdgeInsets.only(top: block.isHeadingLike ? AppTokens.s3 : 0),
      child: Container(
        key: Key('block-${block.id}'),
        decoration: fill == null ? null : BoxDecoration(color: fill, borderRadius: BorderRadius.circular(AppTokens.rSm)),
        padding: fill == null ? null : const EdgeInsets.symmetric(horizontal: AppTokens.s2),
        constraints: const BoxConstraints(minHeight: AppTokens.touch),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          if (isTask)
            Semantics(
              button: true,
              checked: block.done,
              enabled: canEdit,
              label: block.done ? context.l10n.edPageUncheckTask : context.l10n.edPageCheckTask,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: canEdit ? onToggle : onBlocked,
                child: SizedBox(
                  width: AppTokens.touch,
                  height: AppTokens.touch,
                  child: Center(
                    child: Container(
                      width: AppTokens.s6,
                      height: AppTokens.s6,
                      decoration: BoxDecoration(color: block.done ? t.success : Colors.transparent, borderRadius: BorderRadius.circular(AppTokens.d7), border: Border.all(color: block.done ? t.success : t.ink3, width: AppTokens.strokeStrong)),
                      child: block.done ? AppIcon('check', size: 16, color: t.onColor) : null,
                    ),
                  ),
                ),
              ),
            ),
          Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s2h), child: content)),
          if (openComments > 0 && onComments != null)
            Semantics(
              button: true,
              label: context.edEd.blockComments(openComments),
              excludeSemantics: true, onTap: onComments,
              child: GestureDetector(
                key: Key('block-comments-${block.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: onComments,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: AppTokens.touch, minHeight: AppTokens.touch),
                  child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                    AppIcon.sm('comment', color: t.accent),
                    if (openComments > 1) Padding(padding: const EdgeInsetsDirectional.only(start: AppTokens.s1), child: Text('$openComments', style: ts(t.warn, AppTokens.tXs, w: FontWeight.w800))),
                  ]),
                ),
              ),
            ),
          if (task != null) _TaskChip(key: Key('task-chip-${block.id}'), task: task!, members: members, tz: tz, labels: labels),
          if (onAssign != null)
            Semantics(
              button: true,
              label: context.l10n.edPageAssignTask,
              child: GestureDetector(
                key: Key('assign-${block.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: onAssign,
                child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm('user', color: task?.assigneeId.isNotEmpty ?? false ? t.primary : t.ink3))),
              ),
            ),
        ]),
      ),
    );
  }
}

/// Listenable không bao giờ đổi (khi chưa có khối nào được chạm).
class _NoChange implements Listenable {
  const _NoChange();
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.selection, required this.activeInline, required this.onInline, required this.onKind, required this.onStyle, required this.onTable, required this.onAdd, required this.onUp, required this.onDown, required this.onDelete});
  /// Ô nhập của khối đang chạm: nút B/I/U dựng lại khi vùng chọn đổi để hiện đúng trạng thái bật.
  final Listenable? selection;
  final int Function() activeInline;
  final ValueChanged<int> onInline;
  final ValueChanged<DocBlockKind> onKind;
  final VoidCallback onStyle, onTable, onAdd, onUp, onDown, onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget btn(String icon, String label, VoidCallback tap, {bool danger = false}) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: danger ? t.danger : t.ink))),
          ),
        );
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
        child: Row(children: [
          ListenableBuilder(
            listenable: selection ?? const _NoChange(),
            builder: (context, _) {
              final on = activeInline();
              Widget fmt(String key, String glyph, String label, int flag, TextStyle gs) => Semantics(
                    button: true,
                    selected: on & flag != 0,
                    label: label,
                    excludeSemantics: true,
                    onTap: () => onInline(flag),
                    child: GestureDetector(
                      key: Key(key),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onInline(flag),
                      child: Container(
                        width: AppTokens.touch,
                        height: AppTokens.touch,
                        alignment: Alignment.center,
                        decoration: on & flag != 0 ? BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rSm)) : null,
                        child: FittedBox(fit: BoxFit.scaleDown, child: Text(glyph, style: gs.copyWith(color: on & flag != 0 ? t.primary : t.ink))),
                      ),
                    ),
                  );
              final base = ts(t.ink, AppTokens.tLg, w: FontWeight.w400);
              return Row(children: [
                fmt('tb-bold', 'B', context.l10n.edInlineBold, styleBold, base.copyWith(fontWeight: FontWeight.w800)),
                fmt('tb-italic', 'I', context.l10n.edInlineItalic, styleItalic, base.copyWith(fontStyle: FontStyle.italic)),
                fmt('tb-underline', 'U', context.l10n.edInlineUnderline, styleUnderline, base.copyWith(decoration: TextDecoration.underline)),
                Container(width: AppTokens.stroke, height: AppTokens.s6, margin: const EdgeInsets.symmetric(horizontal: AppTokens.s1), color: t.line),
              ]);
            },
          ),
          btn('heading', context.l10n.edPageHeadingHint, () => onKind(DocBlockKind.heading)),
          btn('note', context.l10n.edPageParagraph, () => onKind(DocBlockKind.paragraph)),
          btn('checklist', context.l10n.edPageTodo, () => onKind(DocBlockKind.task)),
          KeyedSubtree(key: const Key('tb-style'), child: btn('type', context.edFmt.styleButton, onStyle)),
          KeyedSubtree(key: const Key('tb-table'), child: btn('grid', context.edFmt.tableButton, onTable)),
          Container(width: AppTokens.stroke, height: AppTokens.s6, margin: const EdgeInsets.symmetric(horizontal: AppTokens.s1), color: t.line),
          btn('plus', context.l10n.edPageAddBlock, onAdd),
          btn('arrow_up', context.l10n.edPageMoveUp, onUp),
          btn('arrow_down', context.l10n.edPageMoveDown, onDown),
          btn('trash', context.l10n.edPageDeleteBlock, onDelete, danger: true),
        ]),
      ),
    );
  }
}

class _LeaveDialog extends StatelessWidget {
  const _LeaveDialog({required this.conflict});
  final bool conflict;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(conflict ? context.l10n.edPageEditedElsewhere : context.l10n.edPageNotSaved, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25)),
          const SizedBox(height: AppTokens.s2),
          Text(
            conflict ? context.l10n.edPageLeaveConflictText : context.l10n.edPageLeaveFailText,
            style: ts(t.ink2, AppTokens.tBody, h: 1.5),
          ),
          const SizedBox(height: AppTokens.s5),
          PillButton(label: context.l10n.edPageStay, onTap: () => Navigator.of(context).pop(false)),
          const SizedBox(height: AppTokens.s2),
          PillButton(label: context.l10n.edPageLeaveDiscard, kind: BtnKind.dangerSoft, onTap: () => Navigator.of(context).pop(true)),
        ]),
      ),
    );
  }
}

class _ConflictDialog extends StatelessWidget {
  const _ConflictDialog({required this.remoteTitle});
  final String remoteTitle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.l10n.edPageEditedElsewhere, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25)),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.edPageRemoteTitleAsk(remoteTitle), style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          const SizedBox(height: AppTokens.s5),
          PillButton(label: context.l10n.edPageKeepMine, onTap: () => Navigator.of(context).pop(true)),
          const SizedBox(height: AppTokens.s2),
          PillButton(label: context.l10n.edPageUseNew, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop(false)),
          const SizedBox(height: AppTokens.s2),
          PillButton(label: context.l10n.edPageLater, kind: BtnKind.text, onTap: () => Navigator.of(context).pop()),
        ]),
      ),
    );
  }
}

/// Thẻ nhỏ ở dòng việc: người được giao (chữ cái đầu) và ngày hạn theo lịch của người xem.
class _TaskChip extends StatelessWidget {
  const _TaskChip({super.key, required this.task, required this.members, required this.tz, required this.labels});
  final DayTask task;
  final List<Member> members;
  final String tz;
  final CalendarLabels labels;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final who = members.where((m) => m.id == task.assigneeId).firstOrNull;
    final palette = t.eventColors;
    return Container(
      margin: const EdgeInsets.only(left: AppTokens.s1),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.s1),
      decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (who != null) ...[
          Container(width: AppTokens.d20, height: AppTokens.d20, alignment: Alignment.center, decoration: BoxDecoration(color: palette[who.colorIndex % palette.length], shape: BoxShape.circle), child: FittedBox(fit: BoxFit.scaleDown, child: Text(who.initial, style: ts(t.onColor, AppTokens.tMicro, w: FontWeight.w800, h: 1)))),
          const SizedBox(width: AppTokens.s1h),
        ],
        Text(labels.dayMonth(task.dayIn(tz)), style: ts(t.primary, AppTokens.tXs, w: FontWeight.w700, h: 1.2)),
      ]),
    );
  }
}


/// Cấu hình kiểm tra chính tả của ô soạn thảo: tắt theo cài đặt Ghi chú, hoặc khi hệ điều hành không có dịch vụ kiểm tra.
SpellCheckConfiguration spellCheckFor({required bool enabled, required bool nativeAvailable}) => enabled && nativeAvailable ? const SpellCheckConfiguration() : const SpellCheckConfiguration.disabled();
