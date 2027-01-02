import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/highlight_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/editor_providers.dart';
import 'note_format_strings.dart';

/// SCR-NOTE-TEXTSTYLE (Gói WP-04, lát 1) — sheet kiểu chữ (Tiêu đề, Tiêu đề phụ, Nội dung, Monospace) và màu tô sáng cho KHỐI đang chọn.
/// Áp dụng ngay và phản ánh trạng thái hiện tại của khối. Tô sáng hiện áp cho cả khối (chưa theo vùng chọn chữ).
Future<void> showTextStyleSheet(BuildContext context, {required EditorArgs args, required String blockId}) =>
    showEventSheet<void>(context, (_) => TextStyleSheet(args: args, blockId: blockId));

class TextStyleSheet extends ConsumerWidget {
  const TextStyleSheet({super.key, required this.args, required this.blockId});
  final EditorArgs args;
  final String blockId;

  static List<(DocBlockKind, String)> _styles(BuildContext context) => [
    (DocBlockKind.heading, context.edFmt.styleHeading),
    (DocBlockKind.subheading, context.edFmt.styleSubheading),
    (DocBlockKind.paragraph, context.edFmt.styleBody),
    (DocBlockKind.mono, context.edFmt.styleMono),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final block = ref.watch(editorProvider(args)).asData?.value.doc.blocks.where((b) => b.id == blockId).firstOrNull;
    final notifier = ref.read(editorProvider(args).notifier);

    Widget option(DocBlockKind kind, String label) {
      final on = block?.kind == kind;
      final style = switch (kind) {
        DocBlockKind.heading => ts(on ? t.primary : t.ink, AppTokens.tTitle, w: FontWeight.w800),
        DocBlockKind.subheading => ts(on ? t.primary : t.ink, AppTokens.tH, w: FontWeight.w700),
        DocBlockKind.mono => ts(on ? t.primary : t.ink, AppTokens.tBody).copyWith(fontFamily: AppTokens.fontMono, fontFamilyFallback: AppTokens.fontMonoFallback),
        _ => ts(on ? t.primary : t.ink, AppTokens.tBody),
      };
      return Semantics(
        button: true,
        inMutuallyExclusiveGroup: true,
        checked: on,
        label: label,
        excludeSemantics: true, enabled: block != null, onTap: block == null ? null : () => notifier.setKind(blockId, kind),
        child: GestureDetector(
          key: Key('style-${kind.name}'),
          behavior: HitTestBehavior.opaque,
          onTap: block == null ? null : () => notifier.setKind(blockId, kind),
          child: Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: on ? Border.all(color: t.primary, width: AppTokens.strokeStrong) : null),
            child: Text(label, style: style),
          ),
        ),
      );
    }

    Widget dot(int n) {
      final on = (block?.highlight ?? 0) == n;
      final fill = t.highlightFill(n);
      return Semantics(
        button: true,
        inMutuallyExclusiveGroup: true,
        checked: on,
        label: n == 0 ? context.edFmt.noHighlight : context.edFmt.highlightLabel(n),
        excludeSemantics: true, enabled: block != null, onTap: block == null ? null : () => notifier.setHighlight(blockId, n),
        child: GestureDetector(
          key: Key('hl-$n'),
          behavior: HitTestBehavior.opaque,
          onTap: block == null ? null : () => notifier.setHighlight(blockId, n),
          child: SizedBox(
            width: AppTokens.touch,
            height: AppTokens.touch,
            child: DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: fill ?? t.surface, border: Border.all(color: on ? t.primary : t.line, width: on ? 3 : 1)),
              child: Center(child: n == 0 ? AppIcon('x', color: t.ink2) : (on ? AppIcon.sm('check', color: t.ink) : null)),
            ),
          ),
        ),
      );
    }

    return SheetFrame(
      title: context.edFmt.styleTitle,
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(AppTokens.s3),
          decoration: BoxDecoration(color: t.infoSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Row(children: [AppIcon.sm('info', color: t.info), const SizedBox(width: AppTokens.s2), Expanded(child: Text(context.edFmt.styleHint, style: ts(t.info, AppTokens.tSm, h: 1.4)))]),
        ),
        const SizedBox(height: AppTokens.s3),
        Text(context.edFmt.styleSection, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s2),
        // Hai cột, mỗi hàng cao theo ô cao nhất: chữ to thì ô cao lên, không cắt (Q350).
        for (var i = 0; i < _styles(context).length; i += 2) ...[
          if (i > 0) const SizedBox(height: AppTokens.s2),
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var j = i; j < i + 2; j++) ...[
                if (j > i) const SizedBox(width: AppTokens.s2),
                Expanded(child: j < _styles(context).length ? option(_styles(context)[j].$1, _styles(context)[j].$2) : const SizedBox.shrink()),
              ],
            ]),
          ),
        ],
        const SizedBox(height: AppTokens.s3),
        Text(context.edFmt.highlightSection, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s2),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [for (var n = 0; n <= highlightColors; n++) dot(n)]),
      ]),
      actions: PillButton(key: const Key('style-close'), label: context.edFmt.close, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop()),
    );
  }
}
