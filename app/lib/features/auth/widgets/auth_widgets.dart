import 'package:best_note/l10n/l10n.dart';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/tokens.dart';

export '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/app_widgets.dart';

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
        boxShadow: [BoxShadow(color: t.primary.withValues(alpha: .28), blurRadius: 22, offset: const Offset(0, 10), spreadRadius: -size * .12)],
      ),
      child: logo,
    );
  }
}

/// `.au-prov` — nút đăng nhập Google / Apple, cao 54, bo 16.
class ProviderButton extends StatelessWidget {
  const ProviderButton({super.key, required this.google, required this.onTap, this.reason, this.reasonKey});
  final bool google;

  /// null = vô hiệu (đang tải hoặc chưa khả dụng).
  final VoidCallback? onTap;

  /// Lý do nút chưa dùng được; hiện dưới nhãn và đọc cùng nhãn.
  final String? reason;
  final Key? reasonKey;

  static Widget mark() => SvgPicture.string(BrandPalette.googleMarkSvg, width: 20, height: 20);

  /// Dấu Apple tô màu [fg] (dùng ở nút và màn phiên hết hạn).
  static Widget appleMark(Color fg) => SvgPicture.string(_apple('#${(fg.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}'), width: 20, height: 20);

  static String _apple(String hex) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="$hex"><path d="M16.37 12.6c-.02-2.2 1.8-3.26 1.88-3.31-1.02-1.5-2.62-1.7-3.19-1.73-1.35-.14-2.65.8-3.34.8-.69 0-1.75-.78-2.88-.76-1.48.02-2.85.86-3.61 2.19-1.54 2.67-.39 6.63 1.1 8.8.73 1.06 1.6 2.25 2.74 2.21 1.1-.04 1.52-.71 2.85-.71 1.33 0 1.7.71 2.87.69 1.19-.02 1.94-1.08 2.66-2.15.84-1.23 1.19-2.42 1.2-2.48-.03-.01-2.3-.88-2.28-3.5zM14.2 6.1c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.54 1.31-.56.65-1.05 1.69-.92 2.68.97.08 1.96-.49 2.56-1.23z"/></svg>';

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final Color bg, fg;
    final shadow = context.tokens.elev1;
    BoxBorder? border;
    if (google) {
      bg = BrandPalette.googleBg(dark);
      fg = BrandPalette.googleFg(dark);
      border = Border.all(color: BrandPalette.googleLine(dark), width: 1.5);
    } else {
      bg = BrandPalette.appleBg(dark);
      fg = BrandPalette.appleFg(dark);
    }
    final label = google ? context.l10n.authSignInGoogle : context.l10n.authSignInApple;
    final hex = '#${(fg.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final why = reason;
    final disabledMark = onTap == null ? .55 : 1.0;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: why == null ? label : '$label. $why',
      excludeSemantics: why != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s1h),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rLg), border: border, boxShadow: shadow),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Chỉ dấu và nhãn mờ khi nút khóa; dòng lý do giữ nguyên màu để đọc được (Q211).
              Opacity(opacity: disabledMark, child: SvgPicture.string(google ? BrandPalette.googleMarkSvg : _apple(hex), width: 20, height: 20)),
              const SizedBox(width: AppTokens.s3),
              Flexible(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Opacity(opacity: disabledMark, child: Text(label, textAlign: TextAlign.center, style: ts(fg, AppTokens.tBody, w: FontWeight.w700))),
                  if (why != null) Text(why, key: reasonKey, textAlign: TextAlign.center, style: ts(fg, AppTokens.tXs)),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
