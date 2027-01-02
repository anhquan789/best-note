import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/app_lock_providers.dart';
import '../../data/security/app_lock.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';

/// SCR-SET-APPLOCK — bật/tắt khóa ứng dụng bằng xác thực của hệ điều hành (sinh trắc học hoặc mật mã thiết bị) và chọn thời gian chờ.
/// Khác prototype: prototype dùng mã 6 số riêng của app; bản này dùng `AppLockService` (local_auth) theo TASKS-TDD E5, nên không có bước tạo/đổi mã.
class AppLockPage extends ConsumerWidget {
  const AppLockPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final s = ref.watch(appLockProvider);
    final n = ref.read(appLockProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);

    final authFailed = context.l10n.settingsLockAuthFailed;
    Future<void> toggle() async {
      final ok = s.enabled ? await n.disable() : await n.enable();
      if (!ok) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(authFailed)));
      }
    }

    final canToggle = s.available;
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: context.l10n.settingsLockTitle, children: [
        if (!s.available) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('applock-unavailable'), tone: NoteTone.warn, icon: 'lock', text: context.l10n.settingsLockUnavailable)),
        Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Semantics(
            container: true,
            toggled: s.enabled,
            enabled: canToggle,
            label: context.l10n.settingsLockSwitch,
            hint: context.l10n.settingsLockSwitchSub,
            excludeSemantics: true,
            onTap: canToggle ? toggle : null,
            child: GestureDetector(
              key: const Key('applock-row'),
              behavior: HitTestBehavior.opaque,
              onTap: canToggle ? toggle : null,
              child: Opacity(
                opacity: canToggle ? 1 : .5,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 64),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
                  child: Row(children: [
                    AppIcon('lock', color: t.ink2),
                    const SizedBox(width: AppTokens.s3),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(context.l10n.settingsLockSwitch, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)), Text(context.l10n.settingsLockSwitchSub, style: ts(t.ink3, AppTokens.tSm, h: 1.4))])),
                    const SizedBox(width: AppTokens.s3),
                    Switch(key: const Key('applock-switch'), value: s.enabled, onChanged: canToggle ? (_) => toggle() : null, activeTrackColor: t.primary, activeThumbColor: t.primaryInk, inactiveTrackColor: t.surface3, inactiveThumbColor: t.ink3),
                  ]),
                ),
              ),
            ),
          ),
        ),
        if (s.enabled) ...[
          Padding(padding: const EdgeInsets.only(top: AppTokens.s6, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(context.l10n.settingsLockWhen, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)))),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final o in LockTimeout.values)
              Semantics(
                button: true,
                selected: s.timeout == o,
                label: context.l10n.settingsLockTimeoutName(o),
                excludeSemantics: true, onTap: () => n.setTimeout(o),
                child: GestureDetector(
                  key: Key('applock-timeout-${o.name}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => n.setTimeout(o),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                    decoration: BoxDecoration(color: s.timeout == o ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                    child: Center(widthFactor: 1, child: Text(context.l10n.settingsLockTimeoutName(o), style: ts(s.timeout == o ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700))),
                  ),
                ),
              ),
          ]),
        ],
        const SizedBox(height: AppTokens.s6),
        Container(
          key: const Key('applock-limits'),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [AppIcon.sm('info', color: t.warn), const SizedBox(width: AppTokens.s2), Expanded(child: Text(context.l10n.settingsLockLimitsTitle, style: ts(t.warn, AppTokens.tBody, w: FontWeight.w800)))]),
            const SizedBox(height: AppTokens.s2),
            for (final l in context.l10n.settingsLockLimits)
              Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text('• $l', style: ts(t.ink2, AppTokens.tSm, h: 1.45))),
          ]),
        ),
      ]),
    );
  }
}
