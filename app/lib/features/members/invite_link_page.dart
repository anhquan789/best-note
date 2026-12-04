import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/link_preview.dart';
import '../../core/widgets/link_share_strings.dart';
import '../../core/widgets/member_widgets.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/providers/share_link_providers.dart';
import '../../data/providers/share_providers.dart';
import '../../data/share/share_links.dart';

/// SCR-SHARE-INVITE — gửi liên kết mời qua Zalo/LINE: vai trò khi vào (không có Quản trị viên), hạn dùng, lời nhắn không nêu tên không gian,
/// sao chép/gửi, thẻ xem trước chung, quản lý và thu hồi. Chỉ Chủ sở hữu/Quản trị viên; cần mạng. Liên kết chỉ hiện MỘT LẦN lúc tạo.
class InviteLinkPage extends ConsumerStatefulWidget {
  const InviteLinkPage({super.key});

  @override
  ConsumerState<InviteLinkPage> createState() => _InviteLinkPageState();
}

class _InviteLinkPageState extends ConsumerState<InviteLinkPage> {
  var _role = WorkspaceRole.editor;
  var _ttl = LinkTtl.week;
  final _msg = TextEditingController();
  String? _url, _error;
  var _busy = false;

  @override
  void dispose() {
    _msg.dispose();
    super.dispose();
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  String _errorText(ShareLinkError e) => switch (e) {
        ShareLinkError.unavailable => LinkShareStrings.unavailable,
        ShareLinkError.forbidden => LinkShareStrings.forbidden,
        ShareLinkError.needsNetwork => LinkShareStrings.needNet,
        ShareLinkError.messageLeaks => LinkShareStrings.messageLeaks,
        ShareLinkError.failed => LinkShareStrings.failed,
      };

  Future<void> _create() async {
    final host = ref.read(shareHostProvider);
    if (host == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final issued = await ref.read(inviteLinksProvider.notifier).create(role: _role, ttl: _ttl, message: _msg.text);
      if (mounted) setState(() => _url = linkUrl(LinkKind.invite, host, issued.token));
    } on ShareLinkException catch (e) {
      if (mounted) setState(() => _error = _errorText(e.error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final host = ref.watch(shareHostProvider);
    final port = ref.watch(sharePortProvider);
    final links = ref.watch(inviteLinksProvider);
    final workspace = ref.watch(currentWorkspaceNameProvider);
    final ttlLabels = {LinkTtl.day: LinkShareStrings.ttlDay, LinkTtl.week: LinkShareStrings.ttlWeek, LinkTtl.month: LinkShareStrings.ttlMonth};
    final available = ref.watch(shareLinkGatewayProvider) != null;

    final List<Widget> body;
    if (!role.canAdmin) {
      body = [
        const NoteBox(key: Key('only-admin'), icon: 'lock', text: LinkShareStrings.onlyAdmin),
        const SizedBox(height: AppTokens.s2),
        Text(LinkShareStrings.onlyAdminHint, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
        const SizedBox(height: AppTokens.s3),
        PillButton(label: LinkShareStrings.viewMembers, kind: BtnKind.tonal, onTap: () => context.canPop() ? context.pop() : context.go('/settings/members')),
      ];
    } else if (!available || host == null) {
      body = [const NoteBox(key: Key('invite-unavailable'), tone: NoteTone.warn, icon: 'cloud_off', text: LinkShareStrings.unavailable)];
    } else {
      body = [
        Text(workspace, style: ts(t.ink3, AppTokens.tSm, w: FontWeight.w700)),
        Semantics(header: true, child: Text(LinkShareStrings.inviteHeadline, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
        const SizedBox(height: AppTokens.s4),
        Text(LinkShareStrings.roleLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s2),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          for (final r in inviteLinkRoles) KeyedSubtree(key: Key('role-${r.name}'), child: RoleFilterChip(label: r.label, selected: _role == r, onTap: () => setState(() => _role = r))),
        ]),
        const SizedBox(height: AppTokens.s2),
        Text(LinkShareStrings.roleNoAdmin, key: const Key('no-admin-note'), style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
        const SizedBox(height: AppTokens.s4),
        Text(LinkShareStrings.ttlLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s2),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          for (final l in LinkTtl.values) KeyedSubtree(key: Key('ttl-${l.name}'), child: RoleFilterChip(label: ttlLabels[l]!, selected: _ttl == l, onTap: () => setState(() => _ttl = l))),
        ]),
        const SizedBox(height: AppTokens.s4),
        Text(LinkShareStrings.messageLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s1),
        Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line, width: AppTokens.strokeStrong)),
          child: TextField(key: const Key('invite-message'), controller: _msg, maxLength: 140, style: ts(t.ink, AppTokens.tBody), decoration: const InputDecoration.collapsed(hintText: LinkShareStrings.messageHint)),
        ),
        const SizedBox(height: AppTokens.s1),
        Text(LinkShareStrings.messageNoName, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
        const SizedBox(height: AppTokens.s3),
        if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s2), child: NoteBox(key: const Key('invite-error'), tone: NoteTone.warn, icon: 'alert', text: _error!)),
        if (_url == null)
          KeyedSubtree(key: const Key('invite-create'), child: PillButton(label: LinkShareStrings.createLink, leading: 'link', onTap: _busy ? null : _create))
        else ...[
          Container(padding: const EdgeInsets.all(AppTokens.s3), decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: Text(_url!, key: const Key('invite-url'), style: ts(t.ink, AppTokens.tSm, h: 1.4))),
          const SizedBox(height: AppTokens.s1),
          Text(LinkShareStrings.shownOnce, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s2),
          Row(children: [
            Expanded(
              child: KeyedSubtree(
                key: const Key('invite-copy'),
                child: PillButton(
                  label: LinkShareStrings.copy,
                  kind: BtnKind.tonal,
                  leading: 'copy',
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: _url!));
                    if (mounted) _toast(LinkShareStrings.copied);
                  },
                ),
              ),
            ),
            if (port != null) ...[
              const SizedBox(width: AppTokens.s2),
              Expanded(child: KeyedSubtree(key: const Key('invite-send'), child: PillButton(label: LinkShareStrings.sendLink, leading: 'share', onTap: () => port.shareText(_msg.text.trim().isEmpty ? _url! : '${_msg.text.trim()}\n$_url')))),
            ],
          ]),
        ],
        const SizedBox(height: AppTokens.s2),
        Text(LinkShareStrings.forwardedHint, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
        PillButton(key: const Key('invite-preview'), label: LinkShareStrings.whatNonUsersSee, kind: BtnKind.text, expand: false, onTap: () => showLinkPreviewSheet(context, host: host)),
        const SizedBox(height: AppTokens.s3),
        Text(LinkShareStrings.manage.toUpperCase(), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6)),
        const SizedBox(height: AppTokens.s2),
        if (links.asData?.value.isEmpty ?? true)
          Text(LinkShareStrings.noLinks, key: const Key('no-links'), style: ts(t.ink3, AppTokens.tSm))
        else
          for (final r in links.requireValue)
            Container(
              key: Key('link-${r.id}'),
              margin: const EdgeInsets.only(bottom: AppTokens.s2),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
              constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
              child: Row(children: [
                Expanded(child: Text('${r.role?.label ?? ''} · …${r.tokenHash.substring(0, 4)}', style: ts(t.ink, AppTokens.tSm, w: FontWeight.w600))),
                if (r.revokedAtUtc != null)
                  Text(LinkShareStrings.revoked, key: Key('revoked-${r.id}'), style: ts(t.ink3, AppTokens.tSm))
                else
                  KeyedSubtree(
                    key: Key('revoke-${r.id}'),
                    child: PillButton(
                      label: LinkShareStrings.revoke,
                      kind: BtnKind.dangerSoft,
                      expand: false,
                      small: true,
                      onTap: () async {
                        try {
                          await ref.read(inviteLinksProvider.notifier).revoke(r.id);
                        } on ShareLinkException catch (e) {
                          if (mounted) _toast(_errorText(e.error));
                        }
                      },
                    ),
                  ),
              ]),
            ),
      ];
    }
    return Material(type: MaterialType.transparency, child: SubpageScaffold(title: LinkShareStrings.inviteTitle, backLabel: LinkShareStrings.back, fallbackRoute: '/settings/members', children: body));
  }
}
