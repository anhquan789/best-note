import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/calendar/recurrence_edit.dart';
import '../../l10n/l10n.dart';

/// Ba lựa chọn phạm vi (chỉ lần này / từ lần này trở đi / tất cả) dùng cho hộp thoại sửa và xóa sự kiện lặp (`cal-opt` trong prototype).
class ScopeChooser extends StatelessWidget {
  const ScopeChooser({super.key, required this.value, required this.onChanged, this.enabled = true});
  final EditScope value;
  final ValueChanged<EditScope> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget option(EditScope s, String key, String label) {
      final on = value == s;
      return Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        enabled: enabled,
        label: label,
        child: GestureDetector(
          key: Key(key),
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => onChanged(s) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touch),
            padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
            child: Row(children: [
              Container(
                key: on ? const Key('scope-radio-on') : null,
                width: AppTokens.d22,
                height: AppTokens.d22,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: on ? t.primary : t.ink3, width: 2)),
                child: on ? Center(child: Container(width: AppTokens.d10, height: AppTokens.d10, decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle))) : null,
              ),
              const SizedBox(width: AppTokens.s3),
              Expanded(child: Text(label, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))),
            ]),
          ),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      option(EditScope.thisOnly, 'scope-this', context.l10n.calScopeThis),
      option(EditScope.thisAndFollowing, 'scope-future', context.l10n.calScopeFuture),
      option(EditScope.all, 'scope-all', context.l10n.calScopeAll),
    ]);
  }
}

/// EVT-SCOPE khi lưu: hỏi áp dụng thay đổi cho lần này, các lần sau hay tất cả. Null = hủy.
Future<EditScope?> showEditScopeDialog(BuildContext context) => showDialog<EditScope>(context: context, builder: (_) => const _EditScopeDialog());

class _EditScopeDialog extends StatefulWidget {
  const _EditScopeDialog();

  @override
  State<_EditScopeDialog> createState() => _EditScopeDialogState();
}

class _EditScopeDialogState extends State<_EditScopeDialog> {
  EditScope _scope = EditScope.thisOnly;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Dialog(
      key: const Key('scope-dialog'),
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(header: true, child: Text(context.l10n.calScopeEditTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s3),
          ScopeChooser(value: _scope, onChanged: (s) => setState(() => _scope = s)),
          const SizedBox(height: AppTokens.s5),
          Row(children: [
            Expanded(child: KeyedSubtree(key: const Key('scope-cancel'), child: PillButton(label: context.l10n.calCancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop()))),
            const SizedBox(width: AppTokens.s2),
            Expanded(child: KeyedSubtree(key: const Key('scope-save'), child: PillButton(label: context.l10n.calScopeSave, onTap: () => Navigator.of(context).pop(_scope)))),
          ]),
        ]),
      ),
    );
  }
}
