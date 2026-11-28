import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';

const kLh = 1.45;

TextStyle ts(Color c, double size, {FontWeight w = FontWeight.w400, double h = kLh, double ls = 0}) =>
    TextStyle(color: c, fontSize: size, fontWeight: w, height: h, letterSpacing: ls);

/// `.au-stage`: nền có hai đốm mờ (primary-soft góc trên trái, accent-soft góc dưới phải).
class AuthStage extends StatelessWidget {
  const AuthStage({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final size = MediaQuery.sizeOf(context);
    final vmin = size.shortestSide;
    Widget blob(double d, Color c) => ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 46, sigmaY: 46),
          child: Container(width: d, height: d, decoration: BoxDecoration(color: c.withValues(alpha: .55), shape: BoxShape.circle)),
        );
    return ColoredBox(
      color: t.bg,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRect(
              child: Stack(children: [
                Positioned(left: -.16 * vmin, top: -.14 * vmin, child: blob(.62 * vmin, t.primarySoft)),
                Positioned(right: -.14 * vmin, bottom: .06 * vmin, child: blob(.50 * vmin, t.accentSoft)),
              ]),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

/// Logo ứng dụng (SVG 96×96 trong prototype).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 84, this.shadow = true});
  final double size;
  final bool shadow;

  String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96">'
        '<rect x="6" y="6" width="84" height="84" rx="26" fill="${_hex(t.primary)}"/>'
        '<rect x="24" y="26" width="48" height="46" rx="9" fill="${_hex(t.primaryInk)}"/>'
        '<path d="M24 36a10 10 0 0 1 10-10h28a10 10 0 0 1 10 10v3H24z" fill="${_hex(t.accent)}"/>'
        '<path d="M35 57l8 8 17-18" fill="none" stroke="${_hex(t.primary)}" stroke-width="5.5" stroke-linecap="round" stroke-linejoin="round"/>'
        '<circle cx="36" cy="22" r="3.4" fill="${_hex(t.primaryInk)}"/><circle cx="60" cy="22" r="3.4" fill="${_hex(t.primaryInk)}"/></svg>';
    final logo = SvgPicture.string(svg, width: size, height: size);
    if (!shadow) return logo;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .27),
        boxShadow: [BoxShadow(color: const Color(0x470F766E), blurRadius: 22, offset: const Offset(0, 10), spreadRadius: -size * .12)],
      ),
      child: logo,
    );
  }
}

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
        bg = t.danger; fg = Colors.white; border = null;
    }
    final child = Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: small ? 12 : 20),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999), border: border),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leading != null) ...[AppIcon.sm(leading!, color: fg), const SizedBox(width: 8)],
          Flexible(child: Text(label, style: ts(fg, small ? 14 : 16, w: FontWeight.w700), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis)),
          if (trailing != null) ...[const SizedBox(width: 8), AppIcon(trailing!, size: 20, color: fg)],
        ],
      ),
    );
    return Semantics(
      button: true,
      enabled: !disabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(opacity: disabled ? .55 : 1, child: child),
      ),
    );
  }
}

/// `.au-prov` — nút đăng nhập Google / Apple, cao 54, bo 16.
class ProviderButton extends StatelessWidget {
  const ProviderButton({super.key, required this.google, required this.onTap});
  final bool google;
  final VoidCallback onTap;

  static const _googleSvg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/><path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/><path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/><path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/></svg>';

  static Widget mark() => SvgPicture.string(_googleSvg, width: 20, height: 20);

  static String _apple(String hex) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="$hex"><path d="M16.37 12.6c-.02-2.2 1.8-3.26 1.88-3.31-1.02-1.5-2.62-1.7-3.19-1.73-1.35-.14-2.65.8-3.34.8-.69 0-1.75-.78-2.88-.76-1.48.02-2.85.86-3.61 2.19-1.54 2.67-.39 6.63 1.1 8.8.73 1.06 1.6 2.25 2.74 2.21 1.1-.04 1.52-.71 2.85-.71 1.33 0 1.7.71 2.87.69 1.19-.02 1.94-1.08 2.66-2.15.84-1.23 1.19-2.42 1.2-2.48-.03-.01-2.3-.88-2.28-3.5zM14.2 6.1c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.54 1.31-.56.65-1.05 1.69-.92 2.68.97.08 1.96-.49 2.56-1.23z"/></svg>';

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final Color bg, fg;
    List<BoxShadow> shadow = const [BoxShadow(color: Color(0x1414181C), offset: Offset(0, 1), blurRadius: 2)];
    BoxBorder? border;
    if (google) {
      bg = dark ? const Color(0xFF131314) : Colors.white;
      fg = dark ? const Color(0xFFE3E3E3) : const Color(0xFF1F1F1F);
      border = Border.all(color: dark ? const Color(0xFF8E918F) : const Color(0xFFDADCE0), width: 1.5);
    } else {
      bg = dark ? Colors.white : Colors.black;
      fg = dark ? Colors.black : Colors.white;
    }
    final label = google ? 'Đăng nhập bằng Google' : 'Đăng nhập bằng Apple';
    final hex = '#${(fg.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 54,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: border, boxShadow: shadow),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.string(google ? _googleSvg : _apple(hex), width: 20, height: 20),
              const SizedBox(width: 12),
              Text(label, style: ts(fg, 16, w: FontWeight.w700)),
            ],
          ),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: AppIcon.sm(icon, color: ic)),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: ts(fg, 14))),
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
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
      boxShadow: const [BoxShadow(color: Color(0x1414181C), offset: Offset(0, 1), blurRadius: 2)],
    );
