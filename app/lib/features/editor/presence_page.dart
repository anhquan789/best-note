import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/role_l10n.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/member_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/presence/presence.dart';
import '../../data/providers/note_lock_providers.dart';
import '../../data/providers/presence_providers.dart';
import '../../l10n/l10n.dart';
import 'presence_strings.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-EDIT-PRESENCE (Gói WP-07, lát 3): ai đang xem ghi chú. Mặc định và nhiều người (thanh tóm tắt tối đa 3 hình + "+N", danh sách đủ tên).
/// Ngoại tuyến: không hiện ai và không báo lỗi. Release chưa có cổng thật: báo chưa khả dụng (không giả). Ghi chú đang khóa: không lộ tên.
class PresencePage extends ConsumerWidget {
  const PresencePage({super.key, required this.noteId});
  final String noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final gateway = ref.watch(presenceGatewayProvider);
    final lockSettings = ref.watch(noteLockSettingsProvider)[noteId];
    final locked = lockSettings != null && ref.watch(noteLockSessionProvider).isLocked(noteId, lockSettings);
    final viewers = ref.watch(presenceViewersProvider(noteId)).asData?.value ?? const <PresenceViewer>[];
    final show = presenceVisible(offline: offline, locked: locked);
    final s = summarize(viewers);
    final title = show && gateway != null && viewers.isNotEmpty ? context.edPres.title(viewers.length) : context.edPres.viewing;

    Widget body() {
      if (locked) return StateBlock(key: const Key('presence-locked'), art: AppIcon('lock', size: AppTokens.s8, color: t.ink3), title: context.edPres.lockedTitle, text: context.edPres.lockedText);
      if (offline) {
        return Column(children: [
          NoteBox(key: Key('presence-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.edPres.offline)),
          Padding(padding: const EdgeInsets.all(AppTokens.s8), child: AppIcon('cloud_off', size: AppTokens.s8, color: t.ink3)),
        ]);
      }
      if (gateway == null) return StateBlock(key: const Key('presence-unavailable'), art: AppIcon('info', size: AppTokens.s8, color: t.ink3), title: context.edPres.unavailableTitle, text: context.edPres.unavailableText);
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          key: const Key('presence-summary'),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
          child: Row(children: [
            for (var i = 0; i < s.avatars.length; i++)
              Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : AppTokens.s1),
                child: DecoratedBox(
                  key: const Key('presence-bar-avatar'),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.surface2, width: AppTokens.strokeStrong)),
                  child: MemberAvatar(member: s.avatars[i].member, size: AppTokens.s8),
                ),
              ),
            if (s.extra > 0) Padding(padding: const EdgeInsets.only(left: AppTokens.s2), child: Text(context.edPres.more(s.extra), key: const Key('presence-more'), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800))),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: Text(s.extra > 0 ? context.edPres.barMany(s.extra) : context.edPres.barFew, style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
          ]),
        ),
        const SizedBox(height: AppTokens.s3),
        Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (var i = 0; i < viewers.length; i++) ...[
              if (i > 0) Divider(height: 1, color: t.line),
              _Row(viewer: viewers[i]),
            ],
          ]),
        ),
      ]);
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(title: title, backLabel: context.l10n.commonBack, fallbackRoute: '/notes', children: [body()]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.viewer});
  final PresenceViewer viewer;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final typing = viewer.activity == PresenceActivity.typing;
    final state = typing ? context.edPres.typing : context.edPres.viewing;
    final name = viewer.isMe ? '${viewer.member.name} (${context.edPres.me})' : viewer.member.name;
    return Semantics(
      key: Key('presence-row-${viewer.member.id}'),
      label: context.edPres.row(name, context.l10n.roleName(viewer.member.role), state),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppTokens.touchLg + AppTokens.s2),
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
        child: Row(children: [
          MemberAvatar(member: viewer.member, size: AppTokens.touch),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
              Text('${context.l10n.roleName(viewer.member.role)} · $state', style: ts(typing ? t.success : t.ink3, AppTokens.tSm, h: 1.4)),
            ]),
          ),
        ]),
      ),
    );
  }
}
