import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/providers/sync_settings_providers.dart';
import '../../data/settings/gesture_prefs.dart';
import 'settings_more2_strings.dart';
import 'subpage_scaffold.dart';

class _Tile {
  const _Tile(this.id, this.icon, this.label, this.on, this.status, this.changed, this.toggle, this.route);
  final String id, icon, label, status, route;
  final bool on, changed;
  final VoidCallback toggle;
}

const _bigText = 130;

/// SCR-SET-QUICK (Gói WP-15, lát 5): bảng cài đặt nhanh cho máy này — chạm bật/tắt, nhấn giữ mở trang chi tiết, chấm màu khi khác mặc định.
class QuickSettingsPage extends ConsumerWidget {
  const QuickSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final theme = ref.watch(themeModeProvider);
    final text = ref.watch(textScaleProvider);
    final low = ref.watch(syncSettingsProvider).lowData;
    final haptics = ref.watch(gesturePrefsProvider).haptics;
    final n = ref.read(scopedSettingsProvider.notifier);
    String st(bool v) => v ? More2Strings.on : More2Strings.off;
    final big = (text ?? 0) >= _bigText;
    final tiles = <_Tile>[
      _Tile('theme', 'sparkle', More2Strings.quickTheme, theme == ThemeMode.dark, st(theme == ThemeMode.dark), theme != ThemeMode.system, () => ref.read(themeModeProvider.notifier).set(theme == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark), '/settings/appearance'),
      _Tile('lowdata', 'cloud_sync', More2Strings.quickLowData, low, st(low), low, () => ref.read(syncSettingsProvider.notifier).setLowData(!low), '/settings/sync'),
      _Tile('bigtext', 'info', More2Strings.quickBigText, big, big ? More2Strings.quickBigTextOn : More2Strings.quickBigTextOff, text != null, () => big ? ref.read(textScaleProvider.notifier).useSystem() : ref.read(textScaleProvider.notifier).set(_bigText), '/settings/text'),
      _Tile('haptics', 'bell', More2Strings.quickHaptics, haptics, st(haptics), !haptics, () => n.set(defHaptics, !haptics), '/settings/gestures'),
    ];
    final anyChanged = tiles.any((x) => x.changed);

    Widget tile(_Tile x) => Semantics(
          button: true,
          toggled: x.on,
          label: '${x.label}, ${x.status}${x.changed ? ', ${More2Strings.quickChanged}' : ''}',
          hint: More2Strings.quickDetail,
          excludeSemantics: true,
          child: InkWell(
            key: Key('quick-${x.id}'),
            borderRadius: BorderRadius.circular(AppTokens.rLg),
            onTap: () {
              HapticFeedback.selectionClick();
              x.toggle();
            },
            onLongPress: () => context.push(x.route),
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touchLg * 2),
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(color: x.on ? t.primarySoft : t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: x.on ? t.primary : t.line)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  AppIcon(x.icon, color: x.on ? t.primary : t.ink2),
                  const Spacer(),
                  if (x.changed) Container(key: Key('quick-changed-${x.id}'), width: AppTokens.s2, height: AppTokens.s2, decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle)),
                ]),
                const SizedBox(height: AppTokens.s2),
                Text(x.label, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800, h: 1.25)),
                Text(x.status, style: ts(x.on ? t.primary : t.ink3, AppTokens.tSm, h: 1.3)),
              ]),
            ),
          ),
        );

    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: More2Strings.quickTitle,
        children: [
          Text(More2Strings.quickLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          const SizedBox(height: AppTokens.s2),
          Text(More2Strings.quickProposal, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s4),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - AppTokens.s3) / 2;
              return Wrap(spacing: AppTokens.s3, runSpacing: AppTokens.s3, children: [for (final x in tiles) SizedBox(width: w, child: tile(x))]);
            },
          ),
          const SizedBox(height: AppTokens.s6),
          PillButton(
            key: const Key('quick-reset'),
            label: More2Strings.quickReset,
            kind: BtnKind.outline,
            onTap: anyChanged
                ? () {
                    ref.read(themeModeProvider.notifier).set(ThemeMode.system);
                    ref.read(textScaleProvider.notifier).useSystem();
                    ref.read(syncSettingsProvider.notifier).setLowData(false);
                    n.reset(defHaptics);
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
