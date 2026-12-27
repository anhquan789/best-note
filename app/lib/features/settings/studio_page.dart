import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/personalize_prefs.dart';
import '../../data/settings/setting_scopes.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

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
        title: context.l10n.settingsM2StudioTitle,
        children: [
          if (offline) Padding(padding: EdgeInsets.only(top: AppTokens.s3), child: NoteBox(key: Key('studio-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.settingsM2StudioOffline))),
          SmHead(context.l10n.settingsM2StudioPreview),
          Container(
            key: const Key('studio-preview'),
            width: double.infinity,
            padding: EdgeInsets.all(AppTokens.s4 * df),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd * rf), border: Border.all(color: t.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: AppTokens.s1, height: AppTokens.s8, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(AppTokens.rGrab))),
                SizedBox(width: AppTokens.s3 * df),
                Expanded(child: Text(context.l10n.settingsM2StudioPreviewTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800))),
              ]),
              SizedBox(height: AppTokens.s2 * df),
              Text(context.l10n.settingsM2StudioPreviewText, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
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
          Text(context.l10n.settingsM2StudioApplyNote, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          SmHead(context.l10n.settingsM2StudioPresets),
          Text(context.l10n.settingsM2StudioPresetsHint, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final pr in themePresets) SmChoice(key: Key('studio-preset-${pr.id}'), label: context.l10n.settingsPresetName(pr.id), selected: cur?.id == pr.id, onTap: () => withUndo(() => n.applyPresetTheme(pr))),
          ]),
          SmHead(context.l10n.settingsM2StudioAccent),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            SmChoice(key: const Key('studio-accent-default'), label: context.l10n.settingsM2StudioAccentDefault, selected: p.accent == null, onTap: () => withUndo(() => n.set(defLookAccent, -1))),
            for (var i = 0; i < swatches.length; i++)
              Semantics(
                button: true,
                selected: p.accent == i,
                label: context.l10n.settingsM2AccentName(i),
                excludeSemantics: true, onTap: () => withUndo(() => n.set(defLookAccent, i)),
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
          Text(context.l10n.settingsM2StudioAccentNote, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          choices<Density>(context.l10n.settingsM2StudioDensity, 'studio-density', Density.values, p.density, context.l10n.settingsDensityName, (d) => d.name, (d) => n.set(defLookDensity, d.name)),
          choices<Corners>(context.l10n.settingsM2StudioRadius, 'studio-radius', Corners.values, p.radius, context.l10n.settingsCornersName, (d) => d.name, (d) => n.set(defLookRadius, d.name)),
          choices<int>(context.l10n.settingsM2StudioTouch, 'studio-touch', touchChoices, p.touch, settingsDp, (d) => '$d', (d) => n.set(defLookTouch, d)),
          SmHead(context.l10n.settingsM2StudioHand),
          SmCard(children: [
            SmSwitchRow(id: 'studio-hand', title: context.l10n.settingsM2StudioLeftHand, hint: context.l10n.settingsM2StudioLeftHandHint, value: p.leftHand, onChanged: (v) => withUndo(() => n.set(defLookHand, v ? 'L' : 'R'))),
          ]),
          const SizedBox(height: AppTokens.s3),
          Text(context.l10n.settingsM2StudioScope, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s5),
          PillButton(key: const Key('studio-reset'), label: context.l10n.settingsM2StudioReset, kind: BtnKind.outline, onTap: () => withUndo(n.resetStudio)),
          if (_undo != null) ...[
            const SizedBox(height: AppTokens.s2),
            PillButton(key: const Key('studio-undo'), label: context.l10n.settingsM2Undo, kind: BtnKind.tonal, onTap: () {
              n.restore(_undo!);
              setState(() => _undo = null);
            }),
          ],
        ],
      ),
    );
  }
}
