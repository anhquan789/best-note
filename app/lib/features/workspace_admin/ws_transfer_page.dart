import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/member_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/providers/members_providers.dart';
import '../../data/workspace/danger_policy.dart';
import 'ws_danger_widgets.dart';
import '../../l10n/l10n.dart';

/// SCR-WS-TRANSFER (Gói WP-13) — chọn thành viên sẽ nhận quyền chủ sở hữu. Chỉ Chủ sở hữu; người nhận phải là thành viên khác.
class WsTransferPage extends ConsumerWidget {
  const WsTransferPage({super.key, this.then});

  /// Màn quay về sau khi chuyển xong (mở từ luồng xóa tài khoản); null = Cài đặt không gian.
  final String? then;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final meId = ref.watch(meIdProvider);
    final members = ref.watch(membersProvider);
    final cands = transferCandidates(members.asData?.value ?? const [], meId);
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(
        title: context.l10n.wsDangerTransferTitle,
        backLabel: context.l10n.wsDangerBack,
        fallbackRoute: '/settings/workspace',
        children: [
          if (!canUseDanger(role))
            DangerNote(noteKey: 'danger-forbidden', text: context.l10n.wsDangerForbidden)
          else ...[
            if (offline) DangerNote(noteKey: 'danger-offline', text: context.l10n.wsDangerOffline, icon: 'cloud_off'),
            Text(context.l10n.wsDangerTransferLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            const SizedBox(height: AppTokens.s4),
            if (members.hasValue && cands.isEmpty)
              KeyedSubtree(
                key: const Key('transfer-empty'),
                child: StateBlock(
                  art: const ToneArt(icon: 'users', tone: NoteTone.neutral),
                  title: context.l10n.wsDangerTransferEmpty,
                  text: context.l10n.wsDangerTransferEmptyText,
                  actions: [PillButton(label: context.l10n.wsDangerInviteCta, kind: BtnKind.tonal, onTap: () => context.push('/settings/members'))],
                ),
              )
            else
              Container(
                decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
                child: Column(children: [
                  for (var i = 0; i < cands.length; i++) ...[
                    if (i > 0) Divider(height: 1, color: t.line),
                    InkWell(
                      key: Key('transfer-cand-${cands[i].id}'),
                      onTap: () => context.push('/settings/workspace/transfer/confirm?to=${Uri.encodeQueryComponent(cands[i].id)}${then == null ? '' : '&then=${Uri.encodeQueryComponent(then!)}'}'),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
                        child: Row(children: [
                          MemberAvatar(member: cands[i]),
                          const SizedBox(width: AppTokens.s3),
                          Expanded(child: Text(cands[i].name, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3))),
                          RoleChip(role: cands[i].role),
                        ]),
                      ),
                    ),
                  ],
                ]),
              ),
          ],
        ],
      ),
    );
  }
}
