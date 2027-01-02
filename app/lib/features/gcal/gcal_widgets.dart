import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart' show ts;
import 'gcal_strings.dart';

/// Huy hiệu "G": đánh dấu sự kiện/tài khoản đến từ Google.
class GBadge extends StatelessWidget {
  const GBadge({super.key, this.size = AppTokens.touch});
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: context.gs.gBadge,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: t.infoSoft, shape: BoxShape.circle),
        child: Center(
          // Huy hiệu là hình (nhãn đọc ở Semantics), khung cố định nên chữ không phóng theo cỡ chữ.
          child: Text('G', textScaler: TextScaler.noScaling, style: ts(t.info, size * 0.45, w: FontWeight.w800)),
        ),
      ),
    );
  }
}

/// Thẻ nền surface có viền, dùng cho nhóm nội dung.
class GcalCard extends StatelessWidget {
  const GcalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTokens.s4),
    this.tint,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: tint ?? t.surface,
        borderRadius: BorderRadius.circular(AppTokens.rLg),
        border: Border.all(color: t.line),
      ),
      child: child,
    );
  }
}

class GcalHead extends StatelessWidget {
  const GcalHead(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(top: AppTokens.s6, bottom: AppTokens.s2),
      child: Semantics(
        header: true,
        child: Text(text, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
      ),
    );
  }
}

/// Hàng "tiêu đề + mô tả" có dấu tích hoặc số.
class GcalPoint extends StatelessWidget {
  const GcalPoint({
    super.key,
    required this.title,
    this.text,
    this.icon = 'check',
    this.leadingText,
  });
  final String title;
  final String? text, icon, leadingText;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppTokens.s6 + AppTokens.s2,
            height: AppTokens.s6 + AppTokens.s2,
            decoration: BoxDecoration(
              color: t.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: leadingText != null
                  ? Text(
                      leadingText!,
                      style: ts(t.primary, AppTokens.tSm, w: FontWeight.w800),
                    )
                  : AppIcon.sm(icon ?? 'check', color: t.primary),
            ),
          ),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3),
                ),
                if (text != null)
                  Text(text!, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Hàng công tắc có khóa kiểm thử `<id>-switch`.
class GcalSwitchRow extends StatelessWidget {
  const GcalSwitchRow({
    super.key,
    required this.id,
    required this.title,
    this.hint,
    required this.value,
    required this.onChanged,
    this.leading,
  });
  final String id, title;
  final String? hint;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      container: true,
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppTokens.s3),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: ts(
                        t.ink,
                        AppTokens.tBody,
                        w: FontWeight.w700,
                        h: 1.3,
                      ),
                    ),
                    if (hint != null)
                      Text(hint!, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
                  ],
                ),
              ),
              Switch(
                key: Key('$id-switch'),
                value: value,
                onChanged: onChanged,
                activeTrackColor: t.primary,
                activeThumbColor: t.primaryInk,
                inactiveTrackColor: t.surface3,
                inactiveThumbColor: t.ink3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
