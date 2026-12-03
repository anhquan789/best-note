import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart' show ts;
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-CALENDAR — phần "Sự kiện mới": thời lượng mặc định của sự kiện tạo nhanh. Chọn là áp dụng ngay.
/// TODO: kiểu xem mặc định, lời nhắc mặc định, giờ làm việc, hiện số tuần của prototype.
class CalendarSettingsPage extends ConsumerWidget {
  const CalendarSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final current = ref.watch(defaultEventDurationProvider);
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: SettingsStrings.calTitle, children: [
        Padding(padding: const EdgeInsets.only(top: 8, bottom: 8), child: Semantics(header: true, child: Text(SettingsStrings.calNewEvents, style: ts(t.ink3, 12, w: FontWeight.w800)))),
        Text(SettingsStrings.calDuration, style: ts(t.ink, 16, w: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(SettingsStrings.calDurationHint, style: ts(t.ink3, 14, h: 1.4)),
        const SizedBox(height: 12),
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
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: current == m ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Center(widthFactor: 1, child: Text(SettingsStrings.calDurationLabel(m), style: ts(current == m ? t.primaryInk : t.ink, 14, w: FontWeight.w700))),
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}
