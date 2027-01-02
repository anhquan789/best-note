import '../../core/widgets/late_toast.dart';
import '../../l10n/admin_l10n.dart';
import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../../l10n/role_l10n.dart';
import '../../core/router/guards.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/share_origin.dart';
import '../../data/providers/share_link_providers.dart' show sharePortProvider;
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/providers/workspace_admin_providers.dart' show workspacesProvider;
import '../../data/repositories/workspace_admin_repository.dart';
import 'providers.dart';
import 'widgets.dart';
import '../../core/theme/app_motion.dart';

/// SCR-WS-JOIN — lời mời tham gia bằng liên kết `/join/:token`.
/// Trạng thái: tải (khung xương), lỗi mạng (thử lại), không tìm thấy, hết hạn, thu hồi, đã là thành viên,
/// sai tài khoản, cần đăng nhập và mặc định (trượt để tham gia).
class JoinPage extends ConsumerWidget {
  const JoinPage({super.key, required this.token});
  final String token;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invite = ref.watch(inviteProvider(token));
    final offline = ref.watch(offlineProvider);
    final session = ref.read(sessionProvider.notifier);

    void toLogin() {
      session
        ..signOut(keepPending: true)
        ..pendingLocation = '/join/${Uri.encodeComponent(token)}';
      context.go('/login');
    }

    void toList() => context.canPop() ? context.pop() : context.go(ref.read(sessionProvider).workspaceChosen ? '/notes' : '/choose');

    return invite.when(
      skipLoadingOnRefresh: false,
      loading: () => const JoinShell(offline: false, body: JoinSkeleton(), onClose: null),
      error: (e, _) => JoinShell(
        offline: offline,
        onClose: toList,
        body: StateBlock(
          art: const ToneArt(icon: 'cloud_off', tone: NoteTone.warn),
          title: context.l10n.wsfInviteLoadFail,
          text: e is WorkspaceException ? context.l10n.errMsg(e.message) : context.l10n.wsfGenericError,
          actions: [
            PillButton(label: context.l10n.wsfRetry, onTap: () => ref.invalidate(inviteProvider(token))),
            PillButton(label: context.l10n.wsfBackToMyList, kind: BtnKind.text, onTap: toList),
          ],
        ),
      ),
      data: (inv) => JoinView(
        invite: inv,
        offline: offline,
        onClose: toList,
        onLogin: toLogin,
        onJoin: () async {
          await ref.read(workspaceRepositoryProvider).acceptInvite(token);
        },
        onAsk: (text, origin) async => await ref.read(sharePortProvider)?.shareText(text, origin: origin) ?? false,
        // Đổi trạng thái sớm sẽ làm guard đẩy đi ngay và bỏ lỡ màn chào mừng, nên chỉ ghi nhận khi vào app.
        onOpenNotes: () async {
          final joined = ref.read(joinedWorkspaceProvider);
          final messenger = ScaffoldMessenger.maybeOf(context);
          final l10n = context.l10n;
          if (joined != null) {
            ref.read(joinedWorkspaceProvider.notifier).set(null);
            // Chuyển sang không gian vừa tham gia; không tải được (mất mạng) thì giữ nguyên nơi đang mở.
            try {
              await ref.read(workspacesProvider.notifier).switchTo(joined);
            } on WorkspaceAdminException catch (e) {
              // Vẫn ở không gian cũ: nói rõ để người dùng không tưởng đây là không gian vừa tham gia.
              messenger?.showSnackBar(SnackBar(content: Text(l10n.wsAdminErrorText(e.error))));
            }
          }
          if (!context.mounted) return;
          session.chooseWorkspace();
          context.go('/notes');
        },
      ),
    );
  }
}

/// Khung chung: thanh tiêu đề đóng, banner ngoại tuyến, nội dung cuộn.
class JoinShell extends StatelessWidget {
  const JoinShell({super.key, required this.body, required this.offline, required this.onClose});
  final Widget body;
  final bool offline;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(children: [
          WsAppBar(title: context.l10n.wsfJoinTitle, icon: 'x', onBack: onClose ?? () {}),
          if (offline) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.wsfJoinNeedNet)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTokens.s4),
              child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: body)),
            ),
          ),
        ]),
      ),
    );
  }
}

class JoinSkeleton extends StatelessWidget {
  const JoinSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget bar(double w, double h) => Container(width: w, height: h, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.rSm)));
    return Semantics(
      label: context.l10n.wsfInviteLoading,
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppTokens.s5),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rXl)),
          child: Column(children: [
            Container(width: AppTokens.d84, height: AppTokens.d84, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.d25))),
            const SizedBox(height: AppTokens.s3),
            bar(180, 24),
            const SizedBox(height: AppTokens.s3),
            bar(140, 16),
            const SizedBox(height: AppTokens.s6),
            bar(double.infinity, 16),
            const SizedBox(height: AppTokens.s2),
            bar(double.infinity, 16),
          ]),
        ),
        const SizedBox(height: AppTokens.s6),
        Container(height: AppTokens.d64, decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.d32))),
      ]),
    );
  }
}

/// Nội dung theo dữ liệu lời mời (không phụ thuộc provider để dễ kiểm bằng golden).
class JoinView extends StatefulWidget {
  const JoinView({
    super.key,
    required this.invite,
    required this.offline,
    required this.onClose,
    required this.onLogin,
    required this.onJoin,
    required this.onOpenNotes,
    required this.onAsk,
  });
  final Invite invite;
  final bool offline;
  final VoidCallback onClose, onLogin, onOpenNotes;
  final Future<void> Function() onJoin;

  /// Mở bảng chia sẻ với lời nhắn xin lời mời mới; true chỉ khi đã chia sẻ thật.
  final Future<bool> Function(String text, Rect? origin) onAsk;

  @override
  State<JoinView> createState() => _JoinViewState();
}

class _JoinViewState extends State<JoinView> {
  bool _joining = false, _joined = false, _asked = false, _asking = false, _askFailed = false;
  String? _failure;

  Invite get inv => widget.invite;

  Future<void> _join() async {
    if (_joining || _joined) return;
    final gone = LateToast(context);
    setState(() {
      _joining = true;
      _failure = null;
    });
    try {
      await widget.onJoin();
      if (mounted) setState(() => _joined = true);
    } on WorkspaceException catch (e) {
      if (!mounted) return gone.show(gone.l10n.errMsg(e.message));
      setState(() => _failure = context.l10n.errMsg(e.message));
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  Future<void> _ask(BuildContext button) async {
    if (_asking || _asked) return;
    final text = context.l10n.wsfAskShareText, origin = shareOriginOf(button);
    setState(() {
      _asking = true;
      _askFailed = false;
    });
    var shared = false, failed = false;
    try {
      shared = await widget.onAsk(text, origin);
    } catch (_) {
      failed = true;
    }
    if (mounted) {
      setState(() {
        _asking = false;
        _asked = shared;
        _askFailed = failed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return JoinShell(offline: widget.offline && inv.status == InviteStatus.valid, onClose: widget.onClose, body: _body(context));
  }

  /// Câu có tên người mời; không biết tên thì câu trung tính.
  String _named(String Function(String name) withName, String plain) => inv.inviterName.isEmpty ? plain : withName(inv.inviterName);

  Widget _toList() => PillButton(label: context.l10n.wsfBackToMyList, kind: BtnKind.text, onTap: widget.onClose);

  Widget _askButton(String label) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Builder(
          builder: (button) => PillButton(
            label: _asked ? context.l10n.wsfAskShared : label,
            leading: _asking ? null : (_asked ? 'check' : 'mail'),
            onTap: _asked || _asking ? null : () => _ask(button),
          ),
        ),
        if (_askFailed) ...[
          const SizedBox(height: AppTokens.s2),
          Semantics(liveRegion: true, child: NoteBox(tone: NoteTone.warn, icon: 'alert', text: context.l10n.shareSendFailed)),
        ],
      ]);

  Widget _body(BuildContext context) {
    final t = context.tokens;
    switch (inv.status) {
      case InviteStatus.notFound:
        return StateBlock(
          art: const ToneArt(icon: 'link', tone: NoteTone.neutral),
          title: context.l10n.wsfInviteNotFound,
          // Máy chủ không nói lý do (sai, hết hạn, thu hồi như nhau).
          text: inv.workspaceName.isEmpty ? context.l10n.errInviteInvalid : context.l10n.wsfInviteNotFoundText,
          actions: [_toList()],
        );
      case InviteStatus.expired:
        return StateBlock(
          art: const ToneArt(icon: 'clock', tone: NoteTone.warn),
          title: context.l10n.wsfInviteExpired,
          text: _named(context.l10n.wsfInviteExpiredText, context.l10n.wsfInviteExpiredTextPlain),
          actions: [_askButton(_named(context.l10n.wsfAskNewLink, context.l10n.wsfAskNewLinkPlain)), _toList()],
        );
      case InviteStatus.revoked:
        return StateBlock(
          art: const ToneArt(icon: 'lock', tone: NoteTone.danger),
          title: context.l10n.wsfInviteRevoked,
          text: context.l10n.wsfInviteRevokedText,
          actions: [_askButton(_named(context.l10n.wsfAskNewInvite, context.l10n.wsfAskNewInvitePlain)), _toList()],
        );
      case InviteStatus.alreadyMember:
        return StateBlock(
          art: WorkspaceTile(name: inv.workspaceName, colorIndex: inv.colorIndex, size: 96),
          title: context.l10n.wsfAlreadyMember(inv.workspaceName),
          text: context.l10n.wsfAlreadyMemberText(context.l10n.roleName(inv.role)),
          actions: [PillButton(label: context.l10n.wsfOpenNotes, leading: 'notes', onTap: widget.onOpenNotes)],
        );
      case InviteStatus.wrongAccount:
        return StateBlock(
          art: const ToneArt(icon: 'user', tone: NoteTone.warn),
          title: context.l10n.wsfWrongAccount,
          text: inv.sentTo.isEmpty || inv.currentEmail.isEmpty ? context.l10n.wsfWrongAccountPlain : context.l10n.wsfWrongAccountText(inv.sentTo, inv.currentEmail),
          actions: [PillButton(label: context.l10n.wsfSwitchAccount, leading: 'login', onTap: widget.onLogin), _toList()],
        );
      case InviteStatus.valid:
      case InviteStatus.needLogin:
        if (_joined) return _success(t);
        final needLogin = inv.status == InviteStatus.needLogin;
        // Máy chủ chỉ cho xem lời mời sau khi đăng nhập: chưa đăng nhập thì không có gì để vẽ thẻ.
        if (needLogin && inv.workspaceName.isEmpty) {
          return StateBlock(
            art: const ToneArt(icon: 'user', tone: NoteTone.neutral),
            title: context.l10n.wsfLoginToSee,
            text: context.l10n.wsfLoginToSeeText,
            actions: [PillButton(label: context.l10n.wsfLogin, leading: 'login', onTap: widget.onLogin), _toList()],
          );
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (needLogin) _flow(t),
          _Ticket(invite: inv),
          const SizedBox(height: AppTokens.s6),
          if (needLogin) ...[
            PillButton(label: context.l10n.wsfContinueGoogle, onTap: widget.onLogin),
            const SizedBox(height: AppTokens.s3),
            PillButton(label: context.l10n.wsfContinueApple, kind: BtnKind.outline, onTap: widget.onLogin),
            const SizedBox(height: AppTokens.s3),
            Text(context.l10n.wsfAfterLogin, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tSm)),
          ] else ...[
            if (_failure != null) ...[NoteBox(tone: NoteTone.danger, icon: 'alert', text: _failure!), const SizedBox(height: AppTokens.s3)],
            SlideToJoin(
              label: widget.offline ? context.l10n.wsfJoinNeedNet : context.l10n.wsfSlideToJoinName(inv.workspaceName),
              enabled: !widget.offline && !_joining,
              onComplete: _join,
            ),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.wsfSlideAltHint, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tXs)),
          ],
        ]);
    }
  }

  Widget _flow(AppTokens t) {
    Widget chip(String s, bool on) => Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.s1),
          decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Text(s, style: ts(on ? t.primary : t.ink3, AppTokens.tXs, w: FontWeight.w700)),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.s4),
      child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 8, children: [
        chip(context.l10n.wsfStepSignIn, true),
        AppIcon.sm('chevron_r', color: t.ink3),
        chip('2 · Tham gia', false),
      ]),
    );
  }

  Widget _success(AppTokens t) => StateBlock(
        art: const ToneArt(icon: 'check', tone: NoteTone.ok, size: 112),
        title: context.l10n.wsfWelcomeTo(inv.workspaceName),
        text: inv.inviterName.isEmpty ? context.l10n.wsfJoinedPlain(context.l10n.roleName(inv.role)) : context.l10n.wsfJoinedText(context.l10n.roleName(inv.role), inv.inviterName),
        actions: [PillButton(label: context.l10n.wsfOpenNotes, leading: 'notes', onTap: widget.onOpenNotes)],
      );
}

/// Thẻ lời mời có đường xé giữa (`.jn-ticket`).
class _Ticket extends StatelessWidget {
  const _Ticket({required this.invite});
  final Invite invite;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (yes, no) = context.l10n.roleAbilities(invite.role);
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppTokens.rXl), boxShadow: t.elev2),
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppTokens.s5),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTokens.rXl)),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [t.primarySoft, t.surface], stops: const [0, .9]),
          ),
          child: Column(children: [
            WorkspaceTile(name: invite.workspaceName, colorIndex: invite.colorIndex, size: 84),
            const SizedBox(height: AppTokens.s3),
            Text(invite.workspaceName, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
            // Chỉ vẽ những gì biết thật (máy chủ chỉ trả tên và vai).
            if (invite.inviterName.isNotEmpty) ...[
              const SizedBox(height: AppTokens.s3),
              Text(context.l10n.wsfInvitedYou(invite.inviterName), textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tSm)),
            ],
            if (invite.memberCount > 0) ...[
              const SizedBox(height: AppTokens.s2),
              Text(context.l10n.wsfMemberCount(invite.memberCount), style: ts(t.ink3, AppTokens.tXs)),
            ],
          ]),
        ),
        Container(
          height: AppTokens.d20,
          color: t.surface,
          child: Row(children: [
            Container(width: AppTokens.d10, height: AppTokens.d20, decoration: BoxDecoration(color: t.bg, borderRadius: const BorderRadius.horizontal(right: Radius.circular(AppTokens.d10)))),
            Expanded(child: LayoutBuilder(builder: (_, c) => Row(children: [for (var i = 0; i < (c.maxWidth / 10).floor(); i++) Expanded(child: Center(child: Container(height: AppTokens.sHalf, width: AppTokens.d5, color: t.line)))]))),
            Container(width: AppTokens.d10, height: AppTokens.d20, decoration: BoxDecoration(color: t.bg, borderRadius: const BorderRadius.horizontal(left: Radius.circular(AppTokens.d10)))),
          ]),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppTokens.s5),
          decoration: BoxDecoration(color: t.surface, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppTokens.rXl))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.l10n.wsfJoinAsRole, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .7)),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.roleName(invite.role), style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.roleDescription(invite.role), style: ts(t.ink2, AppTokens.tSm)),
            const SizedBox(height: AppTokens.s2),
            for (final s in yes) _pt(t, 'check', s, t.success, t.ink),
            for (final s in no) _pt(t, 'lock', s, t.ink3, t.ink3),
            const SizedBox(height: AppTokens.s2),
            if (invite.inviterName.isNotEmpty) Row(children: [
              AppIcon.sm('clock', color: t.ink3),
              const SizedBox(width: AppTokens.s1h),
              Expanded(child: Text(context.l10n.wsfLinkValid6, style: ts(t.ink3, AppTokens.tXs))),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _pt(AppTokens t, String icon, String s, Color ic, Color tx) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: AppTokens.dPx), child: AppIcon.sm(icon, color: ic)),
          const SizedBox(width: AppTokens.s2),
          Expanded(child: Text(s, style: ts(tx, AppTokens.tSm))),
        ]),
      );
}

/// Thanh trượt để tham gia (`.jn-track`): kéo nút tròn sang phải hoặc chạm vào nút.
class SlideToJoin extends StatefulWidget {
  const SlideToJoin({super.key, required this.label, required this.enabled, required this.onComplete});
  final String label;
  final bool enabled;
  final VoidCallback onComplete;

  @override
  State<SlideToJoin> createState() => _SlideToJoinState();
}

class _SlideToJoinState extends State<SlideToJoin> {
  static const _thumb = 56.0, _pad = 4.0;
  double _x = 0;
  bool _drag = false;

  void _end(double max) {
    _drag = false;
    if (_x > max * .85) {
      setState(() => _x = max);
      widget.onComplete();
      Future<void>.delayed(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => _x = 0);
      });
    } else {
      setState(() => _x = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Opacity(
      opacity: widget.enabled ? 1 : .55,
      child: LayoutBuilder(builder: (context, c) {
        final max = c.maxWidth - _thumb - _pad * 2;
        return Container(
          height: AppTokens.d64,
          decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.d32)),
          clipBehavior: Clip.antiAlias,
          child: Stack(children: [
            Positioned(left: 0, top: 0, bottom: 0, width: _x + _thumb / 2 + _pad + 28, child: ColoredBox(color: t.primarySoft)),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.d72),
                child: Center(
                  child: Opacity(
                    opacity: 1 - (_x / (max * .6)).clamp(0, 1),
                    child: Text(widget.label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
                  ),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: _drag ? Duration.zero : context.motion.slow,
              curve: AppMotion.spring,
              left: _pad + _x,
              top: _pad,
              child: Semantics(
                button: true,
                enabled: widget.enabled,
                label: context.l10n.wsfSlideOrTap,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.enabled ? widget.onComplete : null,
                  onHorizontalDragStart: widget.enabled ? (_) => setState(() => _drag = true) : null,
                  onHorizontalDragUpdate: widget.enabled ? (d) => setState(() => _x = (_x + d.delta.dx).clamp(0, max)) : null,
                  onHorizontalDragEnd: widget.enabled ? (_) => _end(max) : null,
                  child: Container(
                    width: _thumb,
                    height: _thumb,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle, boxShadow: t.elev2),
                    child: AppIcon('arrow_right', color: t.primaryInk),
                  ),
                ),
              ),
            ),
          ]),
        );
      }),
    );
  }
}
