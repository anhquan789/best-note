import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart' show ts;
import '../../data/plans/plans.dart';
import '../../l10n/l10n.dart';
import 'plans_l10n.dart';

/// "0,72" / "1" / "20": số GB gọn, dấu phẩy thập phân kiểu Việt, tối đa 2 chữ số lẻ.
String formatGb(int bytes) {
  final v = bytes / bytesPerGb;
  final s = v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  return s.replaceAll('.', ',');
}

String usageText(LimitKind k, int used, int limit) => k == LimitKind.storage ? '${formatGb(used)} / ${formatGb(limit)} GB' : '$used / $limit';

/// Thanh giới hạn (`.sx-meter2`): đầy dần theo mức dùng, đổi màu theo ngưỡng, có chữ mô tả mức độ (không chỉ màu).
class LimitMeter extends StatelessWidget {
  const LimitMeter({super.key, required this.kind, required this.used, required this.limit});
  final LimitKind kind;
  final int used, limit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final level = levelFor(used, limit);
    final fraction = limit <= 0 ? 1.0 : (used / limit).clamp(0.0, 1.0);
    final (fg, bg, icon, text) = switch (level) {
      LimitLevel.ok => (t.success, t.successSoft, 'check', context.l10n.planMeterOk),
      LimitLevel.near => (t.warn, t.warnSoft, 'info', context.l10n.planMeterNear),
      LimitLevel.full || LimitLevel.over => (t.danger, t.dangerSoft, 'alert', context.l10n.planMeterFull),
    };
    final name = context.l10n.planKindName(kind);
    final value = usageText(kind, used, limit);
    return Semantics(
      container: true,
      label: '$name, $value, $text',
      excludeSemantics: true,
      child: Container(
        key: Key('meter-${kind.name}'),
        margin: const EdgeInsets.only(bottom: AppTokens.s3),
        padding: const EdgeInsets.all(AppTokens.s3),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(name, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
            Text(value, key: Key('meter-${kind.name}-value'), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
          ]),
          const SizedBox(height: AppTokens.s2),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.rPill),
            child: Container(
              height: AppTokens.s2,
              color: t.surface3,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(widthFactor: fraction, child: Container(color: fg)),
            ),
          ),
          const SizedBox(height: AppTokens.s2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm(icon, color: fg), const SizedBox(width: AppTokens.s1), Flexible(child: Text(text, style: ts(fg, AppTokens.tXs, w: FontWeight.w700)))]),
          ),
        ]),
      ),
    );
  }
}
