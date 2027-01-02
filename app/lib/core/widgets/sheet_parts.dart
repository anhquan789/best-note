import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';
import '../../l10n/l10n.dart';

/// Phần dùng chung của các sheet (Địa điểm, Người tham gia, Múi giờ, Lời nhắc, Giao việc…): khung sheet, thanh kéo, tiêu đề và hàng nút.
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
    // Khung cuộn ngoài chỉ có tác dụng khi chỗ quá thấp (máy xoay ngang, bàn phím mở); đủ chỗ thì chỉ nội dung bên trong cuộn.
    return SingleChildScrollView(
      primary: false,
      child: SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: math.max(MediaQuery.sizeOf(context).height * .92, AppTokens.minSheetH + bottom)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + (bottom - MediaQuery.paddingOf(context).bottom)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SheetGrabber(),
            const SizedBox(height: AppTokens.s3),
            Semantics(header: true, child: Text(title, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
            const SizedBox(height: AppTokens.s3),
            Flexible(child: SingleChildScrollView(child: body)),
            const SizedBox(height: AppTokens.s4),
            actions,
          ]),
        ),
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
      return KeyedSubtree(key: Key('$prefix-close'), child: PillButton(label: context.l10n.sheetClose, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop()));
    }
    return Row(children: [
      Expanded(child: KeyedSubtree(key: Key('$prefix-cancel'), child: PillButton(label: context.l10n.sheetCancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop()))),
      const SizedBox(width: AppTokens.s2),
      Expanded(child: KeyedSubtree(key: Key('$prefix-done'), child: PillButton(label: context.l10n.sheetDone, leading: 'check', onTap: doneEnabled ? onDone : null))),
    ]);
  }
}

/// Ô tìm kiếm/nhập một dòng có icon, cao tối thiểu [AppTokens.touch].
class SheetField extends StatelessWidget {
  const SheetField({super.key, required this.fieldKey, required this.controller, required this.hint, required this.icon, required this.label, this.enabled = true, this.onChanged, this.trailing, this.error = false, this.readOnly = false});
  final Key fieldKey;
  final TextEditingController controller;
  final String hint, icon, label;
  final bool enabled, error, readOnly;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.only(left: AppTokens.s4, right: AppTokens.s1),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: error ? t.danger : t.line, width: 1.5)),
      child: Row(children: [
        AppIcon.sm(icon, color: t.ink3),
        const SizedBox(width: AppTokens.s3),
        Expanded(
          child: Semantics(
            label: label,
            child: TextField(readOnly: readOnly, 
              key: fieldKey,
              controller: controller,
              enabled: enabled,
              onChanged: onChanged,
              style: ts(t.ink, AppTokens.tBody),
              decoration: InputDecoration(border: InputBorder.none, isDense: true, contentPadding: const EdgeInsets.symmetric(vertical: AppTokens.d15), hintText: hint, hintStyle: ts(t.ink3, AppTokens.tBody)),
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
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(initial, style: ts(t.onColor, size * .42, w: FontWeight.w800))),
    );
  }
}

/// Thanh kéo ở đầu bảng dưới: rộng/cao theo token `grabberW`/`grabberH`, màu `surface3`, bo `rGrab`. [topMargin] chừa khoảng phía trên khi bảng không có đệm.
class SheetGrabber extends StatelessWidget {
  const SheetGrabber({super.key, this.topMargin = 0});
  final double topMargin;

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: AppTokens.grabberW,
          height: AppTokens.grabberH,
          margin: EdgeInsets.only(top: topMargin),
          decoration: BoxDecoration(color: context.tokens.surface3, borderRadius: BorderRadius.circular(AppTokens.rGrab)),
        ),
      );
}
