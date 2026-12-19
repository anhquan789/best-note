import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../widgets/auth_widgets.dart';
import 'delete_widgets.dart';

/// SCR-AUTH-DELETE-OWNER — chủ sở hữu phải chuyển quyền hoặc xóa từng không gian.
/// "Chuyển quyền" / "Xóa không gian" thật thuộc luồng workspace (SCR-WS-TRANSFER/DELETE, chưa làm):
/// tạm thời bấm vào sẽ đánh dấu "đã xử lý".
class DeleteOwnerPage extends StatefulWidget {
  const DeleteOwnerPage({super.key});

  @override
  State<DeleteOwnerPage> createState() => _DeleteOwnerPageState();
}

class _DeleteOwnerPageState extends State<DeleteOwnerPage> {
  bool _wsDone = false; // Studio Hoa Mai
  bool _soloDone = false; // Góc riêng của Quân

  int get _done => (_wsDone ? 1 : 0) + (_soloDone ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final remain = 2 - _done;
    return DeleteScaffold(
      title: context.l10n.authDelOwnerTitle,
      bottom: Row(children: [
        Expanded(child: PillButton(label: context.l10n.authDelOwnerCancel, kind: BtnKind.tonal, onTap: () => context.go('/settings/profile'))),
        const SizedBox(width: AppTokens.s3),
        Expanded(child: PillButton(label: context.l10n.authDelOwnerContinue, kind: BtnKind.danger, onTap: remain == 0 ? () => context.push('/delete/confirm') : null)),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s5),
        children: [
          NoteBox(
            tone: NoteTone.warn,
            icon: 'lock',
            text: context.l10n.authDelOwnerBanner,
          ),
          const SizedBox(height: AppTokens.d18),
          Row(children: [
            SizedBox(
              width: AppTokens.s10,
              height: AppTokens.s10,
              child: Stack(alignment: Alignment.center, children: [
                CircularProgressIndicator(value: _done / 2, strokeWidth: 4, backgroundColor: t.surface3, color: t.success),
                Text('$_done/2', style: ts(t.ink, AppTokens.tCaption, w: FontWeight.w800)),
              ]),
            ),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(remain == 0 ? context.l10n.authDelOwnerAllDone : context.l10n.authDelOwnerRemain(remain), style: ts(t.ink, AppTokens.tH, w: FontWeight.w800)),
                Text(context.l10n.authDelOwnerSub, style: ts(t.ink3, AppTokens.tXs)),
              ]),
            ),
          ]),
          const SizedBox(height: AppTokens.d18),
          Text(context.l10n.authDelOwnerTodoHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .72)),
          const SizedBox(height: AppTokens.s2h),
          _Card(
            t: t,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _WsHead(t: t, letter: 'H', color: t.eventColors[0], name: 'Studio Hoa Mai', sub: context.l10n.authDelOwnerWs1Sub, done: _wsDone),
              const SizedBox(height: AppTokens.d14),
              Row(children: [
                Expanded(child: PillButton(label: context.l10n.authDelOwnerTransfer, kind: BtnKind.tonal, leading: 'crown', small: true, height: 44, onTap: () => setState(() => _wsDone = true))),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: PillButton(label: context.l10n.authDelOwnerDelete, kind: BtnKind.dangerSoft, leading: 'trash', small: true, height: 44, onTap: () => setState(() => _wsDone = true))),
              ]),
            ]),
          ),
          const SizedBox(height: AppTokens.d14),
          _Card(
            t: t,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _WsHead(t: t, letter: 'G', color: t.eventColors[5], name: context.l10n.authDelOwnerSoloName, sub: context.l10n.authDelOwnerSoloSub, done: _soloDone),
              const SizedBox(height: AppTokens.s2h),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _soloDone = !_soloDone),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: AppTokens.s6,
                      height: AppTokens.s6,
                      margin: const EdgeInsets.only(top: AppTokens.sHalf),
                      decoration: BoxDecoration(
                        color: _soloDone ? t.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppTokens.d7),
                        border: Border.all(color: _soloDone ? t.primary : t.ink3, width: 2),
                      ),
                      child: _soloDone ? AppIcon('check', size: 18, color: t.primaryInk) : null,
                    ),
                    const SizedBox(width: AppTokens.s3),
                    Expanded(child: Text(context.l10n.authDelOwnerSoloAck, style: ts(t.ink, AppTokens.tSm))),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: AppTokens.d22),
          Text(context.l10n.authDelOwnerMemberHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .72)),
          const SizedBox(height: AppTokens.s2h),
          _Card(
            t: t,
            child: _WsHead(t: t, letter: 'K', color: t.eventColors[2], name: context.l10n.authDemoWsKuma, sub: context.l10n.authDelOwnerMemberSub, role: context.l10n.authDelOwnerRoleEditor),
          ),
          const SizedBox(height: AppTokens.d14),
          _Card(
            t: t,
            child: _WsHead(t: t, letter: 'G', color: t.eventColors[4], name: context.l10n.authDemoWsFamily, sub: context.l10n.authDelOwnerMemberSub, role: context.l10n.authDelOwnerRoleAdmin),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.t, required this.child});
  final AppTokens t;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.d20), border: Border.all(color: t.line)),
        child: child,
      );
}

class _WsHead extends StatelessWidget {
  const _WsHead({required this.t, required this.letter, required this.color, required this.name, required this.sub, this.done, this.role});
  final AppTokens t;
  final String letter, name, sub;
  final Color color;
  final bool? done;
  final String? role;

  @override
  Widget build(BuildContext context) {
    Widget chip(String s, Color bg, Color fg) => Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.s1),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Text(s, style: ts(fg, AppTokens.tXs, w: FontWeight.w700)),
        );
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: AppTokens.s10,
        height: AppTokens.s10,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppTokens.rMd)),
        child: Text(letter, style: ts(t.onColor, AppTokens.tLead, w: FontWeight.w800)),
      ),
      const SizedBox(width: AppTokens.s3),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
          Text(sub, style: ts(t.ink3, AppTokens.tXs)),
        ]),
      ),
      const SizedBox(width: AppTokens.s2),
      if (done != null) done! ? chip(context.l10n.authDelOwnerHandled, t.successSoft, t.success) : chip(context.l10n.authDelOwnerPending, t.warnSoft, t.warn),
      if (role != null) chip(role!, t.primarySoft, t.primary),
    ]);
  }
}
