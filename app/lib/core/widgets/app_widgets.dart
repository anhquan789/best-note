import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'app_icon.dart';

const kLh = 1.45;

TextStyle ts(Color c, double size, {FontWeight w = FontWeight.w400, double h = kLh, double ls = 0}) =>
    TextStyle(color: c, fontSize: size, fontWeight: w, height: h, letterSpacing: ls);

enum BtnKind { primary, text, tonal, outline, dangerSoft, danger }

/// `.btn` — viên thuốc cao 48, chữ w650.
class PillButton extends StatelessWidget {
  const PillButton({super.key, required this.label, this.onTap, this.kind = BtnKind.primary, this.trailing, this.leading, this.height = 48, this.expand = true, this.small = false});
  final String label;
  final VoidCallback? onTap;
  final BtnKind kind;
  final String? trailing, leading;
  final double height;
  final bool expand, small;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final disabled = onTap == null;
    Color bg, fg;
    Border? border;
    switch (kind) {
      case BtnKind.primary:
        bg = t.primary; fg = t.primaryInk; border = null;
      case BtnKind.text:
        bg = Colors.transparent; fg = t.primary; border = null;
      case BtnKind.tonal:
        bg = t.primarySoft; fg = t.primary; border = null;
      case BtnKind.outline:
        bg = Colors.transparent; fg = t.ink; border = Border.all(color: t.line, width: 1.5);
      case BtnKind.dangerSoft:
        bg = t.dangerSoft; fg = t.danger; border = null;
      case BtnKind.danger:
        bg = t.danger; fg = t.onColor; border = null;
    }
    final child = Container(
      constraints: BoxConstraints(minHeight: height),
      padding: EdgeInsets.symmetric(horizontal: small ? AppTokens.s3 : AppTokens.s5, vertical: AppTokens.s1),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill), border: border),
      // Center(widthFactor: 1) để nút `expand: false` ôm nội dung thay vì giãn hết chiều ngang.
      child: Center(
        widthFactor: expand ? null : 1,
        child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leading != null) ...[AppIcon.sm(leading!, color: fg), const SizedBox(width: AppTokens.s2)],
          Flexible(child: Text(label, style: ts(fg, small ? AppTokens.tSm : AppTokens.tBody, w: FontWeight.w700), textAlign: TextAlign.center)), // nhãn nút xuống dòng cho đủ, không cắt (Q307)
          if (trailing != null) ...[const SizedBox(width: AppTokens.s2), AppIcon(trailing!, size: 20, color: fg)],
        ],
      ),
      ),
    );
    // Nhãn khai ở đây và Text bên trong cùng chữ: loại cây con khỏi Semantics để trình đọc không đọc hai lần.
    return Semantics(
      button: true,
      enabled: !disabled,
      label: label,
      onTap: disabled ? null : onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(opacity: disabled ? .55 : 1, child: child),
      ),
    );
  }
}


enum NoteTone { neutral, info, warn, danger, ok }

/// `.au-note` — hộp thông tin có icon.
class NoteBox extends StatelessWidget {
  const NoteBox({super.key, required this.text, this.icon = 'info', this.tone = NoteTone.neutral});
  final String text, icon;
  final NoteTone tone;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg, ic) = switch (tone) {
      NoteTone.neutral => (t.surface2, t.ink2, t.ink3),
      NoteTone.info => (t.infoSoft, t.info, t.info),
      NoteTone.warn => (t.warnSoft, t.warn, t.warn),
      NoteTone.danger => (t.dangerSoft, t.danger, t.danger),
      NoteTone.ok => (t.successSoft, t.success, t.success),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: AppTokens.dPx), child: AppIcon.sm(icon, color: ic)),
          const SizedBox(width: AppTokens.s3),
          Expanded(child: Text(text, style: ts(fg, AppTokens.tSm))),
        ],
      ),
    );
  }
}

/// Thanh nút cố định đáy (`.au-bar`): nền bg, viền trên 1px.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3),
      decoration: BoxDecoration(color: t.bg, border: Border(top: BorderSide(color: t.line))),
      child: child,
    );
  }
}

/// Thẻ trắng có viền trong (card/list).
BoxDecoration cardDecoration(AppTokens t, {double radius = 20}) => BoxDecoration(
      color: t.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: t.line, width: 1.5),
      boxShadow: t.elev1,
    );
