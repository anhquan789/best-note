import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart' show ts;

class PrivacyCard extends StatelessWidget {
  const PrivacyCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(AppTokens.rLg),
        border: Border.all(color: t.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, color: t.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

class PrivacyHead extends StatelessWidget {
  const PrivacyHead(this.text, {super.key});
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

/// Hàng bấm được: icon, tiêu đề, mô tả, mũi tên.
class PrivacyRow extends StatelessWidget {
  const PrivacyRow({
    super.key,
    required this.icon,
    required this.title,
    this.sub,
    required this.onTap,
  });
  final String icon, title;
  final String? sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: sub == null ? title : '$title. $sub',
      excludeSemantics: true, onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.s4,
            vertical: AppTokens.s3,
          ),
          child: Row(
            children: [
              AppIcon(icon, color: t.ink2),
              const SizedBox(width: AppTokens.s3),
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
                    if (sub != null)
                      Text(sub!, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
                  ],
                ),
              ),
              AppIcon('chevron_r', color: t.ink3),
            ],
          ),
        ),
      ),
    );
  }
}

/// Danh sách dấu đầu dòng có icon (check/x).
class PrivacyBullets extends StatelessWidget {
  const PrivacyBullets({
    super.key,
    required this.items,
    required this.icon,
    required this.color,
  });
  final List<String> items;
  final String icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.all(AppTokens.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final s in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppIcon.sm(icon, color: color),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(
                    child: Text(s, style: ts(t.ink, AppTokens.tBody, h: 1.4)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
