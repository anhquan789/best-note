import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../l10n/l10n.dart';

/// Hỏi trước khi rời màn còn chữ chưa lưu được; true = người dùng chấp nhận bỏ.
Future<bool> confirmDiscard(BuildContext context) async {
  final t = context.tokens;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(header: true, child: Text(ctx.l10n.calDiscardTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s2),
          Text(ctx.l10n.calDiscardText, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          const SizedBox(height: AppTokens.s5),
          PillButton(label: ctx.l10n.calKeepEditing, onTap: () => Navigator.of(ctx).pop(false)),
          const SizedBox(height: AppTokens.s2),
          PillButton(label: ctx.l10n.calDiscard, kind: BtnKind.dangerSoft, onTap: () => Navigator.of(ctx).pop(true)),
        ]),
      ),
    ),
  );
  return ok ?? false;
}
