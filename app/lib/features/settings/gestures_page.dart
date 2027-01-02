import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/gesture_prefs.dart';
import 'prefs_widgets.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';

/// SCR-SET-GESTURES (Gói WP-15, lát 4): cử chỉ vuốt/nhấn giữ/nút + và phản hồi rung, âm thanh. Chỉ lưu trên máy này.
/// Cử chỉ chỉ là tùy chọn trợ giúp; Xóa luôn có Hoàn tác. Hai bên vuốt không bao giờ trùng nhau.
class GesturesPage extends ConsumerWidget {
  const GesturesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final g = ref.watch(gesturePrefsProvider);
    final role = ref.watch(currentRoleProvider);
    final n = ref.read(scopedSettingsProvider.notifier);
    final lockedAny = !swipeAllowed(SwipeAction.trash, role);

    Widget swipeGroup(String head, String keyPrefix, SwipeAction current, void Function(SwipeAction) set) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SmHead(head),
          SmCard(children: [
            for (final a in SwipeAction.values)
              PrefOption(key: Key('$keyPrefix-${a.name}'), title: context.l10n.settingsPrefsSwipeName(a), hint: swipeAllowed(a, role) ? null : context.l10n.settingsPrefsGestLocked, selected: current == a, locked: !swipeAllowed(a, role), onTap: () => set(a)),
          ]),
        ]);

    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: context.l10n.settingsPrefsGestTitle,
        children: [
          Text(context.l10n.settingsPrefsGestLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          if (lockedAny)
            Padding(
              padding: EdgeInsets.only(top: AppTokens.s3),
              child: KeyedSubtree(key: Key('gest-viewer-note'), child: NoteBox(tone: NoteTone.info, icon: 'lock', text: context.l10n.settingsPrefsGestViewerNote)),
            ),
          swipeGroup(context.l10n.settingsPrefsGestSwipeLeft, 'gest-l', g.swipeLeft, (a) => n.swipe(left: a)),
          swipeGroup(context.l10n.settingsPrefsGestSwipeRight, 'gest-r', g.swipeRight, (a) => n.swipe(right: a)),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.settingsPrefsGestUndo, key: const Key('gest-undo'), style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          SmHead(context.l10n.settingsPrefsGestLong),
          SmCard(children: [
            for (final a in LongPressAction.values) PrefOption(key: Key('gest-long-${a.name}'), title: context.l10n.settingsPrefsLongPressName(a), selected: g.longPress == a, onTap: () => n.set(defGestLong, a.name)),
          ]),
          SmHead(context.l10n.settingsPrefsGestFab),
          SmCard(children: [
            for (final a in FabAction.values) PrefOption(key: Key('gest-fab-${a.name}'), title: context.l10n.settingsPrefsFabName(a), selected: g.fab == a, onTap: () => n.set(defGestFab, a.name)),
          ]),
          SmHead(context.l10n.settingsPrefsGestFeedbackHead),
          SmCard(children: [
            SmSwitchRow(id: 'gest-haptics', title: context.l10n.settingsPrefsGestHaptics, hint: context.l10n.settingsPrefsGestHapticsHint, value: g.haptics, onChanged: (v) => n.set(defHaptics, v)),
            SmSwitchRow(id: 'gest-sounds', title: context.l10n.settingsPrefsGestSounds, hint: context.l10n.settingsPrefsGestSoundsHint, value: g.sounds, onChanged: (v) => n.set(defSounds, v)),
          ]),
          if (g.haptics)
            Padding(
              padding: const EdgeInsets.only(top: AppTokens.s3),
              child: PillButton(key: const Key('gest-haptics-try'), label: context.l10n.settingsPrefsGestHapticsTry, kind: BtnKind.tonal, onTap: () => HapticFeedback.lightImpact()),
            ),
          const SizedBox(height: AppTokens.s6),
          PillButton(key: const Key('gest-reset'), label: context.l10n.settingsPrefsGestReset, kind: BtnKind.outline, onTap: n.resetGestures),
        ],
      ),
    );
  }
}
