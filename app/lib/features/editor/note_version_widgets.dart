import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart' show ts;
import '../../data/models/note_document.dart';
import '../../data/versions/doc_diff.dart';
import '../../data/versions/version_history.dart';
import 'note_versions_strings.dart';

/// "Thứ Sáu, 4/12 · 09:00" theo múi giờ người xem.
String versionWhen(DateTime utc, String tz, CalendarLabels labels) {
  final w = wallTime(utc, tz);
  return '${labels.dayLabel(DateTime(w.year, w.month, w.day))} · ${w.hour.toString().padLeft(2, '0')}:${w.minute.toString().padLeft(2, '0')}';
}

TextStyle _blockStyle(BuildContext context, DocBlockKind k, {bool done = false}) {
  final t = context.tokens;
  return switch (k) {
    DocBlockKind.heading => ts(t.primary, AppTokens.tH, w: FontWeight.w800, h: 1.3),
    DocBlockKind.subheading => ts(t.ink, AppTokens.tH, w: FontWeight.w700, h: 1.3),
    DocBlockKind.task => ts(done ? t.ink3 : t.ink, AppTokens.tBody, h: 1.5).copyWith(decoration: done ? TextDecoration.lineThrough : null),
    DocBlockKind.mono => ts(t.ink, AppTokens.tSm, h: 1.5).copyWith(fontFamily: AppTokens.fontMono, fontFamilyFallback: AppTokens.fontMonoFallback),
    _ => ts(t.ink, AppTokens.tBody, h: 1.5),
  };
}

/// Nội dung chỉ đọc của một phiên bản.
class VersionDocView extends StatelessWidget {
  const VersionDocView({super.key, required this.doc});
  final NoteDocument doc;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(doc.title.trim().isEmpty ? NoteVersionsStrings.untitled : doc.title, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
      const SizedBox(height: AppTokens.s3),
      for (final b in doc.blocks) _BlockLine(block: b),
    ]);
  }
}

class _BlockLine extends StatelessWidget {
  const _BlockLine({required this.block});
  final DocBlock block;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = block.isTable ? '${NoteVersionsStrings.tableBlock} ${block.cells.length}×${block.cells.isEmpty ? 0 : block.cells.first.length}' : block.text;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (block.kind == DocBlockKind.task) ...[Padding(padding: const EdgeInsets.only(top: AppTokens.sHalf), child: AppIcon.sm(block.done ? 'check' : 'checklist', color: block.done ? t.success : t.ink3)), const SizedBox(width: AppTokens.s2)],
        Expanded(child: Text(text.isEmpty ? NoteVersionsStrings.emptyBlock : text, style: _blockStyle(context, block.kind, done: block.done).copyWith(color: text.isEmpty ? t.ink3 : null))),
      ]),
    );
  }
}

/// So sánh một phiên bản với bản hiện tại: chữ thêm (xanh, gạch chân), chữ xóa (đỏ, gạch ngang), khối thêm/xóa nguyên khối.
class VersionDiffView extends StatelessWidget {
  const VersionDiffView({super.key, required this.diff, this.showSummary = true});
  final DocDiff diff;

  /// Dòng tóm tắt "So với bản hiện tại…" (chỉ đúng ở màn xem một bản; màn so sánh hai bản có tóm tắt riêng).
  final bool showSummary;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (showSummary)
        Container(
        key: const Key('vv-diff-summary'),
        padding: const EdgeInsets.all(AppTokens.s3),
        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
        child: Text(diff.isEmpty ? NoteVersionsStrings.diffNone : NoteVersionsStrings.diffSummary(diff.added, diff.removed, diff.changed), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
      ),
      if (diff.titleChanged) ...[
        if (showSummary) const SizedBox(height: AppTokens.s3),
        Text(NoteVersionsStrings.diffTitleChanged, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
        _Spans(key: const Key('vv-diff-title'), spans: diff.titleSpans, base: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
      ],
      if (diff.reordered) ...[const SizedBox(height: AppTokens.s2), Text(NoteVersionsStrings.reordered, style: ts(t.ink3, AppTokens.tXs))],
      const SizedBox(height: AppTokens.s3),
      for (final b in diff.blocks) _DiffLine(diff: b),
    ]);
  }
}

class _Spans extends StatelessWidget {
  const _Spans({super.key, required this.spans, required this.base});
  final List<DiffSpan> spans;
  final TextStyle base;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Text.rich(TextSpan(children: [
      for (final s in spans)
        TextSpan(
          text: s.text,
          style: switch (s.op) {
            DiffOp.equal => base,
            DiffOp.insert => base.copyWith(backgroundColor: t.successSoft, color: t.success, decoration: TextDecoration.underline),
            DiffOp.delete => base.copyWith(backgroundColor: t.dangerSoft, color: t.danger, decoration: TextDecoration.lineThrough),
          },
        ),
    ]));
  }
}

class _DiffLine extends StatelessWidget {
  const _DiffLine({required this.diff});
  final BlockDiff diff;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final block = diff.after ?? diff.before!;
    final base = _blockStyle(context, block.kind, done: block.done);
    final tags = [if (diff.kindChanged) NoteVersionsStrings.kindChanged, if (diff.doneChanged) NoteVersionsStrings.doneChanged];
    final label = switch (diff.change) {
      BlockChange.added => NoteVersionsStrings.blockAdded(block.text),
      BlockChange.removed => NoteVersionsStrings.blockRemoved(block.text),
      _ => block.text,
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Padding(
        key: Key('vv-diff-${diff.blockId}'),
        padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (diff.spans.isEmpty) Text(NoteVersionsStrings.emptyBlock, style: base.copyWith(color: t.ink3)) else _Spans(spans: diff.spans, base: base),
          if (tags.isNotEmpty) Text(tags.join(' · '), style: ts(t.accent, AppTokens.tXs, w: FontWeight.w700)),
        ]),
      ),
    );
  }
}


/// So sánh hai cột "Trước | Sau": mỗi khối một hàng; khối thêm chỉ có cột Sau, khối xóa chỉ có cột Trước, khối đổi tô chữ xóa ở Trước và chữ thêm ở Sau.
class VersionColumnsView extends StatelessWidget {
  const VersionColumnsView({super.key, required this.diff});
  final DocDiff diff;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget cell(String? head, Widget? child) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(AppTokens.s2),
            decoration: BoxDecoration(color: child == null ? t.bg : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rSm)),
            child: child == null ? const SizedBox(height: AppTokens.s4) : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [if (head != null) Text(head, style: ts(t.ink3, AppTokens.tMicro, w: FontWeight.w700)), child]),
          ),
        );
    Widget side(BlockDiff b, bool before) {
      final block = (before ? b.before : b.after) ?? (b.after ?? b.before)!;
      final spans = [for (final s in b.spans) if (before ? s.op != DiffOp.insert : s.op != DiffOp.delete) s];
      final base = _blockStyle(context, block.kind, done: block.done);
      return spans.isEmpty ? Text(NoteVersionsStrings.emptyBlock, style: base.copyWith(color: t.ink3)) : _Spans(spans: spans, base: base);
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (diff.titleChanged) ...[
        Text(NoteVersionsStrings.diffTitleChanged, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
        _Spans(key: const Key('cmp-col-title'), spans: diff.titleSpans, base: ts(t.ink, AppTokens.tH, w: FontWeight.w800, h: 1.25)),
        const SizedBox(height: AppTokens.s3),
      ],
      Row(children: [
        Expanded(child: Text(NoteVersionsStrings.compareBefore, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
        const SizedBox(width: AppTokens.s2),
        Expanded(child: Text(NoteVersionsStrings.compareAfter, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
      ]),
      const SizedBox(height: AppTokens.s1),
      for (final b in diff.blocks)
        Padding(
          key: Key('cmp-col-${b.blockId}'),
          padding: const EdgeInsets.only(bottom: AppTokens.s2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            cell(null, b.change == BlockChange.added ? null : side(b, true)),
            const SizedBox(width: AppTokens.s2),
            cell(null, b.change == BlockChange.removed ? null : side(b, false)),
          ]),
        ),
    ]);
  }
}

/// Nhãn tên phiên bản (sao + tên) hoặc null khi chưa đặt tên.
Widget? versionNameChip(BuildContext context, DocVersion v, {Key? key}) {
  final name = v.name;
  if (name == null) return null;
  final t = context.tokens;
  return Row(key: key, mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('star', color: t.warn), const SizedBox(width: AppTokens.s1), Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)))]);
}
