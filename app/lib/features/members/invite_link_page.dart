import '../../core/widgets/late_toast.dart';
import '../../core/widgets/busy_lock.dart';
import '../../l10n/role_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/env/app_env.dart';
import '../../core/env/app_link.dart';
import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/link_preview.dart';
import '../../core/widgets/member_widgets.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/providers/share_link_providers.dart';
import '../../data/providers/share_providers.dart';
import '../../data/share/share_links.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/send_button.dart';
import '../../l10n/app_localizations.dart';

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

  String _errorText(ShareLinkError e, [AppLocalizations? strings]) => switch (e) {
        ShareLinkError.unavailable => (strings ?? context.l10n).linkShareUnavailable,
        ShareLinkError.forbidden => (strings ?? context.l10n).linkShareForbidden,
        ShareLinkError.needsNetwork => (strings ?? context.l10n).linkShareNeedNet,
        ShareLinkError.messageLeaks => (strings ?? context.l10n).linkShareMessageLeaks,
        ShareLinkError.failed => (strings ?? context.l10n).linkShareFailed,
        ShareLinkError.limitReached => (strings ?? context.l10n).linkShareLimit,
        ShareLinkError.pendingDeletion => (strings ?? context.l10n).wsAdminErrPendingDeletion,
      };

  Future<void> _create() async {
    final host = ref.read(shareHostProvider);
    final code = ref.read(inviteUsesCodeProvider);
    if (host == null && !code) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final gone = LateToast(context);
    try {
      final issued = await ref.read(inviteLinksProvider.notifier).create(role: _role, ttl: _ttl, message: _msg.text);
      if (mounted) setState(() => _url = code ? issued.token : linkUrl(LinkKind.invite, host!, issued.token));
    } on ShareLinkException catch (e) {
      if (!mounted) return gone.show(_errorText(e.error, gone.l10n));
      setState(() => _error = _errorText(e.error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Nội dung gửi kèm liên kết: lời nhắn của người mời (không nêu tên không gian) hoặc câu chung.
  String _linkShareText(BuildContext context) {
    final link = inviteLink(ref.read(appEnvProvider), _url!), note = _msg.text.trim();
    return '${note.isEmpty ? context.l10n.inviteLinkShareText(ref.read(appEnvProvider).appName) : note}\n$link';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final host = ref.watch(shareHostProvider);
    final port = ref.watch(sharePortProvider);
    final links = ref.watch(inviteLinksProvider);
    final workspace = ref.watch(currentWorkspaceNameProvider);
    final ttlLabels = {LinkTtl.day: context.l10n.linkShareTtlDay, LinkTtl.week: context.l10n.linkShareTtlWeek, LinkTtl.month: context.l10n.linkShareTtlMonth};
    final available = ref.watch(inviteLinkGatewayProvider) != null;
    final code = ref.watch(inviteUsesCodeProvider);

    final List<Widget> body;
    if (!role.canAdmin) {
      body = [
        NoteBox(key: Key('only-admin'), icon: 'lock', text: context.l10n.linkShareOnlyAdmin),
        const SizedBox(height: AppTokens.s2),
        Text(context.l10n.linkShareOnlyAdminHint, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
        const SizedBox(height: AppTokens.s3),
        PillButton(label: context.l10n.linkShareViewMembers, kind: BtnKind.tonal, onTap: () => context.canPop() ? context.pop() : context.go('/settings/members')),
      ];
    } else if (!available || (host == null && !code)) {
      body = [NoteBox(key: Key('invite-unavailable'), tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.linkShareUnavailable)];
    } else {
      body = [
        Text(workspace, style: ts(t.ink3, AppTokens.tSm, w: FontWeight.w700)),
        Semantics(header: true, child: Text(code ? context.l10n.inviteCodeHeadline : context.l10n.linkShareInviteHeadline, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
        const SizedBox(height: AppTokens.s4),
        BusyLock(
          busy: _busy,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(context.l10n.linkShareRoleLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final r in inviteLinkRoles) KeyedSubtree(key: Key('role-${r.name}'), child: RoleFilterChip(label: context.l10n.roleName(r), selected: _role == r, onTap: () => setState(() => _role = r))),
          ]),
          const SizedBox(height: AppTokens.s2),
          Text(code ? context.l10n.linkShareRoleNoAdminCode : context.l10n.linkShareRoleNoAdmin, key: const Key('no-admin-note'), style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s4),
          Text(context.l10n.linkShareTtlLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final l in LinkTtl.values) KeyedSubtree(key: Key('ttl-${l.name}'), child: RoleFilterChip(label: ttlLabels[l]!, selected: _ttl == l, onTap: () => setState(() => _ttl = l))),
          ]),
          const SizedBox(height: AppTokens.s4),
          Text(context.l10n.linkShareMessageLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
          const SizedBox(height: AppTokens.s1),
          Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line, width: AppTokens.strokeStrong)),
            child: TextField(key: const Key('invite-message'), readOnly: _busy, controller: _msg, maxLength: 140, style: ts(t.ink, AppTokens.tBody), decoration: InputDecoration.collapsed(hintText: context.l10n.linkShareMessageHint)),
          ),
          ]),
        ),
        const SizedBox(height: AppTokens.s1),
        Text(code ? context.l10n.linkShareMessageNoNameCode : context.l10n.linkShareMessageNoName, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
        const SizedBox(height: AppTokens.s3),
        if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s2), child: NoteBox(key: const Key('invite-error'), tone: NoteTone.warn, icon: 'alert', text: _error!)),
        if (_url == null)
          KeyedSubtree(key: const Key('invite-create'), child: PillButton(label: code ? context.l10n.inviteCodeCreate : context.l10n.linkShareCreateLink, leading: 'link', onTap: _busy ? null : _create))
        else ...[
          Container(padding: const EdgeInsets.all(AppTokens.s3), decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: Text(_url!, key: const Key('invite-url'), style: ts(t.ink, AppTokens.tSm, h: 1.4))),
          const SizedBox(height: AppTokens.s1),
          Text(code ? context.l10n.inviteCodeShownOnce : context.l10n.linkShareShownOnce, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s2),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: KeyedSubtree(
                key: const Key('invite-copy'),
                child: PillButton(
                  label: code ? context.l10n.inviteCodeCopy : context.l10n.linkShareCopy,
                  kind: BtnKind.tonal,
                  leading: 'copy',
                  onTap: () async {
                    final copiedText = code ? context.l10n.inviteCodeCopied : context.l10n.linkShareCopied;
                    await Clipboard.setData(ClipboardData(text: _url!));
                    if (mounted) _toast(copiedText);
                  },
                ),
              ),
            ),
            if (port != null) ...[
              const SizedBox(width: AppTokens.s2),
              Expanded(child: KeyedSubtree(key: const Key('invite-send'), child: SendButton(label: code ? context.l10n.inviteCodeSend : context.l10n.linkShareSendLink, text: () => _msg.text.trim().isEmpty ? _url! : '${_msg.text.trim()}\n$_url'))),
            ],
          ]),
        ],
        // Mời bằng mã (cloud): ngoài mã nhập tay còn có liên kết scheme riêng của app, mở thẳng màn xem trước lời mời.
        if (code && _url != null) ...[
          const SizedBox(height: AppTokens.s3),
          Text(context.l10n.inviteLinkHint, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s1),
          Container(padding: const EdgeInsets.all(AppTokens.s3), decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: Text(inviteLink(ref.watch(appEnvProvider), _url!), key: const Key('invite-link-url'), style: ts(t.ink2, AppTokens.tSm))),
          const SizedBox(height: AppTokens.s2),
          // Xếp dọc: xếp ngang thì "Sao chép liên kết" xuống hai dòng và hai nút lệch chiều cao.
          KeyedSubtree(
            key: const Key('invite-copy-link'),
            child: PillButton(
              label: context.l10n.inviteLinkCopy,
              kind: BtnKind.tonal,
              leading: 'copy',
              onTap: () async {
                final copiedText = context.l10n.inviteLinkCopied;
                await Clipboard.setData(ClipboardData(text: inviteLink(ref.read(appEnvProvider), _url!)));
                if (mounted) _toast(copiedText);
              },
            ),
          ),
          if (port != null) ...[
            const SizedBox(height: AppTokens.s2),
            KeyedSubtree(
              key: const Key('invite-send-link'),
              child: SendButton(label: context.l10n.inviteLinkSend, text: () => _linkShareText(context)),
            ),
          ],
        ],
        const SizedBox(height: AppTokens.s2),
        // Xem trước thẻ trong chat chỉ có nghĩa với liên kết (cần tên miền).
        if (!code && host != null) ...[
          Text(context.l10n.linkShareForwardedHint, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          PillButton(key: const Key('invite-preview'), label: context.l10n.linkShareWhatNonUsersSee, kind: BtnKind.text, expand: false, onTap: () => showLinkPreviewSheet(context, host: host)),
        ],
        const SizedBox(height: AppTokens.s3),
        Text((code ? context.l10n.inviteCodeManage : context.l10n.linkShareManage).toUpperCase(), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6)),
        const SizedBox(height: AppTokens.s2),
        if (links.asData?.value.isEmpty ?? true)
          Text(context.l10n.linkShareNoLinks, key: const Key('no-links'), style: ts(t.ink3, AppTokens.tSm))
        else
          for (final r in links.requireValue)
            Container(
              key: Key('link-${r.id}'),
              margin: const EdgeInsets.only(bottom: AppTokens.s2),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
              constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
              child: Row(children: [
                Expanded(child: Text('${r.role == null ? '' : context.l10n.roleName(r.role!)} · …${r.tokenHash.substring(0, 4)}', style: ts(t.ink, AppTokens.tSm, w: FontWeight.w600))),
                if (r.revokedAtUtc != null)
                  Text(context.l10n.linkShareRevoked, key: Key('revoked-${r.id}'), style: ts(t.ink3, AppTokens.tSm))
                else
                  KeyedSubtree(
                    key: Key('revoke-${r.id}'),
                    child: PillButton(
                      label: context.l10n.linkShareRevoke,
                      kind: BtnKind.dangerSoft,
                      expand: false,
                      small: true,
                      onTap: () async {
                        final gone = LateToast(context);
                        try {
                          await ref.read(inviteLinksProvider.notifier).revoke(r.id);
                        } on ShareLinkException catch (e) {
                          mounted ? _toast(_errorText(e.error)) : gone.show(_errorText(e.error, gone.l10n));
                        }
                      },
                    ),
                  ),
              ]),
            ),
      ];
    }
    return Scaffold(backgroundColor: t.bg, body: SubpageScaffold(title: code ? context.l10n.inviteCodeTitle : context.l10n.linkShareInviteTitle, backLabel: context.l10n.linkShareBack, fallbackRoute: '/settings/members', children: body));
  }
}
