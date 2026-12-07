import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/guards.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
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
          title: 'Không tải được lời mời',
          text: e is WorkspaceException ? e.message : 'Đã có lỗi xảy ra. Thử lại sau.',
          actions: [
            PillButton(label: 'Thử lại', onTap: () => ref.invalidate(inviteProvider(token))),
            PillButton(label: 'Về danh sách của tôi', kind: BtnKind.text, onTap: toList),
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
        // Đổi trạng thái sớm sẽ làm guard đẩy đi ngay và bỏ lỡ màn chào mừng, nên chỉ ghi nhận khi vào app.
        onOpenNotes: () {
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
          WsAppBar(title: 'Lời mời tham gia', icon: 'x', onBack: onClose ?? () {}),
          if (offline) const Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: 'Cần có mạng để tham gia')),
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
      label: 'Đang tải lời mời',
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppTokens.s5),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rXl)),
          child: Column(children: [
            Container(width: 84, height: 84, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.d25))),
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
        Container(height: 64, decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.d32))),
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
  });
  final Invite invite;
  final bool offline;
  final VoidCallback onClose, onLogin, onOpenNotes;
  final Future<void> Function() onJoin;

  @override
  State<JoinView> createState() => _JoinViewState();
}

class _JoinViewState extends State<JoinView> {
  bool _joining = false, _joined = false, _asked = false, _asking = false;
  String? _failure;

  Invite get inv => widget.invite;

  Future<void> _join() async {
    if (_joining || _joined) return;
    setState(() {
      _joining = true;
      _failure = null;
    });
    try {
      await widget.onJoin();
      if (mounted) setState(() => _joined = true);
    } on WorkspaceException catch (e) {
      if (mounted) setState(() => _failure = e.message);
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  Future<void> _ask() async {
    if (_asking || _asked) return;
    setState(() => _asking = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() {
        _asking = false;
        _asked = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return JoinShell(offline: widget.offline && inv.status == InviteStatus.valid, onClose: widget.onClose, body: _body(context));
  }

  Widget _toList() => PillButton(label: 'Về danh sách của tôi', kind: BtnKind.text, onTap: widget.onClose);

  Widget _askButton(String label) => PillButton(
        label: _asked ? 'Đã nhắn ${inv.inviterName}' : label,
        leading: _asking ? null : (_asked ? 'check' : 'mail'),
        onTap: _asked || _asking ? null : _ask,
      );

  Widget _body(BuildContext context) {
    final t = context.tokens;
    switch (inv.status) {
      case InviteStatus.notFound:
        return StateBlock(
          art: const ToneArt(icon: 'link', tone: NoteTone.neutral),
          title: 'Không tìm thấy lời mời',
          text: 'Liên kết này không đúng hoặc đã bị xóa. Hãy kiểm tra lại với người đã gửi cho bạn.',
          actions: [_toList()],
        );
      case InviteStatus.expired:
        return StateBlock(
          art: const ToneArt(icon: 'clock', tone: NoteTone.warn),
          title: 'Liên kết đã hết hạn',
          text: 'Liên kết mời này hết hạn cách đây 2 ngày. Hãy xin ${inv.inviterName} một liên kết mới.',
          actions: [_askButton('Nhắn ${inv.inviterName} xin liên kết mới'), _toList()],
        );
      case InviteStatus.revoked:
        return StateBlock(
          art: const ToneArt(icon: 'lock', tone: NoteTone.danger),
          title: 'Liên kết không còn hiệu lực',
          text: 'Quản trị viên đã thu hồi liên kết này. Bạn chưa thể tham gia bằng nó.',
          actions: [_askButton('Nhắn ${inv.inviterName} xin lời mời mới'), _toList()],
        );
      case InviteStatus.alreadyMember:
        return StateBlock(
          art: WorkspaceTile(name: inv.workspaceName, colorIndex: inv.colorIndex, size: 96),
          title: 'Bạn đã ở trong ${inv.workspaceName}',
          text: 'Vai trò hiện tại của bạn: ${inv.role.label}. Không cần dùng lời mời này nữa.',
          actions: [PillButton(label: 'Mở ghi chú', leading: 'notes', onTap: widget.onOpenNotes)],
        );
      case InviteStatus.wrongAccount:
        return StateBlock(
          art: const ToneArt(icon: 'user', tone: NoteTone.warn),
          title: 'Lời mời này dành cho tài khoản khác',
          text: 'Lời mời gửi tới ${inv.sentTo}, còn bạn đang đăng nhập bằng ${inv.currentEmail}. Hãy đăng nhập đúng tài khoản.',
          actions: [PillButton(label: 'Đổi tài khoản', leading: 'login', onTap: widget.onLogin), _toList()],
        );
      case InviteStatus.valid:
      case InviteStatus.needLogin:
        if (_joined) return _success(t);
        final needLogin = inv.status == InviteStatus.needLogin;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (needLogin) _flow(t),
          _Ticket(invite: inv),
          const SizedBox(height: AppTokens.s6),
          if (needLogin) ...[
            PillButton(label: 'Tiếp tục với Google', onTap: widget.onLogin),
            const SizedBox(height: AppTokens.s3),
            PillButton(label: 'Tiếp tục với Apple', kind: BtnKind.outline, onTap: widget.onLogin),
            const SizedBox(height: AppTokens.s3),
            Text('Đăng nhập xong, bạn quay lại đúng lời mời này.', textAlign: TextAlign.center, style: ts(t.ink3, 14)),
          ] else ...[
            if (_failure != null) ...[NoteBox(tone: NoteTone.danger, icon: 'alert', text: _failure!), const SizedBox(height: AppTokens.s3)],
            SlideToJoin(
              label: widget.offline ? 'Cần có mạng để tham gia' : 'Trượt để tham gia ${inv.workspaceName}',
              enabled: !widget.offline && !_joining,
              onComplete: _join,
            ),
            const SizedBox(height: AppTokens.s2),
            Text('Có thể chạm vào nút tròn thay vì trượt.', textAlign: TextAlign.center, style: ts(t.ink3, 12)),
          ],
        ]);
    }
  }

  Widget _flow(AppTokens t) {
    Widget chip(String s, bool on) => Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.s1),
          decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Text(s, style: ts(on ? t.primary : t.ink3, 12, w: FontWeight.w700)),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.s4),
      child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 8, children: [
        chip('1 · Đăng nhập', true),
        AppIcon.sm('chevron_r', color: t.ink3),
        chip('2 · Tham gia', false),
      ]),
    );
  }

  Widget _success(AppTokens t) => StateBlock(
        art: const ToneArt(icon: 'check', tone: NoteTone.ok, size: 112),
        title: 'Chào mừng đến ${inv.workspaceName}!',
        text: 'Bạn là ${inv.role.label}. ${inv.inviterName} đã được báo là bạn vào.',
        actions: [PillButton(label: 'Mở ghi chú', leading: 'notes', onTap: widget.onOpenNotes)],
      );
}

/// Thẻ lời mời có đường xé giữa (`.jn-ticket`).
class _Ticket extends StatelessWidget {
  const _Ticket({required this.invite});
  final Invite invite;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (yes, no) = invite.role.abilities;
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
            Text(invite.workspaceName, textAlign: TextAlign.center, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.25)),
            const SizedBox(height: AppTokens.s3),
            Text('${invite.inviterName} đã mời bạn', textAlign: TextAlign.center, style: ts(t.ink2, 14)),
            const SizedBox(height: AppTokens.s2),
            Text('${invite.memberCount} thành viên', style: ts(t.ink3, 12)),
          ]),
        ),
        Container(
          height: 20,
          color: t.surface,
          child: Row(children: [
            Container(width: 10, height: 20, decoration: BoxDecoration(color: t.bg, borderRadius: const BorderRadius.horizontal(right: Radius.circular(AppTokens.d10)))),
            Expanded(child: LayoutBuilder(builder: (_, c) => Row(children: [for (var i = 0; i < (c.maxWidth / 10).floor(); i++) Expanded(child: Center(child: Container(height: 2, width: 5, color: t.line)))]))),
            Container(width: 10, height: 20, decoration: BoxDecoration(color: t.bg, borderRadius: const BorderRadius.horizontal(left: Radius.circular(AppTokens.d10)))),
          ]),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppTokens.s5),
          decoration: BoxDecoration(color: t.surface, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppTokens.rXl))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('BẠN SẼ THAM GIA VỚI VAI TRÒ', style: ts(t.ink3, 12, w: FontWeight.w700, ls: .7)),
            const SizedBox(height: AppTokens.s2),
            Text(invite.role.label, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.25)),
            const SizedBox(height: AppTokens.s2),
            Text(invite.role.description, style: ts(t.ink2, 14)),
            const SizedBox(height: AppTokens.s2),
            for (final s in yes) _pt(t, 'check', s, t.success, t.ink),
            for (final s in no) _pt(t, 'lock', s, t.ink3, t.ink3),
            const SizedBox(height: AppTokens.s2),
            Row(children: [
              AppIcon.sm('clock', color: t.ink3),
              const SizedBox(width: AppTokens.s1h),
              Expanded(child: Text('Liên kết còn hiệu lực 6 ngày', style: ts(t.ink3, 12))),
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
          Expanded(child: Text(s, style: ts(tx, 14))),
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
          height: 64,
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
                    child: Text(widget.label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink2, 14, w: FontWeight.w700)),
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
                label: 'Trượt hoặc chạm để tham gia',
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
