import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/text_scale_scope.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

const _presets = [85, 100, 115, 130, 150, 175, 200];

/// SCR-SET-TEXT — thanh trượt cỡ chữ 85–200% (kéo = xem trước, nhả = áp dụng cho cả app), mức chọn nhanh, ghi chú xem trước.
/// TODO: ba công tắc "Giảm chuyển động / Tăng tương phản / Chữ đậm" và phần trình đọc màn hình của prototype chưa làm.
class TextSizePage extends ConsumerStatefulWidget {
  const TextSizePage({super.key});

  @override
  ConsumerState<TextSizePage> createState() => _TextSizePageState();
}

class _TextSizePageState extends ConsumerState<TextSizePage> {
  int? _drag; // đang kéo: chỉ xem trước

  String _tier(int v) => v < 100
      ? SettingsStrings.textTierSmall
      : v <= 130
          ? SettingsStrings.textTierNormal
          : v <= 175
              ? SettingsStrings.textTierLarge
              : SettingsStrings.textTierHuge;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final applied = ref.watch(textScaleProvider); // null = theo cỡ chữ của máy
    final system = snapTextScale(TextScaleScope.systemOf(context).scale(100));
    final shown = _drag ?? applied ?? system;
    final offline = ref.watch(offlineProvider);

    Widget chip(int p) {
      final on = applied == p;
      return Semantics(
        button: true,
        selected: on,
        label: '$p%',
        excludeSemantics: true,
        child: GestureDetector(
          key: Key('text-size-preset-$p'),
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() => _drag = null);
            ref.read(textScaleProvider.notifier).set(p);
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: on ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
            child: Center(widthFactor: 1, child: Text('$p%', style: ts(on ? t.primaryInk : t.ink, 14, w: FontWeight.w700))),
          ),
        ),
      );
    }

    Widget systemChip() {
      final on = applied == null && _drag == null;
      return Semantics(
        button: true,
        selected: on,
        label: SettingsStrings.textUseSystem,
        excludeSemantics: true,
        child: GestureDetector(
          key: const Key('text-size-system'),
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() => _drag = null);
            ref.read(textScaleProvider.notifier).useSystem();
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: on ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
            child: Center(widthFactor: 1, child: Text(SettingsStrings.textUseSystem, style: ts(on ? t.primaryInk : t.ink, 14, w: FontWeight.w700))),
          ),
        ),
      );
    }

    return Material(type: MaterialType.transparency, child: SettingsSubpage(title: SettingsStrings.textTitle, children: [
      if (offline) const Padding(padding: EdgeInsets.only(bottom: 12), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: SettingsStrings.textOffline)),
      Text(SettingsStrings.textLead, style: ts(t.ink2, 14, h: 1.45)),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(SettingsStrings.textLabel, style: ts(t.ink, 16, w: FontWeight.w700))),
            Text('$shown%', key: const Key('text-size-value'), style: ts(t.primary, 28, w: FontWeight.w800, h: 1)),
          ]),
          Semantics(
            label: SettingsStrings.textSliderLabel,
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
            Text('85%', style: ts(t.ink3, 12)),
            Flexible(child: Text(SettingsStrings.textDefault, textAlign: TextAlign.center, style: ts(t.ink3, 12))),
            Text('150%', style: ts(t.ink3, 12)),
            Flexible(child: Text(SettingsStrings.textMax, textAlign: TextAlign.end, style: ts(t.ink3, 12))),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [systemChip(), for (final p in _presets) chip(p)]),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.rPill),
            child: LinearProgressIndicator(value: (shown - textScaleMin) / (textScaleMax - textScaleMin), minHeight: 8, color: t.primary, backgroundColor: t.surface3),
          ),
          const SizedBox(height: 8),
          Text(applied == null ? SettingsStrings.textSourceSystem(system) : SettingsStrings.textSourceCustom(system), key: const Key('text-size-source'), style: ts(t.ink3, 12, h: 1.4)),
          const SizedBox(height: 4),
          Text(_tier(shown), key: const Key('text-size-tier'), style: ts(t.ink2, 14, h: 1.4)),
        ]),
      ),
      const SizedBox(height: 24),
      Semantics(header: true, child: Text(SettingsStrings.textPreviewTitle, style: ts(t.ink3, 12, w: FontWeight.w800))),
      const SizedBox(height: 8),
      MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(shown / 100)),
        child: Container(
          key: const Key('text-size-preview'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(SettingsStrings.textPreviewNoteTitle, key: const Key('text-size-preview-title'), style: ts(t.ink, 20, w: FontWeight.w800, h: 1.25)),
            const SizedBox(height: 8),
            Text(SettingsStrings.textPreviewBody, style: ts(t.ink2, 16, h: 1.5)),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 24, height: 24, alignment: Alignment.center, decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle), child: AppIcon.sm('check', color: t.primaryInk)),
              const SizedBox(width: 12),
              Expanded(child: Text(SettingsStrings.textPreviewTask, style: ts(t.ink, 16))),
            ]),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final tag in [SettingsStrings.textPreviewTagA, SettingsStrings.textPreviewTagB])
                Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)), child: Text(tag, style: ts(t.ink2, 14, w: FontWeight.w600))),
            ]),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)), child: Text(SettingsStrings.textPreviewSave, style: ts(t.primary, 14, w: FontWeight.w700))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(AppTokens.rPill)), child: Text(SettingsStrings.textPreviewShare, style: ts(t.primaryInk, 14, w: FontWeight.w700))),
            ]),
          ]),
        ),
      ),
    ]));
  }
}
