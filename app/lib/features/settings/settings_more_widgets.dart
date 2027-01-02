import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart' show ts;

class SmCard extends StatelessWidget {
  const SmCard({
    super.key,
    required this.children,
    this.padding = EdgeInsets.zero,
  });
  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(AppTokens.rLg),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0 && padding == EdgeInsets.zero)
              Divider(height: 1, color: t.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

class SmHead extends StatelessWidget {
  const SmHead(this.text, {super.key});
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

class SmSwitchRow extends StatelessWidget {
  const SmSwitchRow({
    super.key,
    required this.id,
    required this.title,
    this.hint,
    required this.value,
    required this.onChanged,
  });
  final String id, title;
  final String? hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Gộp hàng và công tắc thành MỘT nút cho trình đọc màn hình (nhãn + bật/tắt), thay vì hai nút trùng nhau.
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.s4,
            vertical: AppTokens.s2,
          ),
          child: Row(
            children: [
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

/// Lựa chọn một trong nhiều dạng viên thuốc.
class SmChoice extends StatelessWidget {
  const SmChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppTokens.touch,
            minWidth: AppTokens.touchLg,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.s4,
            vertical: AppTokens.s3,
          ),
          decoration: BoxDecoration(
            color: selected ? t.primarySoft : t.surface2,
            borderRadius: BorderRadius.circular(AppTokens.rLg),
            border: Border.all(color: selected ? t.primary : t.line),
          ),
          child: Text(
            label,
            style: ts(
              selected ? t.primary : t.ink2,
              AppTokens.tBody,
              w: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
