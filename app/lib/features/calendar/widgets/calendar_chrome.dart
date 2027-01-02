import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_shortcuts.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/providers/workspace_admin_providers.dart' show currentWorkspaceProvider;
import '../../../data/workspace/workspace_policy.dart' show initialOf;
import '../../../l10n/l10n.dart';

/// Nút Tìm ở các màn Lịch: màn tìm kiếm, tab Sự kiện.
void openCalendarSearch(BuildContext context) => context.push('/calendar/search');

/// Bảng "⋯" chung của các màn Lịch.
Future<void> showCalendarMore(BuildContext context) async {
  final t = context.tokens;
  final box = context.findRenderObject() as RenderBox?;
  final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
  final origin = box == null ? Offset.zero : box.localToGlobal(Offset(box.size.width, 0), ancestor: overlay);
  final choice = await showMenu<String>(
    context: context,
    color: t.surface,
    position: RelativeRect.fromLTRB(origin.dx - 220, origin.dy + 96, overlay.size.width - origin.dx, 0),
    items: [
      for (final (id, icon, label) in [('search', 'search', context.l10n.calSearch), ('google', 'link', context.l10n.calGoogle), ('meetings', 'note', context.l10n.meetingTitle), ('offline', 'cloud_off', context.l10n.calOfflineView)])
        PopupMenuItem<String>(
          value: id,
          height: AppTokens.touch,
          child: Row(children: [AppIcon(icon, color: t.ink), const SizedBox(width: AppTokens.s3), Text(label, style: TextStyle(color: t.ink, fontSize: AppTokens.tBody, fontWeight: FontWeight.w600))]),
        ),
    ],
  );
  if (choice != null && context.mounted) context.push('/calendar/$choice');
}

class CalendarHeader extends ConsumerWidget {
  const CalendarHeader({super.key, required this.canEdit, required this.onSearch, required this.onMore});
  final bool canEdit;
  final VoidCallback onSearch, onMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final palette = t.eventColors;
    final ws = ref.watch(currentWorkspaceProvider);
    final wsName = ws?.name ?? context.l10n.wsDefaultName;
    // Máy hẹp: nhãn "Chỉ xem" nằm dưới tên trong viên không gian (không tốn thêm chiều cao) để tên còn đọc được.
    final narrow = MediaQuery.sizeOf(context).width < AppTokens.d360;
    Widget icon(String name, String label, VoidCallback tap) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: tap, child: SizedBox(width: narrow ? AppTokens.touchMin : AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(name, color: t.ink)))),
        );
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
      child: Row(children: [
        Flexible(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.fromLTRB(AppTokens.s1h, AppTokens.s1h, AppTokens.s3, AppTokens.s1h),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: AppTokens.s8, height: AppTokens.s8, alignment: Alignment.center, decoration: BoxDecoration(color: palette[(ws?.colorIndex ?? 0) % palette.length], borderRadius: BorderRadius.circular(AppTokens.d10)), child: FittedBox(fit: BoxFit.scaleDown, child: Text(ws?.initial ?? initialOf(wsName), style: ts(t.onColor, AppTokens.tSm, w: FontWeight.w800, h: 1)))),
                const SizedBox(width: AppTokens.s2),
                Flexible(
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(wsName, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600, h: 1.2)),
                    if (!canEdit && narrow) Text(context.l10n.calViewOnlyBadge, key: const Key('cal-view-only'), maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink2, AppTokens.tXs, w: FontWeight.w700, h: 1.2)),
                  ]),
                ),
                const SizedBox(width: AppTokens.s2),
                AppIcon.sm('chevron_d', color: t.ink),
              ]),
            ),
          ),
        ),
        if (!canEdit && !narrow)
          Container(
            margin: const EdgeInsets.only(left: AppTokens.s2),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.s1),
            decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('info', color: t.ink2), const SizedBox(width: AppTokens.s1), Text(context.l10n.calViewOnlyBadge, style: ts(t.ink2, AppTokens.tXs, w: FontWeight.w700))]),
          ),
        const SizedBox(width: AppTokens.s1),
        icon('search', context.l10n.calSearch, onSearch),
        icon('more_v', context.l10n.calMore, onMore),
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
    // Chữ lớn làm dải này cao: giới hạn lại và cho cuộn để lịch còn chỗ, không tràn (Q350). Cỡ thường thì thấp hơn mức này.
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .2),
      child: SingleChildScrollView(primary: false, child: Container(
      margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s1),
      padding: const EdgeInsets.only(left: AppTokens.s4),
      decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(children: [
        AppIcon.sm('cloud_off', color: t.warn),
        const SizedBox(width: AppTokens.s2),
        Expanded(child: Text(context.l10n.calOfflineViewable, style: ts(t.warn, AppTokens.tSm, w: FontWeight.w600, h: 1.4))),
        Semantics(
          button: true,
          label: context.l10n.calDetails,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDetails,
            child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44, minWidth: 44), child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3), child: Center(child: Text(context.l10n.calDetails, style: ts(t.warn, AppTokens.tSm, w: FontWeight.w800))))),
          ),
        ),
      ]),
    )),
    );
  }
}

class CalendarTitleRow extends StatelessWidget {
  const CalendarTitleRow({super.key, required this.title, required this.calm, required this.onPrev, required this.onNext, required this.onToday, this.showArrows = true, this.onNewEvent});
  final String title;
  final bool calm;
  final VoidCallback onPrev, onNext, onToday;

  /// Phím tắt ⌘⇧E: tạo sự kiện ở ngày đang chọn (null = không có quyền sửa).
  final VoidCallback? onNewEvent;

  /// Danh sách cuộn liên tục nên không có nút tháng trước/sau (chỉ "Hôm nay").
  final bool showArrows;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget navBtn(String icon, String label, VoidCallback tap) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: tap, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink)))),
        );
    final titleStyle = ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25);
    final today = Semantics(
      button: true,
      label: context.l10n.dayToday,
      onTap: onToday,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToday,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.touch),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
              decoration: BoxDecoration(color: calm ? t.surface2 : t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Text(context.l10n.dayToday, style: ts(calm ? t.ink3 : t.primary, AppTokens.tSm, w: FontWeight.w700)),
            ),
          ),
        ),
      ),
    );
    final nav = Row(mainAxisSize: MainAxisSize.min, children: [if (showArrows) ...[navBtn('chevron_l', context.l10n.calPrevMonth, onPrev), navBtn('chevron_r', context.l10n.calNextMonth, onNext)], today]);
    final titleText = Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: titleStyle);
    return ScreenShortcuts(
      handlers: {'today': onToday, 'prev': onPrev, 'next': onNext, 'newEvent': ?onNewEvent},
      child: Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s2, 0),
      // Như prototype (flex-wrap): tiêu đề dài thì nút điều hướng xuống dòng dưới thay vì cắt chữ.
      child: LayoutBuilder(builder: (context, c) {
        final scaler = MediaQuery.textScalerOf(context);
        final titleW = (TextPainter(text: TextSpan(text: title, style: titleStyle), textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 1)..layout()).width;
        final todayW = (TextPainter(text: TextSpan(text: context.l10n.dayToday, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)), textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 1)..layout()).width + 24;
        final navW = (showArrows ? AppTokens.touch * 2 : 0) + todayW;
        if (titleW + navW <= c.maxWidth) {
          return Row(children: [Expanded(child: titleText), nav]);
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ConstrainedBox(constraints: const BoxConstraints(minHeight: AppTokens.touch), child: Align(alignment: Alignment.centerLeft, child: Text(title, maxLines: 2, style: titleStyle))),
          Align(alignment: Alignment.centerRight, child: nav),
        ]);
      }),
      ),
    );
  }
}

class CalendarSwitch extends StatelessWidget {
  const CalendarSwitch({super.key, required this.active, required this.onSelect});
  final int active;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final labels = [l.calViewDay, l.calViewWeek, l.calViewMonth, l.calViewList];
    // Thanh chuyển có 4 nút nên chữ không phóng quá 1.3 lần (như lưới tháng); vùng chạm vẫn ≥ 44.
    return ScreenShortcuts(
      handlers: {'viewDay': () => onSelect(0), 'viewWeek': () => onSelect(1), 'viewMonth': () => onSelect(2)},
      child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Container(
      margin: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
      padding: const EdgeInsets.all(AppTokens.d3),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == active,
              label: labels[i],
              onTap: () => onSelect(i),
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.sHalf),
                  decoration: i == active ? BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill), boxShadow: t.elev1) : null,
                  child: Text(labels[i], textAlign: TextAlign.center, style: ts(i == active ? t.ink : t.ink2, AppTokens.tSm, w: FontWeight.w600, h: 1.15)),
                ),
              ),
            ),
          ),
      ]),
    )));
  }
}
