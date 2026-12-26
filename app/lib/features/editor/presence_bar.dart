import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart' show ts;
import '../../core/widgets/member_widgets.dart';
import '../../data/presence/presence.dart';
import '../../data/providers/presence_providers.dart';
import '../../l10n/l10n.dart';
import '../../l10n/note_text_l10n.dart';
import 'presence_strings.dart';

/// Thanh hiện diện ở đầu ghi chú: tối đa 3 hình đại diện + "+N", chạm để xem đủ tên. Ẩn khi ngoại tuyến, chưa có cổng (release) hoặc chỉ có mình bạn.
/// Chỉ đặt bên trong ghi chú đã mở khóa nên không lộ tên người xem ở nơi chưa có quyền.
class PresenceBar extends ConsumerWidget {
  const PresenceBar({super.key, required this.noteId});
  final String noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    if (!presenceVisible(offline: offline, locked: false) || ref.watch(presenceGatewayProvider) == null) return const SizedBox.shrink();
    final viewers = ref.watch(presenceViewersProvider(noteId)).asData?.value ?? const <PresenceViewer>[];
    if (viewers.length <= 1) return const SizedBox.shrink();
    final s = summarize(viewers);
    return Semantics(
      key: const Key('presence-bar'),
      button: true,
      label: context.l10n.presenceLabelText(s, meLabel: context.edPres.me),
      hint: context.edPres.barHint,
      excludeSemantics: true, onTap: () => GoRouter.maybeOf(context)?.push('/notes/presence/$noteId'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => GoRouter.maybeOf(context)?.push('/notes/presence/$noteId'),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
          padding: const EdgeInsets.only(bottom: AppTokens.s2),
          alignment: Alignment.centerLeft,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < s.avatars.length; i++)
              Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : AppTokens.s1),
                child: DecoratedBox(
                  key: const Key('presence-bar-avatar'),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.bg, width: AppTokens.strokeStrong)),
                  child: MemberAvatar(member: s.avatars[i].member, size: AppTokens.s6),
                ),
              ),
            if (s.extra > 0) Padding(padding: const EdgeInsets.only(left: AppTokens.s2), child: Text(context.edPres.more(s.extra), key: const Key('presence-more'), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w800))),
          ]),
        ),
      ),
    );
  }
}
