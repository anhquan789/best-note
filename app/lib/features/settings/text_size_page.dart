import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/text_scale_scope.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';

const _presets = [85, 100, 115, 130, 150, 175, 200];

/// SCR-SET-TEXT — thanh trượt cỡ chữ 85–200% (kéo = xem trước, nhả = áp dụng cho cả app), mức chọn nhanh, ghi chú xem trước.
/// TODO(chờ chủ dự án): phần trình đọc màn hình của prototype chưa làm.
class TextSizePage extends ConsumerStatefulWidget {
  const TextSizePage({super.key});

  @override
  ConsumerState<TextSizePage> createState() => _TextSizePageState();
}

class _TextSizePageState extends ConsumerState<TextSizePage> {
  int? _drag; // đang kéo: chỉ xem trước

  String _tier(int v) => v < 100
      ? context.l10n.settingsTextTierSmall
      : v <= 130
          ? context.l10n.settingsTextTierNormal
          : v <= 175
              ? context.l10n.settingsTextTierLarge
              : context.l10n.settingsTextTierHuge;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final applied = ref.watch(textScaleProvider); // null = theo cỡ chữ của máy
    final system = snapTextScale(TextScaleScope.systemOf(context).scale(100));
    final shown = _drag ?? applied ?? system;
    final offline = ref.watch(offlineProvider);

    void pick(int? p) {
      setState(() => _drag = null);
      final scale = ref.read(textScaleProvider.notifier);
      p == null ? scale.useSystem() : scale.set(p);
    }

    Widget chip(int p) {
      final on = applied == p;
      return Semantics(
        button: true,
        selected: on,
        label: '$p%',
        excludeSemantics: true,
        onTap: () => pick(p),
        child: GestureDetector(
          key: Key('text-size-preset-$p'),
          behavior: HitTestBehavior.opaque,
          onTap: () => pick(p),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
            decoration: BoxDecoration(color: on ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
            child: Center(widthFactor: 1, child: Text('$p%', style: ts(on ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700))),
          ),
        ),
      );
    }

    Widget systemChip() {
      final on = applied == null && _drag == null;
      return Semantics(
        button: true,
        selected: on,
        label: context.l10n.settingsTextUseSystem,
        excludeSemantics: true,
        onTap: () => pick(null),
        child: GestureDetector(
          key: const Key('text-size-system'),
          behavior: HitTestBehavior.opaque,
          onTap: () => pick(null),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
            decoration: BoxDecoration(color: on ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
            child: Center(widthFactor: 1, child: Text(context.l10n.settingsTextUseSystem, style: ts(on ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700))),
          ),
        ),
      );
    }

    return Material(type: MaterialType.transparency, child: SettingsSubpage(title: context.l10n.settingsTextTitle, children: [
      if (offline) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.settingsTextOffline)),
      Text(context.l10n.settingsTextLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
      const SizedBox(height: AppTokens.s4),
      Container(
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(context.l10n.settingsTextLabel, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
            Text('$shown%', key: const Key('text-size-value'), style: ts(t.primary, AppTokens.tDisplay, w: FontWeight.w800, h: 1)),
          ]),
          Semantics(
            label: context.l10n.settingsTextSliderLabel,
            child: Slider(
              key: const Key('text-size-slider'),
              min: textScaleMin.toDouble(),
              max: textScaleMax.toDouble(),
              divisions: (textScaleMax - textScaleMin) ~/ textScaleStep,
              value: shown.toDouble(),
              label: '$shown%',
              activeColor: t.primary,
              inactiveColor: t.surface3,
              onChanged: (v) => setState(() => _drag = snapTextScale(v)),
              onChangeEnd: (v) {
                setState(() => _drag = null);
                ref.read(textScaleProvider.notifier).set(snapTextScale(v));
              },
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('85%', style: ts(t.ink3, AppTokens.tXs)),
            Flexible(child: Text(context.l10n.settingsTextDefault, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tXs))),
            Text('150%', style: ts(t.ink3, AppTokens.tXs)),
            Flexible(child: Text(context.l10n.settingsTextMax, textAlign: TextAlign.end, style: ts(t.ink3, AppTokens.tXs))),
          ]),
          const SizedBox(height: AppTokens.s3),
          // Gom thành một nhóm để trình đọc màn hình đọc hết hàng trên rồi mới xuống hàng dưới.
          Semantics(container: true, explicitChildNodes: true, child: Wrap(spacing: 8, runSpacing: 8, children: [systemChip(), for (final p in _presets) chip(p)])),
          const SizedBox(height: AppTokens.s3),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.rPill),
            child: LinearProgressIndicator(value: (shown - textScaleMin) / (textScaleMax - textScaleMin), minHeight: 8, color: t.primary, backgroundColor: t.surface3),
          ),
          const SizedBox(height: AppTokens.s2),
          Text(applied == null ? context.l10n.settingsTextSourceSystem(system) : context.l10n.settingsTextSourceCustom(system), key: const Key('text-size-source'), style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s1),
          Text(_tier(shown), key: const Key('text-size-tier'), style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
        ]),
      ),
      const SizedBox(height: AppTokens.s6),
      Semantics(header: true, child: Text(context.l10n.settingsTextPreviewTitle, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
      const SizedBox(height: AppTokens.s2),
      MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(shown / 100)),
        child: Container(
          key: const Key('text-size-preview'),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.l10n.settingsTextPreviewNoteTitle, key: const Key('text-size-preview-title'), style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25)),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.settingsTextPreviewBody, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            const SizedBox(height: AppTokens.s3),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: AppTokens.s6, height: AppTokens.s6, alignment: Alignment.center, decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle), child: AppIcon.sm('check', color: t.primaryInk)),
              const SizedBox(width: AppTokens.s3),
              Expanded(child: Text(context.l10n.settingsTextPreviewTask, style: ts(t.ink, AppTokens.tBody))),
            ]),
            const SizedBox(height: AppTokens.s3),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final tag in [context.l10n.settingsTextPreviewTagA, context.l10n.settingsTextPreviewTagB])
                Container(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s1), decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)), child: Text(tag, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600))),
            ]),
            const SizedBox(height: AppTokens.s3),
            Wrap(spacing: 8, runSpacing: 8, children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2h), decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)), child: Text(context.l10n.settingsTextPreviewSave, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700))),
              Container(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2h), decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(AppTokens.rPill)), child: Text(context.l10n.settingsTextPreviewShare, style: ts(t.primaryInk, AppTokens.tSm, w: FontWeight.w700))),
            ]),
          ]),
        ),
      ),
      SmHead(context.l10n.settingsA11yHead),
      SmCard(children: [
        SmSwitchRow(id: 'a11y-motion', title: context.l10n.settingsA11yMotion, hint: context.l10n.settingsA11yMotionHint, value: ref.watch(reduceMotionProvider), onChanged: ref.read(reduceMotionProvider.notifier).set),
        SmSwitchRow(id: 'a11y-contrast', title: context.l10n.settingsA11yContrast, hint: context.l10n.settingsA11yContrastHint, value: ref.watch(highContrastProvider), onChanged: ref.read(highContrastProvider.notifier).set),
        SmSwitchRow(id: 'a11y-bold', title: context.l10n.settingsA11yBold, hint: context.l10n.settingsA11yBoldHint, value: ref.watch(boldTextProvider), onChanged: ref.read(boldTextProvider.notifier).set),
      ]),
    ]));
  }
}
