import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-APPEARANCE — ba thẻ xem trước Sáng / Tối / Theo hệ thống; chạm là áp dụng ngay.
/// TODO(prefs): lưu bền lựa chọn (hiện chỉ giữ trong phiên).
class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final mode = ref.watch(themeModeProvider);
    final offline = ref.watch(offlineProvider);
    final platformDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;

    Widget card(ThemeMode m, String label, String icon, Brightness? preview) {
      final on = mode == m;
      final pb = preview ?? (platformDark ? Brightness.dark : Brightness.light);
      final pt = buildTheme(pb).extension<AppTokens>()!;
      return Semantics(
        button: true,
        selected: on,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ref.read(themeModeProvider.notifier).set(m),
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: on ? t.primary : t.line, width: on ? 2 : 1.5)),
            child: Row(children: [
              Container(
                width: 72,
                height: 56,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: pt.bg, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: pt.line)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(height: 6, width: 40, decoration: BoxDecoration(color: pt.ink, borderRadius: BorderRadius.circular(3))),
                  const SizedBox(height: 4),
                  Container(height: 6, width: 28, decoration: BoxDecoration(color: pt.primary, borderRadius: BorderRadius.circular(3))),
                ]),
              ),
              const SizedBox(width: 12),
              AppIcon(icon, color: t.ink2),
              const SizedBox(width: 8),
              Expanded(child: Text(label, style: ts(t.ink, 16, w: FontWeight.w700))),
              if (on) AppIcon('check', color: t.primary),
            ]),
          ),
        ),
      );
    }

    return SettingsSubpage(title: SettingsStrings.appearanceTitle, children: [
      if (offline) const Padding(padding: EdgeInsets.only(bottom: 12), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: SettingsStrings.appearanceOffline)),
      Text(SettingsStrings.appearanceLead, style: ts(t.ink2, 14, h: 1.45)),
      const SizedBox(height: 16),
      card(ThemeMode.light, SettingsStrings.themeLight, 'sun', Brightness.light),
      const SizedBox(height: 12),
      card(ThemeMode.dark, SettingsStrings.themeDark, 'moon', Brightness.dark),
      const SizedBox(height: 12),
      card(ThemeMode.system, SettingsStrings.themeSystem, 'settings', null),
      const SizedBox(height: 24),
      Semantics(header: true, child: Text(SettingsStrings.statusTitle, style: ts(t.ink3, 12, w: FontWeight.w800))),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _Status(SettingsStrings.statusSynced, 'check', t.success, t.successSoft),
        _Status(SettingsStrings.statusOffline, 'cloud_off', t.warn, t.warnSoft),
        _Status(SettingsStrings.statusError, 'info', t.danger, t.dangerSoft),
        _Status(SettingsStrings.statusSyncing, 'cloud_sync', t.primary, t.primarySoft),
      ]),
      const SizedBox(height: 12),
      Text(SettingsStrings.statusNote, style: ts(t.ink3, 12, h: 1.45)),
    ]);
  }
}

class _Status extends StatelessWidget {
  const _Status(this.label, this.icon, this.fg, this.bg);
  final String label, icon;
  final Color fg, bg;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm(icon, color: fg), const SizedBox(width: 6), Text(label, style: ts(fg, 14, w: FontWeight.w700))]),
      );
}
