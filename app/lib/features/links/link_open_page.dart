import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/providers/share_link_providers.dart';
import '../../data/share/share_links.dart';
import '../../l10n/l10n.dart';

/// SCR-LINK-OPEN — app mở liên kết `/i/<mã>` (lời mời) hoặc `/e/<mã>` (sự kiện). Hợp lệ → dẫn tới màn tương ứng (chỉ thành viên mới thấy nội dung,
/// màn này KHÔNG hiện tiêu đề/giờ/địa điểm); hết hạn, đã thu hồi, hết lượt, không tìm thấy → nói rõ lý do.
class LinkOpenPage extends ConsumerWidget {
  const LinkOpenPage({super.key, required this.kind, required this.code});
  final LinkKind kind;
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final res = ref.watch(linkResolutionProvider(code));
    Widget body;
    if (res.isLoading && !res.hasValue) {
      body = Semantics(label: context.l10n.linkShareLoading, container: true, child: const Padding(padding: EdgeInsets.all(AppTokens.s6), child: Center(child: CircularProgressIndicator())));
    } else if (res.hasError) {
      final unavailable = res.error is ShareLinkException && (res.error! as ShareLinkException).error == ShareLinkError.unavailable;
      body = StateBlock(
        art: const ToneArt(icon: 'cloud_off', tone: NoteTone.warn),
        title: context.l10n.linkShareOpenTitle,
        text: unavailable ? context.l10n.linkShareUnavailable : context.l10n.linkShareFailed,
        actions: [if (!unavailable) PillButton(label: context.l10n.linkShareRetry, expand: false, onTap: () => ref.invalidate(linkResolutionProvider(code)))],
      );
    } else {
      final r = res.requireValue;
      final (String, String, String, NoteTone)? bad = switch (r.status) {
        LinkStatus.expired => (context.l10n.linkShareExpiredTitle, context.l10n.linkShareExpiredText, 'clock', NoteTone.warn),
        LinkStatus.revoked => (context.l10n.linkShareRevokedTitle, context.l10n.linkShareRevokedText, 'lock', NoteTone.danger),
        LinkStatus.exhausted => (context.l10n.linkShareExhaustedTitle, context.l10n.linkShareExhaustedText, 'users', NoteTone.warn),
        LinkStatus.notFound => (context.l10n.linkShareNotFoundTitle, context.l10n.linkShareNotFoundText, 'search', NoteTone.neutral),
        LinkStatus.valid => null,
      };
      if (bad != null) {
        body = StateBlock(key: Key('link-${r.status.name}'), art: ToneArt(icon: bad.$3, tone: bad.$4), title: bad.$1, text: bad.$2);
      } else if (r.kind != kind || (kind != LinkKind.invite && kind != LinkKind.event)) {
        // Mã đúng nhưng đường dẫn sai loại (ví dụ mã sự kiện mở bằng /i/): coi như không tìm thấy, không lộ loại thật của mã.
        body = StateBlock(key: Key('link-notFound'), art: ToneArt(icon: 'search', tone: NoteTone.neutral), title: context.l10n.linkShareNotFoundTitle, text: context.l10n.linkShareNotFoundText);
      } else {
        final isInvite = kind == LinkKind.invite;
        body = StateBlock(
          key: const Key('link-valid'),
          art: ToneArt(icon: isInvite ? 'user_plus' : 'calendar', tone: NoteTone.ok),
          title: isInvite ? context.l10n.linkShareValidTitleInvite : context.l10n.linkShareValidTitleEvent,
          text: context.l10n.linkShareValidText,
          actions: [
            PillButton(
              key: const Key('link-continue'),
              label: isInvite ? context.l10n.linkShareViewInvite : context.l10n.linkShareOpenEvent,
              expand: false,
              onTap: () => isInvite ? context.go('/join/$code') : context.go('/calendar'),
            ),
          ],
        );
      }
    }
    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        elevation: 0,
        title: Text(context.l10n.linkShareOpenTitle, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)),
        leading: IconButton(tooltip: context.l10n.linkShareBack, icon: Icon(Icons.arrow_back, color: t.ink), onPressed: () => context.canPop() ? context.pop() : context.go('/notes')),
      ),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(AppTokens.s5), child: body)),
    );
  }
}
