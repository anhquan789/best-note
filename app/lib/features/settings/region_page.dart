import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_dates.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart' show ts;
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-REGION — ngôn ngữ (đi tới màn Ngôn ngữ) và "Tuần bắt đầu từ" (theo ngôn ngữ / Thứ Hai / Chủ Nhật / Thứ Bảy) kèm xem trước.
/// Chọn là áp dụng ngay cho mọi màn lịch. TODO: định dạng giờ 12/24, định dạng ngày, múi giờ, giờ làm việc của prototype.
class RegionPage extends ConsumerWidget {
  const RegionPage({super.key});

  static const _labels = {
    FirstDayChoice.auto: SettingsStrings.regionAuto,
    FirstDayChoice.monday: SettingsStrings.regionMonday,
    FirstDayChoice.sunday: SettingsStrings.regionSunday,
    FirstDayChoice.saturday: SettingsStrings.regionSaturday,
  };

  static const _timeLabels = {
    TimeFormatChoice.auto: SettingsStrings.regionAuto,
    TimeFormatChoice.h24: SettingsStrings.regionTime24,
    TimeFormatChoice.h12: SettingsStrings.regionTime12,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeChoice = ref.watch(timeFormatChoiceProvider);
    final t = context.tokens;
    final choice = ref.watch(firstDayChoiceProvider);
    final first = ref.watch(firstDayProvider);
    final labels = ref.watch(calendarLabelsProvider);

    Widget head(String s) => Padding(padding: const EdgeInsets.only(top: AppTokens.s6, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(s, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))));

    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: SettingsStrings.regionTitle, children: [
        Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Semantics(
            button: true,
            label: SettingsStrings.regionLanguage,
            excludeSemantics: true,
            child: GestureDetector(
              key: const Key('region-language'),
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push('/settings/language'),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                child: Row(children: [
                  AppIcon('globe', color: t.ink2),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(child: Text(SettingsStrings.regionLanguage, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
                  AppIcon('chevron_r', color: t.ink3),
                ]),
              ),
            ),
          ),
        ),
        head(SettingsStrings.regionFirstDay),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final o in FirstDayChoice.values)
            Semantics(
              button: true,
              selected: choice == o,
              label: _labels[o],
              excludeSemantics: true,
              child: GestureDetector(
                key: Key('region-firstday-${o.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => ref.read(firstDayChoiceProvider.notifier).set(o),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                  decoration: BoxDecoration(color: choice == o ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Center(widthFactor: 1, child: Text(_labels[o]!, style: ts(choice == o ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700))),
                ),
              ),
            ),
        ]),
        const SizedBox(height: AppTokens.s4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.s3),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Row(children: [
            for (var i = 0; i < 7; i++)
              Expanded(child: Text(labels.dowShort(weekdayOfColumn(i, firstDay: first)), key: Key('region-dow-$i'), textAlign: TextAlign.center, style: ts(i == 0 ? t.primary : t.ink2, AppTokens.tSm, w: FontWeight.w700))),
          ]),
        ),
        head(SettingsStrings.regionTimeFormat),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final o in TimeFormatChoice.values)
            Semantics(
              button: true,
              selected: timeChoice == o,
              label: _timeLabels[o],
              excludeSemantics: true,
              child: GestureDetector(
                key: Key('region-time-${o.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => ref.read(timeFormatChoiceProvider.notifier).set(o),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                  decoration: BoxDecoration(color: timeChoice == o ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Center(widthFactor: 1, child: Text(_timeLabels[o]!, style: ts(timeChoice == o ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700))),
                ),
              ),
            ),
        ]),
        const SizedBox(height: AppTokens.s2),
        Text('${SettingsStrings.regionExample} ${labels.hm(DateTime(2026, 12, 3, 14, 30))}', key: const Key('region-time-example'), style: ts(t.ink2, AppTokens.tSm)),
        const SizedBox(height: AppTokens.s3),
        Text(SettingsStrings.regionNote, style: ts(t.ink3, AppTokens.tXs, h: 1.5)),
      ]),
    );
  }
}
