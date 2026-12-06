import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/app_lock_providers.dart';
import '../../data/security/app_lock.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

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

    Future<void> toggle() async {
      final ok = s.enabled ? await n.disable() : await n.enable();
      if (!ok) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text(SettingsStrings.lockAuthFailed)));
      }
    }

    final canToggle = s.available;
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: SettingsStrings.lockTitle, children: [
        if (!s.available) const Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('applock-unavailable'), tone: NoteTone.warn, icon: 'lock', text: SettingsStrings.lockUnavailable)),
        Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Semantics(
            container: true,
            toggled: s.enabled,
            enabled: canToggle,
            label: SettingsStrings.lockSwitch,
            hint: SettingsStrings.lockSwitchSub,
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
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(SettingsStrings.lockSwitch, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)), Text(SettingsStrings.lockSwitchSub, style: ts(t.ink3, AppTokens.tSm, h: 1.4))])),
                    const SizedBox(width: AppTokens.s3),
                    Switch(key: const Key('applock-switch'), value: s.enabled, onChanged: canToggle ? (_) => toggle() : null, activeTrackColor: t.primary, activeThumbColor: t.primaryInk, inactiveTrackColor: t.surface3, inactiveThumbColor: t.ink3),
                  ]),
                ),
              ),
            ),
          ),
        ),
        if (s.enabled) ...[
          Padding(padding: const EdgeInsets.only(top: AppTokens.s6, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(SettingsStrings.lockWhen, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)))),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final o in LockTimeout.values)
              Semantics(
                button: true,
                selected: s.timeout == o,
                label: o.label,
                excludeSemantics: true,
                child: GestureDetector(
                  key: Key('applock-timeout-${o.name}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => n.setTimeout(o),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                    decoration: BoxDecoration(color: s.timeout == o ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                    child: Center(widthFactor: 1, child: Text(o.label, style: ts(s.timeout == o ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700))),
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
            Row(children: [AppIcon.sm('info', color: t.warn), const SizedBox(width: AppTokens.s2), Expanded(child: Text(SettingsStrings.lockLimitsTitle, style: ts(t.warn, AppTokens.tBody, w: FontWeight.w800)))]),
            const SizedBox(height: AppTokens.s2),
            for (final l in SettingsStrings.lockLimits)
              Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text('• $l', style: ts(t.ink2, AppTokens.tSm, h: 1.45))),
          ]),
        ),
      ]),
    );
  }
}
