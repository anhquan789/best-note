import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/share/share_links.dart';
import '../env/app_env.dart';
import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';
import 'sheet_parts.dart';
import '../../l10n/l10n.dart';

/// SCR-LINK-PREVIEW — thẻ xem trước trong chat (Zalo/LINE): luôn là thẻ chung của app, như nhau cho ghi chú, sự kiện và lời mời.
class LinkPreviewCard extends ConsumerWidget {
  const LinkPreviewCard({super.key, required this.host});
  final String host;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final p = chatPreview(host, ref.watch(appEnvProvider).appName);
    return Semantics(
      container: true,
      label: '${p.title}, ${p.domain}',
      excludeSemantics: true,
      child: Container(
        key: const Key('preview-card'),
        padding: const EdgeInsets.all(AppTokens.s3),
        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
        child: Row(children: [
          Container(width: AppTokens.touchLg, height: AppTokens.touchLg, alignment: Alignment.center, decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: AppIcon('calendar', color: t.primaryInk)),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
              Text(p.domain, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tSm, h: 1.3)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Bảng "Xem trước trong chat": thẻ trong Zalo và LINE cùng lời giải thích cái gì hiện, cái gì không.
Future<void> showLinkPreviewSheet(BuildContext context, {required String host}) => showEventSheet<void>(context, (ctx) {
      final t = ctx.tokens;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(header: true, child: Text(context.l10n.linkSharePreviewTitle, key: const Key('preview-title'), style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
            const SizedBox(height: AppTokens.s3),
            for (final app in [context.l10n.linkShareZalo, context.l10n.linkShareLine]) ...[
              Text(app, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6)),
              const SizedBox(height: AppTokens.s1),
              LinkPreviewCard(host: host),
              const SizedBox(height: AppTokens.s3),
            ],
            Text(context.l10n.linkSharePreviewWhatShows, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.s1),
            Text(context.l10n.linkSharePreviewExplain, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
            const SizedBox(height: AppTokens.s2),
            NoteBox(tone: NoteTone.ok, icon: 'check', text: context.l10n.linkShareShows),
            const SizedBox(height: AppTokens.s2),
            NoteBox(tone: NoteTone.warn, icon: 'lock', text: context.l10n.linkShareHides),
            const SizedBox(height: AppTokens.s4),
            PillButton(label: context.l10n.linkShareBack, kind: BtnKind.tonal, onTap: () => Navigator.of(ctx).pop()),
          ]),
        ),
      );
    });
