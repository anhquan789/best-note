import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart' show ts;
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-CALENDAR — phần "Sự kiện mới": thời lượng mặc định của sự kiện tạo nhanh. Chọn là áp dụng ngay.
/// Phần "Hiển thị": công tắc hiện số tuần ISO ở lịch tháng.
/// TODO: kiểu xem mặc định, lời nhắc mặc định (chờ nhắc nhở chạy ở release), giờ làm việc của prototype.
class CalendarSettingsPage extends ConsumerWidget {
  const CalendarSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final current = ref.watch(defaultEventDurationProvider);
    final weekNum = ref.watch(showWeekNumbersProvider);
    void toggleWeekNum() => ref.read(showWeekNumbersProvider.notifier).set(!weekNum);
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: SettingsStrings.calTitle, children: [
        Padding(padding: const EdgeInsets.only(top: AppTokens.s2, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(SettingsStrings.calNewEvents, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)))),
        Text(SettingsStrings.calDuration, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s1),
        Text(SettingsStrings.calDurationHint, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
        const SizedBox(height: AppTokens.s3),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final m in calendarDurationChoices)
            Semantics(
              button: true,
              selected: current == m,
              label: SettingsStrings.calDurationLabel(m),
              excludeSemantics: true,
              child: GestureDetector(
                key: Key('cal-duration-$m'),
                behavior: HitTestBehavior.opaque,
                onTap: () => ref.read(defaultEventDurationProvider.notifier).set(m),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                  decoration: BoxDecoration(color: current == m ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Center(widthFactor: 1, child: Text(SettingsStrings.calDurationLabel(m), style: ts(current == m ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700))),
                ),
              ),
            ),
        ]),
        Padding(padding: const EdgeInsets.only(top: AppTokens.s6, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(SettingsStrings.calDisplay, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)))),
        Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Semantics(
            container: true,
            toggled: weekNum,
            label: SettingsStrings.calWeekNum,
            hint: SettingsStrings.calWeekNumHint,
            excludeSemantics: true,
            onTap: toggleWeekNum,
            child: GestureDetector(
              key: const Key('cal-weeknum-row'),
              behavior: HitTestBehavior.opaque,
              onTap: toggleWeekNum,
              child: Container(
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
                child: Row(children: [
                  AppIcon('list', color: t.ink2),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(SettingsStrings.calWeekNum, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)), Text(SettingsStrings.calWeekNumHint, style: ts(t.ink3, AppTokens.tSm, h: 1.4))])),
                  const SizedBox(width: AppTokens.s3),
                  Switch(key: const Key('cal-weeknum-switch'), value: weekNum, onChanged: (_) => toggleWeekNum(), activeTrackColor: t.primary, activeThumbColor: t.primaryInk, inactiveTrackColor: t.surface3, inactiveThumbColor: t.ink3),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
