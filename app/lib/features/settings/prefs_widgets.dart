import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart' show ts;

/// Một lựa chọn trong nhóm chọn một (có dấu chọn). [locked] hiện mờ, kèm ghi chú, không chạm được.
class PrefOption extends StatelessWidget {
  const PrefOption({super.key, required this.title, this.hint, required this.selected, required this.onTap, this.locked = false});
  final String title;
  final String? hint;
  final bool selected, locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      enabled: !locked,
      label: hint == null ? title : '$title. $hint',
      excludeSemantics: true, onTap: locked ? null : onTap,
      child: InkWell(
        onTap: locked ? null : onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
          color: selected ? t.primarySoft : t.surface,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: ts(locked ? t.ink3 : t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
                    if (hint != null) Text(hint!, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
                  ],
                ),
              ),
              if (selected) AppIcon('check', color: t.primary) else if (locked) AppIcon('lock', color: t.ink3),
            ],
          ),
        ),
      ),
    );
  }
}
