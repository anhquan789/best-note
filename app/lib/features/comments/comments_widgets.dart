import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/note_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/comments/comments.dart';
import '../../data/models/member.dart';
import '../../data/models/note_document.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';

/// Tên người bình luận: mình thì "Bạn"; thành viên thì tên (chưa đặt tên thì "Chưa đặt tên"); không có trong danh sách thì "Thành viên cũ" CHỈ khi
/// danh sách đã chắc ([sure]), chưa chắc (không mạng, danh sách nhớ lại) thì để trống, không đoán.
String authorName(AppLocalizations l10n, Map<String, Member> members, String id, String meId, {bool sure = true}) {
  if (id == meId) return l10n.commentsMe;
  final m = members[id];
  if (m != null) return m.name.trim().isEmpty ? l10n.membersPageNoName : m.name;
  return sure ? l10n.commentsUnknownAuthor : '';
}

NoteTime commentWhen(DateTime at, DateTime now, String tz) => noteTimeOf(at, now.toUtc(), tz);

/// Khung trích dẫn đoạn được bình luận.
class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key, required this.text, this.orphan = false});
  final String text;
  final bool orphan;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.s3),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border(left: BorderSide(color: orphan ? t.warn : t.primary, width: AppTokens.strokeStrong * 2))),
      child: Text(text.isEmpty ? context.l10n.commentsEmptyBlock : text, maxLines: 3, overflow: TextOverflow.ellipsis, style: ts(orphan ? t.ink3 : t.ink2, AppTokens.tSm, h: 1.45).copyWith(decoration: orphan ? TextDecoration.lineThrough : null)),
    );
  }
}

/// Ô nhập nhiều dòng có bộ đếm.
class CommentField extends StatelessWidget {
  const CommentField({super.key, required this.fieldKey, required this.controller, required this.hint, this.onChanged, this.enabled = true, this.readOnly = false, this.maxLines = 5});
  final Key fieldKey;
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final bool enabled, readOnly;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line, width: AppTokens.strokeStrong)),
      child: Semantics(
        label: hint,
        child: TextField(readOnly: readOnly, 
          key: fieldKey,
          controller: controller,
          enabled: enabled,
          onChanged: onChanged,
          minLines: 1,
          maxLines: maxLines,
          textCapitalization: TextCapitalization.sentences,
          style: ts(t.ink, AppTokens.tBody, h: 1.4),
          decoration: InputDecoration(border: InputBorder.none, isDense: true, hintText: hint, hintStyle: ts(t.ink3, AppTokens.tBody)),
        ),
      ),
    );
  }
}

/// Chọn một đoạn của ghi chú để gắn bình luận. Trả về khối được chọn.
Future<DocBlock?> pickBlock(BuildContext context, List<DocBlock> blocks, {String? current}) {
  final usable = [for (final b in blocks) if (b.plainText.trim().isNotEmpty) b];
  return showEventSheet<DocBlock>(
    context,
    (ctx) {
      final t = ctx.tokens;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s4),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Semantics(header: true, child: Text(context.l10n.commentsPickBlock, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800))),
            const SizedBox(height: AppTokens.s2),
            if (usable.isEmpty) Text(context.l10n.commentsNoBlocks, key: const Key('cmt-pick-empty'), style: ts(t.ink3, AppTokens.tSm)),
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (final b in usable)
                  Semantics(
                    button: true,
                    selected: b.id == current,
                    label: quoteOf(b),
                    excludeSemantics: true, onTap: () => Navigator.of(ctx).pop(b),
                    child: GestureDetector(
                      key: Key('cmt-pick-${b.id}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(ctx).pop(b),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
                          child: Row(children: [
                            Expanded(child: Text(quoteOf(b), maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(b.id == current ? t.primary : t.ink, AppTokens.tBody, w: b.id == current ? FontWeight.w700 : FontWeight.w400, h: 1.35))),
                            if (b.id == current) AppIcon.sm('check', color: t.primary),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      );
    },
  );
}
