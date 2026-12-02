import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import 'calendar_strings.dart';

/// Phần dùng chung của các sheet chi tiết sự kiện (Địa điểm, Người tham gia, Múi giờ): khung sheet, thanh kéo, tiêu đề và hàng nút.
Future<T?> showEventSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: context.tokens.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
      builder: builder,
    );

class SheetFrame extends StatelessWidget {
  const SheetFrame({super.key, required this.title, required this.body, required this.actions});
  final String title;
  final Widget body;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final bottom = MediaQuery.paddingOf(context).bottom + MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .92),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + (bottom - MediaQuery.paddingOf(context).bottom)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.rGrab)))),
            const SizedBox(height: 12),
            Semantics(header: true, child: Text(title, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.25))),
            const SizedBox(height: 12),
            Flexible(child: SingleChildScrollView(child: body)),
            const SizedBox(height: 16),
            actions,
          ]),
        ),
      ),
    );
  }
}

/// Hàng nút: Hủy + Xong khi sửa được, một nút Đóng khi chỉ xem. Khóa [prefix]-cancel / -done / -close.
class SheetActions extends StatelessWidget {
  const SheetActions({super.key, required this.prefix, required this.canEdit, required this.onDone, this.doneEnabled = true});
  final String prefix;
  final bool canEdit;
  final VoidCallback onDone;
  final bool doneEnabled;

  @override
  Widget build(BuildContext context) {
    if (!canEdit) {
      return KeyedSubtree(key: Key('$prefix-close'), child: PillButton(label: CalendarStrings.close, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop()));
    }
    return Row(children: [
      Expanded(child: KeyedSubtree(key: Key('$prefix-cancel'), child: PillButton(label: CalendarStrings.cancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop()))),
      const SizedBox(width: 8),
      Expanded(child: KeyedSubtree(key: Key('$prefix-done'), child: PillButton(label: CalendarStrings.repeatDone, leading: 'check', onTap: doneEnabled ? onDone : null))),
    ]);
  }
}

/// Ô tìm kiếm/nhập một dòng có icon, cao tối thiểu [AppTokens.touch].
class SheetField extends StatelessWidget {
  const SheetField({super.key, required this.fieldKey, required this.controller, required this.hint, required this.icon, required this.label, this.enabled = true, this.onChanged, this.trailing, this.error = false});
  final Key fieldKey;
  final TextEditingController controller;
  final String hint, icon, label;
  final bool enabled, error;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 4),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: error ? t.danger : t.line, width: 1.5)),
      child: Row(children: [
        AppIcon.sm(icon, color: t.ink3),
        const SizedBox(width: 12),
        Expanded(
          child: Semantics(
            label: label,
            child: TextField(
              key: fieldKey,
              controller: controller,
              enabled: enabled,
              onChanged: onChanged,
              style: ts(t.ink, 16),
              decoration: InputDecoration(border: InputBorder.none, isDense: true, contentPadding: const EdgeInsets.symmetric(vertical: 15), hintText: hint, hintStyle: ts(t.ink3, 16)),
            ),
          ),
        ),
        ?trailing,
      ]),
    );
  }
}

/// Avatar tròn của thành viên (chữ cái đầu trên màu của người đó) dùng trong các sheet.
class SheetAvatar extends StatelessWidget {
  const SheetAvatar({super.key, required this.initial, required this.colorIndex, this.size = 40});
  final String initial;
  final int colorIndex;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: palette[colorIndex % palette.length], shape: BoxShape.circle),
      child: Text(initial, style: ts(t.onColor, size * .42, w: FontWeight.w800)),
    );
  }
}
