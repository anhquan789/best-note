import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/app_lock_providers.dart';
import '../../data/security/app_lock.dart';
import 'settings_more_widgets.dart';
import 'settings_security_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-SECURITY — một chỗ xem tình trạng bảo vệ: khóa ứng dụng (bật/tắt ở màn Khóa ứng dụng), thời gian khóa lại, thiết bị đã đăng nhập.
/// "Đăng nhập trên máy mới" luôn bật và không tắt được.
/// Chưa làm: "Ẩn nội dung khi chuyển app" (công tắc riêng) và nhật ký thay đổi — chờ Q43.
class SecurityPage extends ConsumerWidget {
  const SecurityPage({super.key});

  Widget _navRow(
    BuildContext context, {
    required Key key,
    required String icon,
    required String title,
    required String sub,
    required String route,
  }) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: '$title. $sub',
      excludeSemantics: true,
      child: InkWell(
        key: key,
        onTap: () => context.push(route),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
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
                      style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700),
                    ),
                    Text(sub, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
                  ],
                ),
              ),
              AppIcon.sm('chevron_r', color: t.ink3),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final s = ref.watch(appLockProvider);
    final n = ref.read(appLockProvider.notifier);
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(
        title: SecurityStrings.securityTitle,
        children: [
          if (!s.available)
            const Padding(
              padding: EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(
                key: Key('security-unavailable'),
                tone: NoteTone.warn,
                icon: 'lock',
                text: SecurityStrings.lockUnavailable,
              ),
            ),
          Container(
            key: Key(s.enabled ? 'security-hero-on' : 'security-hero-off'),
            width: double.infinity,
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(
              color: s.enabled ? t.successSoft : t.warnSoft,
              borderRadius: BorderRadius.circular(AppTokens.rLg),
            ),
            child: Row(
              children: [
                AppIcon('lock', color: s.enabled ? t.success : t.warn),
                const SizedBox(width: AppTokens.s3),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.enabled
                              ? SecurityStrings.heroOnTitle
                              : SecurityStrings.heroOffTitle,
                          style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800),
                        ),
                        Text(
                          s.enabled
                              ? SecurityStrings.heroOnText
                              : SecurityStrings.heroOffText,
                          style: ts(t.ink2, AppTokens.tSm, h: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SmHead(SecurityStrings.lockHead),
          SmCard(
            children: [
              _navRow(
                context,
                key: const Key('security-lock-row'),
                icon: 'lock',
                title: SecurityStrings.lockRow,
                sub: s.enabled
                    ? SecurityStrings.lockRowOn
                    : SecurityStrings.lockRowOff,
                route: '/settings/applock',
              ),
            ],
          ),
          if (s.enabled) ...[
            const SmHead(SecurityStrings.lockWhen),
            Wrap(
              spacing: AppTokens.s2,
              runSpacing: AppTokens.s2,
              children: [
                for (final o in LockTimeout.values)
                  SmChoice(
                    key: Key('security-timeout-${o.name}'),
                    label: o.label,
                    selected: s.timeout == o,
                    onTap: () => n.setTimeout(o),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppTokens.s3),
          const NoteBox(
            key: Key('security-limits'),
            tone: NoteTone.warn,
            icon: 'info',
            text: SecurityStrings.limits,
          ),
          const SmHead(SecurityStrings.accountHead),
          SmCard(
            children: [
              _navRow(
                context,
                key: const Key('security-devices'),
                icon: 'user',
                title: SecurityStrings.devicesRow,
                sub: SecurityStrings.devicesRowSub,
                route: '/settings/devices',
              ),
              Container(
                key: const Key('security-newdevice'),
                padding: const EdgeInsets.all(AppTokens.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            SecurityStrings.newDeviceTitle,
                            style: ts(
                              t.ink,
                              AppTokens.tBody,
                              w: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          SecurityStrings.newDeviceBadge,
                          style: ts(
                            t.success,
                            AppTokens.tSm,
                            w: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.s1),
                    Text(
                      SecurityStrings.newDeviceText,
                      style: ts(t.ink2, AppTokens.tSm, h: 1.45),
                    ),
                    const SizedBox(height: AppTokens.s1),
                    Text(
                      SecurityStrings.newDeviceFixed,
                      style: ts(t.ink3, AppTokens.tXs, h: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
