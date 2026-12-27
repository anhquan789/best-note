import '../../core/widgets/min_height.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/app_snack_bar.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/note_find.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/note_view_providers.dart';
import '../../core/state/app_state.dart';
import '../../data/providers/editor_providers.dart';
import '../../data/providers/note_lock_providers.dart';
import '../../data/repositories/note_documents_repository.dart';
import '../../l10n/l10n.dart';
import 'note_view_strings.dart';
import 'note_gone.dart';

/// SCR-NOTE-FIND (Gói WP-03, lát 2) — Tìm trong một ghi chú: tô sáng mọi chỗ khớp, nhảy giữa các kết quả (nút, Enter / Shift+Enter),
/// tiếng Việt có/không dấu và tiếng Nhật, tùy chọn phân biệt hoa/thường. Tìm dùng được ở mọi vai trò và khi ngoại tuyến.
/// SCR-EDIT-FIND: thay thế (Thay / Thay tất cả, hoàn tác một bước) từ Người chỉnh sửa và khi ghi chú không khóa.
/// Trạng thái: default (có kết quả), none (không có kết quả), đang tải, lỗi.
class NoteFindPage extends ConsumerStatefulWidget {
  const NoteFindPage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<NoteFindPage> createState() => _NoteFindPageState();
}

class _NoteFindPageState extends ConsumerState<NoteFindPage> {
  final _query = TextEditingController();
  final _keys = <String, GlobalKey>{};
  var _matchCase = false;
  var _index = 0;
  final _replacement = TextEditingController();
  var _replacing = false, _busy = false;
  ScaffoldMessengerState? _undoAt; // nơi đang hiện nút Hoàn tác; null khi không hiện
  Object? _undoShown;

  @override
  void dispose() {
    _query.dispose();
    _replacement.dispose();
    // Rời màn thì cất nút Hoàn tác: người dùng có thể đã sửa tiếp ở màn soạn, trả lại khối cũ sẽ đè lên.
    final at = _undoAt;
    if (at != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (at.mounted) at.hideCurrentSnackBar();
      });
    }
    super.dispose();
  }

  /// Đang mở Thay thế thì phải khớp đúng dấu ("ban" không được đổi luôn "bạn") và không giới hạn số chỗ, để chỗ tô sáng đúng bằng chỗ sẽ thay.
  List<FindMatch> _matches(NoteDocument doc) {
    final blocks = findBlocksOf(doc);
    return _replacing
        ? findInNote(blocks, _query.text, matchCase: _matchCase, keepMarks: true, limit: blocks.fold(1, (n, b) => n + b.text.length))
        : findInNote(blocks, _query.text, matchCase: _matchCase);
  }

  void _jump(List<FindMatch> matches) {
    if (matches.isEmpty) return;
    final d = context.motion.base;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final m = matches[_index.clamp(0, matches.length - 1)];
      final ctx = _keys[m.inCell ? _cellKey(m.blockId, m.row, m.col) : m.blockId]?.currentContext;
      if (ctx == null || !ctx.mounted) return;
      Scrollable.ensureVisible(ctx, duration: d, alignment: .35, curve: AppMotion.standard);
    });
  }

  void _step(List<FindMatch> matches, int delta) {
    if (matches.isEmpty) return;
    setState(() => _index = stepMatch(_index, matches.length, delta));
    _jump(matches);
  }

  void _changed(NoteDocument doc) {
    setState(() => _index = 0);
    _jump(_matches(doc));
  }

  /// Sửa qua bộ điều khiển trình soạn thảo (màn soạn bên dưới, nếu có, dùng chung nên không xung đột); lưu ngay rồi đọc lại.
  Future<T?> _edit<T>(T Function(EditorNotifier n, NoteDocument doc) op) async {
    final provider = editorProvider(EditorArgs(noteId: widget.noteId));
    final hold = ref.listenManual(provider, (_, _) {});
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.findReplaceFailed;
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _busy = true);
    try {
      final state = await container.read(provider.future);
      final n = container.read(provider.notifier);
      final result = op(n, state.doc);
      await n.flush();
      final save = container.read(provider).asData?.value.save;
      if (save == SaveStatus.failed || save == SaveStatus.conflict) throw DocumentException(failed);
      return result;
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      return null;
    } finally {
      hold.close();
      if (mounted) {
        ref.invalidate(noteViewDocProvider(widget.noteId));
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _replace({required bool all}) async {
    final replacement = _replacement.text, index = _index;
    final done = await _edit((n, doc) {
      final matches = _matches(doc);
      if (matches.isEmpty) return (const <DocBlock>[], 0);
      final targets = all ? matches : [matches[index.clamp(0, matches.length - 1)]];
      return (n.replaceMatches(targets, replacement), targets.length);
    });
    if (done == null || done.$1.isEmpty || !mounted) return;
    final (before, count) = done;
    final messenger = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    _undoAt = messenger;
    final bar = showAppSnackBar(messenger, context.l10n.findReplaced(count),
        action: SnackBarAction(label: context.l10n.trashUndo, onPressed: () {
          if (mounted) _edit((n, _) => n.restoreBlocks(before));
        }));
    _undoShown = bar;
    unawaited(bar.closed.then((_) {
      if (identical(_undoShown, bar)) _undoAt = null;
    }));
  }

  void _clearQuery() {
    _query.clear();
    setState(() => _index = 0);
  }

  void _toggleCase(NoteDocument? doc) {
    setState(() {
      _matchCase = !_matchCase;
      _index = 0;
    });
    if (doc != null) _jump(_matches(doc));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final canReplace = ref.watch(currentRoleProvider).canEdit && !(ref.watch(noteLockSettingsProvider)[widget.noteId]?.enabled ?? false);
    final async = ref.watch(noteViewDocProvider(widget.noteId));
    final doc = async.asData?.value;
    final matches = doc == null ? const <FindMatch>[] : _matches(doc);
    final index = matches.isEmpty ? 0 : _index.clamp(0, matches.length - 1);
    final hasQuery = _query.text.isNotEmpty;

    final Widget body = async.when(
      loading: () => const NotesSkeleton(),
      error: (e, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: context.edView.loadError,
        text: noteGone(e) ? context.l10n.noteStyleNotFoundText : '',
        actions: [PillButton(label: context.edView.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(noteViewDocProvider(widget.noteId)))],
      ),
      data: (d) => _Doc(doc: d, matches: matches, current: index, keys: _keys),
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        child: MinHeightPage(child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
            child: Row(children: [
              _IconBtn(icon: 'arrow_left', label: context.edView.back, onTap: () => context.canPop() ? context.pop() : context.go('/notes')),
              Expanded(child: Semantics(header: true, child: Text(doc?.title.trim().isNotEmpty ?? false ? doc!.title : context.edView.findChip, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700)))),
            ]),
          ),
          Expanded(child: body),
          Container(
            decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
            padding: const EdgeInsets.fromLTRB(AppTokens.s3, AppTokens.s2, AppTokens.s3, AppTokens.s2),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(minHeight: AppTokens.touch),
                    padding: const EdgeInsets.only(left: AppTokens.s4),
                    decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                    child: Row(children: [
                      AppIcon.sm('search', color: t.ink3),
                      const SizedBox(width: AppTokens.s2),
                      Expanded(
                        child: TextField(
                          key: const Key('find-field'),
                          controller: _query,
                          autofocus: true,
                          autocorrect: false,
                          textInputAction: TextInputAction.search,
                          onChanged: (_) => doc == null ? setState(() => _index = 0) : _changed(doc),
                          onSubmitted: (_) => _step(matches, 1),
                          style: ts(t.ink, AppTokens.tBody),
                          decoration: InputDecoration.collapsed(hintText: context.edView.findHint, hintStyle: ts(t.ink3, AppTokens.tBody)),
                        ),
                      ),
                      if (hasQuery)
                        Semantics(
                          button: true,
                          label: context.edView.clear,
                          excludeSemantics: true, onTap: _clearQuery,
                          child: GestureDetector(
                            key: const Key('find-clear'),
                            behavior: HitTestBehavior.opaque,
                            onTap: _clearQuery,
                            child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm('x', color: t.ink2))),
                          ),
                        )
                      else
                        const SizedBox(width: AppTokens.s4),
                    ]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
                  child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: AppTokens.touchLg),
                  child: Semantics(
                    liveRegion: true,
                    label: !hasQuery ? null : (matches.isEmpty ? context.edView.none : context.edView.countLabel(index, matches.length)),
                    excludeSemantics: true,
                    child: Text(
                      key: const Key('find-count'),
                      !hasQuery ? '' : (matches.isEmpty ? context.edView.none : context.edView.count(index, matches.length)),
                      textAlign: TextAlign.center,
                      style: ts(hasQuery && matches.isEmpty ? t.danger : t.ink2, AppTokens.tSm, w: FontWeight.w700),
                    ),
                  ),
                  ),
                ),
                _IconBtn(key: const Key('find-prev'), icon: 'chevron_u', label: context.edView.prev, enabled: matches.isNotEmpty, onTap: () => _step(matches, -1)),
                _IconBtn(key: const Key('find-next'), icon: 'chevron_d', label: context.edView.next, enabled: matches.isNotEmpty, onTap: () => _step(matches, 1)),
              ]),
              if (canReplace && _replacing) ...[
                const SizedBox(height: AppTokens.s2),
                Text(context.l10n.findReplaceMarksHint, style: ts(t.ink2, AppTokens.tSm)),
                const SizedBox(height: AppTokens.s2),
                Container(
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                  decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: TextField(
                    key: const Key('replace-field'),
                    controller: _replacement,
                    autocorrect: false,
                    style: ts(t.ink, AppTokens.tBody),
                    decoration: InputDecoration.collapsed(hintText: context.l10n.findReplaceHint, hintStyle: ts(t.ink3, AppTokens.tBody)),
                  ),
                ),
                const SizedBox(height: AppTokens.s2),
                Row(children: [
                  Expanded(child: PillButton(key: const Key('replace-one'), label: context.l10n.findReplaceOne, kind: BtnKind.outline, onTap: matches.isEmpty || _busy ? null : () => _replace(all: false))),
                  const SizedBox(width: AppTokens.s2),
                  Expanded(child: PillButton(key: const Key('replace-all'), label: context.l10n.findReplaceAll, onTap: matches.isEmpty || _busy ? null : () => _replace(all: true))),
                ]),
              ],
              if (canReplace) Align(alignment: Alignment.centerLeft, child: PillButton(key: const Key('replace-toggle'), label: context.l10n.findReplaceToggle, kind: BtnKind.text, expand: false, onTap: () => setState(() {
                _replacing = !_replacing;
                _index = 0;
              }))),
              Semantics(
                checked: _matchCase,
                label: context.edView.matchCase,
                excludeSemantics: true, onTap: () => _toggleCase(doc),
                child: GestureDetector(
                  key: const Key('find-case'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toggleCase(doc),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
                    child: Row(children: [
                      Container(
                        width: AppTokens.s6,
                        height: AppTokens.s6,
                        decoration: BoxDecoration(color: _matchCase ? t.primary : t.surface, borderRadius: BorderRadius.circular(AppTokens.rSm), border: Border.all(color: _matchCase ? t.primary : t.ink3, width: AppTokens.strokeStrong)),
                        child: _matchCase ? Center(child: AppIcon.sm('check', color: t.primaryInk)) : null,
                      ),
                      const SizedBox(width: AppTokens.s2),
                      Text(context.edView.matchCase, style: ts(t.ink2, AppTokens.tSm)),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ])),
      ),
    );
  }
}

class _Doc extends StatelessWidget {
  const _Doc({required this.doc, required this.matches, required this.current, required this.keys});
  final NoteDocument doc;
  final List<FindMatch> matches;
  final int current;
  final Map<String, GlobalKey> keys;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (doc.blocks.every((b) => b.plainText.trim().isEmpty)) {
      return Center(child: Padding(padding: const EdgeInsets.all(AppTokens.s6), child: Text(context.edView.findEmptyDoc, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tBody))));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
      children: [
        for (final b in doc.blocks)
          Padding(
            key: keys.putIfAbsent(b.id, () => GlobalKey()),
            padding: EdgeInsets.only(top: b.isHeadingLike ? AppTokens.s3 : 0, bottom: AppTokens.s3),
            child: b.isTable
                ? _FindTable(block: b, matches: [for (var i = 0; i < matches.length; i++) if (matches[i].blockId == b.id) (matches[i], i == current)], keys: keys)
                : _BlockText(block: b, matches: [for (var i = 0; i < matches.length; i++) if (matches[i].blockId == b.id) (matches[i], i == current)]),
          ),
      ],
    );
  }
}

class _BlockText extends StatelessWidget {
  const _BlockText({required this.block, required this.matches});
  final DocBlock block;
  final List<(FindMatch, bool)> matches;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final base = switch (block.kind) {
      DocBlockKind.heading => ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.3),
      DocBlockKind.task => ts(block.done ? t.ink3 : t.ink2, AppTokens.tBody, h: 1.8).copyWith(decoration: block.done ? TextDecoration.lineThrough : null),
      DocBlockKind.subheading => ts(t.ink, AppTokens.tH, w: FontWeight.w700, h: 1.3),
      DocBlockKind.mono => ts(t.ink2, AppTokens.tSm, h: 1.6).copyWith(fontFamily: AppTokens.fontMono, fontFamilyFallback: AppTokens.fontMonoFallback),
      DocBlockKind.paragraph || DocBlockKind.table => ts(t.ink2, AppTokens.tBody, h: 1.8),
    };
    return Text.rich(TextSpan(style: base, children: _highlight(t, block.text, matches)));
  }
}

String _cellKey(String blockId, int row, int col) => '$blockId:$row:$col';

/// Chữ kèm tô sáng các chỗ khớp; chỗ đang chọn đậm hơn.
List<InlineSpan> _highlight(AppTokens t, String text, List<(FindMatch, bool)> matches) {
  final spans = <InlineSpan>[];
  var pos = 0;
  for (final (m, cur) in matches) {
    if (m.start > pos) spans.add(TextSpan(text: text.substring(pos, m.start)));
    spans.add(TextSpan(text: text.substring(m.start, m.end), style: TextStyle(backgroundColor: cur ? t.accent : t.accentSoft, color: cur ? t.onAccent : t.ink, fontWeight: cur ? FontWeight.w800 : null)));
    pos = m.end;
  }
  if (pos < text.length) spans.add(TextSpan(text: text.substring(pos)));
  return spans;
}

/// Bảng chỉ để đọc, giữ hàng và cột để thấy chỗ khớp nằm ở ô nào; rộng quá thì cuộn ngang.
class _FindTable extends StatelessWidget {
  const _FindTable({required this.block, required this.matches, required this.keys});
  final DocBlock block;
  final List<(FindMatch, bool)> matches;
  final Map<String, GlobalKey> keys;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder.all(color: t.line, width: AppTokens.stroke),
        children: [
          for (var r = 0; r < block.cells.length; r++)
            TableRow(children: [
              for (var c = 0; c < block.cells[r].length; c++)
                KeyedSubtree(
                  key: keys.putIfAbsent(_cellKey(block.id, r, c), () => GlobalKey()),
                  child: ConstrainedBox(
                    key: Key('cell-${block.id}-$r-$c'),
                    constraints: const BoxConstraints(minWidth: AppTokens.d64, maxWidth: AppTokens.d206),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
                      child: Text.rich(TextSpan(
                        style: ts(t.ink2, AppTokens.tBody, w: block.headerRow && r == 0 ? FontWeight.w800 : FontWeight.w400, h: 1.5),
                        children: _highlight(t, block.cells[r][c], [for (final m in matches) if (m.$1.row == r && m.$1.col == c) m]),
                      )),
                    ),
                  ),
                ),
            ]),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({super.key, required this.icon, required this.label, required this.onTap, this.enabled = true});
  final String icon, label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true, onTap: enabled ? onTap : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: enabled ? t.ink : t.ink3))),
      ),
    );
  }
}
