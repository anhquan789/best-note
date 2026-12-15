import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart' show ts;
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';

/// SCR-SET-CALENDAR — phần "Sự kiện mới": thời lượng mặc định của sự kiện tạo nhanh. Chọn là áp dụng ngay.
/// Phần "Hiển thị": công tắc hiện số tuần ISO ở lịch tháng.
/// Phần "Khi mở lịch": kiểu xem mặc định (Tháng/Tuần/Ngày/Danh sách).
/// TODO: lời nhắc mặc định (chờ nhắc nhở chạy ở release), giờ làm việc của prototype.
class CalendarSettingsPage extends ConsumerWidget {
  const CalendarSettingsPage({super.key});

  static String _viewLabel(BuildContext context, CalendarViewKind k) => switch (k) {
        CalendarViewKind.month => context.l10n.settingsCalViewMonth,
        CalendarViewKind.week => context.l10n.settingsCalViewWeek,
        CalendarViewKind.day => context.l10n.settingsCalViewDay,
        CalendarViewKind.list => context.l10n.settingsCalViewList,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final view = ref.watch(defaultCalendarViewProvider);
    final current = ref.watch(defaultEventDurationProvider);
    final weekNum = ref.watch(showWeekNumbersProvider);
    void toggleWeekNum() => ref.read(showWeekNumbersProvider.notifier).set(!weekNum);
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: context.l10n.settingsCalTitle, children: [
        Padding(padding: const EdgeInsets.only(top: AppTokens.s2, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(context.l10n.settingsCalOpenWith, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)))),
        Text(context.l10n.settingsCalView, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s1),
        Text(context.l10n.settingsCalViewHint, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
        const SizedBox(height: AppTokens.s3),
        Semantics(
          container: true,
          label: context.l10n.settingsCalView,
          child: Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final k in CalendarViewKind.values)
              Semantics(
                button: true,
                inMutuallyExclusiveGroup: true,
                selected: view == k,
                label: _viewLabel(context, k),
                excludeSemantics: true,
                child: GestureDetector(
                  key: Key('cal-view-${k.name}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => ref.read(defaultCalendarViewProvider.notifier).set(k),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.d64),
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                    decoration: BoxDecoration(color: view == k ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                    child: Center(widthFactor: 1, child: Text(_viewLabel(context, k), style: ts(view == k ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700))),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: AppTokens.s4),
        Padding(padding: const EdgeInsets.only(top: AppTokens.s2, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(context.l10n.settingsCalNewEvents, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)))),
        Text(context.l10n.settingsCalDuration, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s1),
        Text(context.l10n.settingsCalDurationHint, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
        const SizedBox(height: AppTokens.s3),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final m in calendarDurationChoices)
            Semantics(
              button: true,
              selected: current == m,
              label: context.l10n.settingsCalDurationText(m),
              excludeSemantics: true,
              child: GestureDetector(
                key: Key('cal-duration-$m'),
                behavior: HitTestBehavior.opaque,
                onTap: () => ref.read(defaultEventDurationProvider.notifier).set(m),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                  decoration: BoxDecoration(color: current == m ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Center(widthFactor: 1, child: Text(context.l10n.settingsCalDurationText(m), style: ts(current == m ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700))),
                ),
              ),
            ),
        ]),
        Padding(padding: const EdgeInsets.only(top: AppTokens.s6, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(context.l10n.settingsCalDisplay, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)))),
        Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Semantics(
            container: true,
            toggled: weekNum,
            label: context.l10n.settingsCalWeekNum,
            hint: context.l10n.settingsCalWeekNumHint,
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
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(context.l10n.settingsCalWeekNum, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)), Text(context.l10n.settingsCalWeekNumHint, style: ts(t.ink3, AppTokens.tSm, h: 1.4))])),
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
