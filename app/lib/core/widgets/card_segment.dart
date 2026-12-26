import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Một đoạn của thẻ liền: nền bo theo vị trí và viền vẽ phía trên nội dung.
class CardSegment extends StatelessWidget {
  const CardSegment({super.key, required this.first, required this.last, required this.child, this.horizontalMargin = AppTokens.s4});
  final bool first, last;
  final Widget child;

  /// Lề hai bên (0 khi danh sách đã có lề riêng).
  final double horizontalMargin;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = Radius.circular(AppTokens.rLg);
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.vertical(top: first ? r : Radius.zero, bottom: last ? r : Radius.zero)),
      child: CustomPaint(foregroundPainter: SegmentBorderPainter(color: t.line, radius: AppTokens.rLg, width: AppTokens.stroke, first: first, last: last), child: child),
    );
  }
}

class SegmentBorderPainter extends CustomPainter {
  const SegmentBorderPainter({required this.color, required this.radius, required this.width, required this.first, required this.last});
  final Color color;
  final double radius, width;
  final bool first, last;

  @override
  void paint(Canvas canvas, Size size) {
    final h = width / 2, rr = radius - h;
    final l = h, r = size.width - h, top = h, bottom = size.height - h;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..isAntiAlias = true;
    final path = Path();
    if (first && last) {
      path.addRRect(RRect.fromLTRBR(l, top, r, bottom, Radius.circular(rr)));
    } else if (first) {
      path
        ..moveTo(l, size.height)
        ..lineTo(l, top + rr)
        ..arcToPoint(Offset(l + rr, top), radius: Radius.circular(rr))
        ..lineTo(r - rr, top)
        ..arcToPoint(Offset(r, top + rr), radius: Radius.circular(rr))
        ..lineTo(r, size.height);
    } else if (last) {
      path
        ..moveTo(l, 0)
        ..lineTo(l, bottom - rr)
        ..arcToPoint(Offset(l + rr, bottom), radius: Radius.circular(rr), clockwise: false)
        ..lineTo(r - rr, bottom)
        ..arcToPoint(Offset(r, bottom - rr), radius: Radius.circular(rr), clockwise: false)
        ..lineTo(r, 0);
    } else {
      path
        ..moveTo(l, 0)
        ..lineTo(l, size.height)
        ..moveTo(r, 0)
        ..lineTo(r, size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(SegmentBorderPainter o) => o.color != color || o.radius != radius || o.width != width || o.first != first || o.last != last;
}
