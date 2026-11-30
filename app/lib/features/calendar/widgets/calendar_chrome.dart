import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_widgets.dart';

class CalendarHeader extends StatelessWidget {
  const CalendarHeader({super.key, required this.canEdit, required this.onSearch, required this.onMore});
  final bool canEdit;
  final VoidCallback onSearch, onMore;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    Widget icon(String name, String label, VoidCallback tap) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: tap, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(name, color: t.ink)))),
        );
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(children: [
        Flexible(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(999)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 32, height: 32, alignment: Alignment.center, decoration: BoxDecoration(color: palette[0], borderRadius: BorderRadius.circular(10)), child: Text('H', style: ts(t.onColor, 14, w: FontWeight.w800, h: 1))),
                const SizedBox(width: 8),
                Flexible(child: Text('Studio Hoa Mai', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, 16, w: FontWeight.w600))),
                const SizedBox(width: 8),
                AppIcon.sm('chevron_d', color: t.ink),
              ]),
            ),
          ),
        ),
        if (!canEdit)
          Container(
            margin: const EdgeInsets.only(left: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(999)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('info', color: t.ink2), const SizedBox(width: 4), Text('Chỉ xem', style: ts(t.ink2, 12, w: FontWeight.w700))]),
          ),
        const SizedBox(width: 4),
        icon('search', 'Tìm sự kiện', onSearch),
        icon('more_v', 'Thêm', onMore),
      ]),
    );
  }
}

class CalendarOfflineBanner extends StatelessWidget {
  const CalendarOfflineBanner({super.key, required this.onDetails});
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(children: [
        AppIcon.sm('cloud_off', color: t.warn),
        const SizedBox(width: 8),
        Expanded(child: Text('Ngoại tuyến — xem được sự kiện đã tải', style: ts(t.warn, 14, w: FontWeight.w600, h: 1.4))),
        Semantics(
          button: true,
          label: 'Chi tiết',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDetails,
            child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44, minWidth: 44), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Center(child: Text('Chi tiết', style: ts(t.warn, 14, w: FontWeight.w800))))),
          ),
        ),
      ]),
    );
  }
}

class CalendarTitleRow extends StatelessWidget {
  const CalendarTitleRow({super.key, required this.title, required this.calm, required this.onPrev, required this.onNext, required this.onToday});
  final String title;
  final bool calm;
  final VoidCallback onPrev, onNext, onToday;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget nav(String icon, String label, VoidCallback tap) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: tap, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink)))),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
      child: Row(children: [
        Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.25))),
        nav('chevron_l', 'Tháng trước', onPrev),
        nav('chevron_r', 'Tháng sau', onNext),
        Semantics(
          button: true,
          label: 'Hôm nay',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToday,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: calm ? t.surface2 : t.primarySoft, borderRadius: BorderRadius.circular(999)),
                  child: Text('Hôm nay', style: ts(calm ? t.ink3 : t.primary, 14, w: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Thanh chuyển Ngày / Tuần / Tháng / Danh sách (SCR-CAL-*; `active`: 0 ngày, 1 tuần, 2 tháng, 3 danh sách).
class CalendarSwitch extends StatelessWidget {
  const CalendarSwitch({super.key, required this.active, required this.onSelect});
  final int active;
  final ValueChanged<int> onSelect;

  static const labels = ['Ngày', 'Tuần', 'Tháng', 'Danh sách'];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Thanh chuyển có 4 nút nên chữ không phóng quá 1.3 lần (như lưới tháng); vùng chạm vẫn ≥ 44.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Container(
      margin: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(999)),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == active,
              label: labels[i],
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: i == active ? BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(999), boxShadow: t.elev1) : null,
                  child: Text(labels[i], textAlign: TextAlign.center, style: ts(i == active ? t.ink : t.ink2, 14, w: FontWeight.w600, h: 1.15)),
                ),
              ),
            ),
          ),
      ]),
    ));
  }
}
