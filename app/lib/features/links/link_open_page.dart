import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/link_share_strings.dart';
import '../../core/widgets/state_block.dart';
import '../../data/providers/share_link_providers.dart';
import '../../data/share/share_links.dart';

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
      body = Semantics(label: LinkShareStrings.loading, container: true, child: const Padding(padding: EdgeInsets.all(AppTokens.s6), child: Center(child: CircularProgressIndicator())));
    } else if (res.hasError) {
      final unavailable = res.error is ShareLinkException && (res.error! as ShareLinkException).error == ShareLinkError.unavailable;
      body = StateBlock(
        art: const ToneArt(icon: 'cloud_off', tone: NoteTone.warn),
        title: LinkShareStrings.openTitle,
        text: unavailable ? LinkShareStrings.unavailable : LinkShareStrings.failed,
        actions: [if (!unavailable) PillButton(label: LinkShareStrings.retry, expand: false, onTap: () => ref.invalidate(linkResolutionProvider(code)))],
      );
    } else {
      final r = res.requireValue;
      final (String, String, String, NoteTone)? bad = switch (r.status) {
        LinkStatus.expired => (LinkShareStrings.expiredTitle, LinkShareStrings.expiredText, 'clock', NoteTone.warn),
        LinkStatus.revoked => (LinkShareStrings.revokedTitle, LinkShareStrings.revokedText, 'lock', NoteTone.danger),
        LinkStatus.exhausted => (LinkShareStrings.exhaustedTitle, LinkShareStrings.exhaustedText, 'users', NoteTone.warn),
        LinkStatus.notFound => (LinkShareStrings.notFoundTitle, LinkShareStrings.notFoundText, 'search', NoteTone.neutral),
        LinkStatus.valid => null,
      };
      if (bad != null) {
        body = StateBlock(key: Key('link-${r.status.name}'), art: ToneArt(icon: bad.$3, tone: bad.$4), title: bad.$1, text: bad.$2);
      } else if (r.kind != kind || (kind != LinkKind.invite && kind != LinkKind.event)) {
        // Mã đúng nhưng đường dẫn sai loại (ví dụ mã sự kiện mở bằng /i/): coi như không tìm thấy, không lộ loại thật của mã.
        body = const StateBlock(key: Key('link-notFound'), art: ToneArt(icon: 'search', tone: NoteTone.neutral), title: LinkShareStrings.notFoundTitle, text: LinkShareStrings.notFoundText);
      } else {
        final isInvite = kind == LinkKind.invite;
        body = StateBlock(
          key: const Key('link-valid'),
          art: ToneArt(icon: isInvite ? 'user_plus' : 'calendar', tone: NoteTone.ok),
          title: isInvite ? LinkShareStrings.validTitleInvite : LinkShareStrings.validTitleEvent,
          text: LinkShareStrings.validText,
          actions: [
            PillButton(
              key: const Key('link-continue'),
              label: isInvite ? LinkShareStrings.viewInvite : LinkShareStrings.openEvent,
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
        title: Text(LinkShareStrings.openTitle, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)),
        leading: IconButton(tooltip: LinkShareStrings.back, icon: Icon(Icons.arrow_back, color: t.ink), onPressed: () => context.canPop() ? context.pop() : context.go('/notes')),
      ),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(AppTokens.s5), child: body)),
    );
  }
}
