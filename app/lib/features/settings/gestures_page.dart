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
import 'settings_prefs_strings.dart';
import 'subpage_scaffold.dart';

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
              PrefOption(key: Key('$keyPrefix-${a.name}'), title: PrefsStrings.swipe(a), hint: swipeAllowed(a, role) ? null : PrefsStrings.gestLocked, selected: current == a, locked: !swipeAllowed(a, role), onTap: () => set(a)),
          ]),
        ]);

    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: PrefsStrings.gestTitle,
        children: [
          Text(PrefsStrings.gestLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          if (lockedAny)
            const Padding(
              padding: EdgeInsets.only(top: AppTokens.s3),
              child: KeyedSubtree(key: Key('gest-viewer-note'), child: NoteBox(tone: NoteTone.info, icon: 'lock', text: PrefsStrings.gestViewerNote)),
            ),
          swipeGroup(PrefsStrings.gestSwipeLeft, 'gest-l', g.swipeLeft, (a) => n.swipe(left: a)),
          swipeGroup(PrefsStrings.gestSwipeRight, 'gest-r', g.swipeRight, (a) => n.swipe(right: a)),
          const SizedBox(height: AppTokens.s2),
          Text(PrefsStrings.gestUndo, key: const Key('gest-undo'), style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SmHead(PrefsStrings.gestLong),
          SmCard(children: [
            for (final a in LongPressAction.values) PrefOption(key: Key('gest-long-${a.name}'), title: PrefsStrings.longPress(a), selected: g.longPress == a, onTap: () => n.set(defGestLong, a.name)),
          ]),
          const SmHead(PrefsStrings.gestFab),
          SmCard(children: [
            for (final a in FabAction.values) PrefOption(key: Key('gest-fab-${a.name}'), title: PrefsStrings.fab(a), selected: g.fab == a, onTap: () => n.set(defGestFab, a.name)),
          ]),
          const SmHead(PrefsStrings.gestFeedbackHead),
          SmCard(children: [
            SmSwitchRow(id: 'gest-haptics', title: PrefsStrings.gestHaptics, hint: PrefsStrings.gestHapticsHint, value: g.haptics, onChanged: (v) => n.set(defHaptics, v)),
            SmSwitchRow(id: 'gest-sounds', title: PrefsStrings.gestSounds, hint: PrefsStrings.gestSoundsHint, value: g.sounds, onChanged: (v) => n.set(defSounds, v)),
          ]),
          if (g.haptics)
            Padding(
              padding: const EdgeInsets.only(top: AppTokens.s3),
              child: PillButton(key: const Key('gest-haptics-try'), label: PrefsStrings.gestHapticsTry, kind: BtnKind.tonal, onTap: () => HapticFeedback.lightImpact()),
            ),
          const SizedBox(height: AppTokens.s6),
          PillButton(key: const Key('gest-reset'), label: PrefsStrings.gestReset, kind: BtnKind.outline, onTap: n.resetGestures),
        ],
      ),
    );
  }
}
