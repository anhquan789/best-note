import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../l10n/l10n.dart';
import 'calendar_l10n.dart';

/// SCR-CAL-COLOR (Gói WP-08) — bảng chọn màu sự kiện: tám màu, mỗi màu kèm tên và hình riêng (không chỉ dựa vào màu), xem trước.
/// Chỉ xem: thấy màu nhưng không đổi được. Trả về chỉ số màu (0..7); null khi hủy.
Future<int?> showColorSheet(BuildContext context, {required int current, required bool canEdit, required String title, required String rangeText}) =>
    showEventSheet<int>(context, (_) => ColorSheet(current: current, canEdit: canEdit, title: title, rangeText: rangeText));

class ColorSheet extends StatefulWidget {
  const ColorSheet({super.key, required this.current, required this.canEdit, required this.title, required this.rangeText});
  final int current;
  final bool canEdit;
  final String title, rangeText;

  @override
  State<ColorSheet> createState() => _ColorSheetState();
}

class _ColorSheetState extends State<ColorSheet> {
  late int _c = widget.current % context.l10n.calColorNames.length;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return SheetFrame(
      title: context.l10n.colorSheetTitle,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!widget.canEdit) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(icon: 'lock', text: context.l10n.colorSheetLocked)),
        Semantics(
          container: true,
          label: context.l10n.colorSheetGroup,
          child: Wrap(spacing: AppTokens.s3, runSpacing: AppTokens.s3, children: [
            for (var i = 0; i < context.l10n.calColorNames.length; i++)
              _Swatch(
                k: 'color-$i',
                color: palette[i % palette.length],
                name: context.l10n.calColorNames[i],
                glyph: calendarColorGlyphs[i],
                on: i == _c,
                enabled: widget.canEdit,
                onTap: () => setState(() => _c = i),
              ),
          ]),
        ),
        const SizedBox(height: AppTokens.s3),
        Text(context.l10n.colorSheetHint, style: ts(t.ink3, AppTokens.tXs, h: 1.45)),
        const SizedBox(height: AppTokens.s4),
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
            decoration: BoxDecoration(
              color: Color.alphaBlend(palette[_c % palette.length].withValues(alpha: .22), t.surface),
              borderRadius: BorderRadius.circular(AppTokens.rMd),
              border: Border(left: BorderSide(color: palette[_c % palette.length], width: AppTokens.s1)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
              Text(context.l10n.colorSheetPreview(widget.rangeText, context.l10n.calColorNames[_c]), style: ts(t.ink2, AppTokens.tSm)),
            ]),
          ),
        ),
      ]),
      actions: SheetActions(prefix: 'color', canEdit: widget.canEdit, onDone: () => Navigator.of(context).pop(_c)),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.k, required this.color, required this.name, required this.glyph, required this.on, required this.enabled, required this.onTap});
  final String k, name, glyph;
  final Color color;
  final bool on, enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: on,
      enabled: enabled,
      label: name,
      excludeSemantics: true, onTap: enabled ? onTap : null,
      child: GestureDetector(
        key: Key(k),
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: AppTokens.d72,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: AppTokens.d60,
              height: AppTokens.touchLg,
              child: Stack(alignment: Alignment.center, children: [
                Container(
                  width: AppTokens.d52,
                  height: AppTokens.d52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: on ? Border.all(color: t.ink, width: 3) : null),
                  child: Text(glyph, style: ts(t.onColor, AppTokens.tXl, w: FontWeight.w800)),
                ),
                if (on) Positioned(right: 0, top: 0, child: Container(width: AppTokens.d22, height: AppTokens.d22, decoration: BoxDecoration(color: t.ink, shape: BoxShape.circle), child: Center(child: AppIcon.sm('check', color: t.bg)))),
              ]),
            ),
            const SizedBox(height: AppTokens.s1),
            Text(name, textAlign: TextAlign.center, style: ts(on ? t.ink : t.ink2, AppTokens.tXs, w: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}
