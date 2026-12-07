import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/personalize_prefs.dart';
import '../../data/settings/setting_scopes.dart';
import 'settings_more2_strings.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-PERSONALIZE (Gói WP-15, lát 5): studio giao diện. Chỉ chọn trong những gì token có sẵn (8 màu của app, các mức cố định) — không nhận màu tùy ý.
/// Lát này lưu và xem trước sống; áp dụng cho cả app ở bước sau.
class StudioPage extends ConsumerStatefulWidget {
  const StudioPage({super.key});

  @override
  ConsumerState<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends ConsumerState<StudioPage> {
  ScopedValues? _undo;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = ref.watch(personalizeProvider);
    final values = ref.watch(scopedSettingsProvider);
    final offline = ref.watch(offlineProvider);
    final n = ref.read(scopedSettingsProvider.notifier);
    final cur = currentPreset(values);
    final swatches = t.eventColors;
    final accent = p.accent == null ? t.primary : swatches[p.accent!];
    final df = densityFactor(p.density), rf = radiusFactor(p.radius);

    void withUndo(VoidCallback change) {
      _undo = ref.read(scopedSettingsProvider);
      change();
      setState(() {});
    }

    Widget choices<T>(String head, String keyPrefix, List<T> all, T current, String Function(T) label, String Function(T) id, void Function(T) set) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SmHead(head),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final v in all) SmChoice(key: Key('$keyPrefix-${id(v)}'), label: label(v), selected: v == current, onTap: () => withUndo(() => set(v))),
          ]),
        ]);

    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: More2Strings.studioTitle,
        children: [
          Text(More2Strings.studioProposal, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          if (offline) const Padding(padding: EdgeInsets.only(top: AppTokens.s3), child: NoteBox(key: Key('studio-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: More2Strings.studioOffline)),
          const SmHead(More2Strings.studioPreview),
          Container(
            key: const Key('studio-preview'),
            width: double.infinity,
            padding: EdgeInsets.all(AppTokens.s4 * df),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd * rf), border: Border.all(color: t.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: AppTokens.s1, height: AppTokens.s8, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(AppTokens.rGrab))),
                SizedBox(width: AppTokens.s3 * df),
                Expanded(child: Text(More2Strings.studioPreviewTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800))),
              ]),
              SizedBox(height: AppTokens.s2 * df),
              Text(More2Strings.studioPreviewText, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
              SizedBox(height: AppTokens.s3 * df),
              SizedBox(
                width: double.infinity,
                child: Align(
                alignment: p.leftHand ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  key: const Key('studio-fab'),
                  width: p.touch.toDouble(),
                  height: p.touch.toDouble(),
                  decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(AppTokens.rLg * rf)),
                  child: Center(child: AppIcon('plus', color: t.onColor)),
                ),
              )),
            ]),
          ),
          const SizedBox(height: AppTokens.s2),
          Text(More2Strings.studioApplyNote, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SmHead(More2Strings.studioPresets),
          Text(More2Strings.studioPresetsHint, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final pr in themePresets) SmChoice(key: Key('studio-preset-${pr.id}'), label: More2Strings.presetName(pr.id), selected: cur?.id == pr.id, onTap: () => withUndo(() => n.applyPresetTheme(pr))),
          ]),
          const SmHead(More2Strings.studioAccent),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            SmChoice(key: const Key('studio-accent-default'), label: More2Strings.studioAccentDefault, selected: p.accent == null, onTap: () => withUndo(() => n.set(defLookAccent, -1))),
            for (var i = 0; i < swatches.length; i++)
              Semantics(
                button: true,
                selected: p.accent == i,
                label: More2Strings.accentName(i),
                excludeSemantics: true,
                child: InkWell(
                  key: Key('studio-accent-$i'),
                  borderRadius: BorderRadius.circular(AppTokens.rPill),
                  onTap: () => withUndo(() => n.set(defLookAccent, i)),
                  child: Container(
                    width: AppTokens.touchMin,
                    height: AppTokens.touchMin,
                    alignment: Alignment.center,
                    child: Container(
                      width: AppTokens.s8,
                      height: AppTokens.s8,
                      decoration: BoxDecoration(color: swatches[i], shape: BoxShape.circle, border: Border.all(color: p.accent == i ? t.ink : t.line, width: p.accent == i ? AppTokens.strokeStrong : AppTokens.stroke)),
                      child: p.accent == i ? AppIcon('check', size: AppTokens.s4, color: t.onColor) : null,
                    ),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: AppTokens.s2),
          Text(More2Strings.studioAccentNote, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          choices<Density>(More2Strings.studioDensity, 'studio-density', Density.values, p.density, More2Strings.density, (d) => d.name, (d) => n.set(defLookDensity, d.name)),
          choices<Corners>(More2Strings.studioRadius, 'studio-radius', Corners.values, p.radius, More2Strings.corners, (d) => d.name, (d) => n.set(defLookRadius, d.name)),
          choices<int>(More2Strings.studioTouch, 'studio-touch', touchChoices, p.touch, More2Strings.dp, (d) => '$d', (d) => n.set(defLookTouch, d)),
          const SmHead(More2Strings.studioHand),
          SmCard(children: [
            SmSwitchRow(id: 'studio-hand', title: More2Strings.studioLeftHand, hint: More2Strings.studioLeftHandHint, value: p.leftHand, onChanged: (v) => withUndo(() => n.set(defLookHand, v ? 'L' : 'R'))),
          ]),
          const SizedBox(height: AppTokens.s3),
          Text(More2Strings.studioScope, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s5),
          PillButton(key: const Key('studio-reset'), label: More2Strings.studioReset, kind: BtnKind.outline, onTap: () => withUndo(n.resetStudio)),
          if (_undo != null) ...[
            const SizedBox(height: AppTokens.s2),
            PillButton(key: const Key('studio-undo'), label: More2Strings.undo, kind: BtnKind.tonal, onTap: () {
              n.restore(_undo!);
              setState(() => _undo = null);
            }),
          ],
        ],
      ),
    );
  }
}
