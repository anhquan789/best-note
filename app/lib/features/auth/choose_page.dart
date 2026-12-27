import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/guards.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../data/providers/auth_providers.dart' show currentAccountProvider, localAuthModeProvider;
import '../../data/workspace/workspace_policy.dart' show initialOf;
import 'widgets/auth_widgets.dart';

/// SCR-AUTH-WELCOME-CHOICE — tạo không gian hay tham gia bằng lời mời.
class ChoosePage extends ConsumerStatefulWidget {
  const ChoosePage({super.key});

  @override
  ConsumerState<ChoosePage> createState() => _ChoosePageState();
}

class _ChoosePageState extends ConsumerState<ChoosePage> {
  final _link = TextEditingController();

  @override
  void initState() {
    super.initState();
    _link.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  /// Lấy token từ liên kết dán vào (đoạn cuối của đường dẫn) rồi mở màn lời mời.
  void _openInvite() {
    final raw = _link.text.trim();
    final seg = raw.split(RegExp(r'[/?#]')).where((s) => s.isNotEmpty).toList();
    if (seg.isEmpty) return;
    context.push('/join/${Uri.encodeComponent(seg.last)}');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final account = ref.watch(currentAccountProvider)?.name ?? '';
    final who = account.trim().isEmpty ? context.l10n.authChooseLocalUser : account.trim();
    return Scaffold(
      backgroundColor: t.bg,
      body: AuthStage(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s4, AppTokens.s5, AppTokens.s6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: AppTokens.d64,
                  height: AppTokens.d64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle),
                  // Chữ cái đại diện trong vòng tròn cố định: không phóng quá cỡ vòng (Q342).
                  child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: Text(initialOf(account), style: ts(t.primaryInk, AppTokens.tHeading, w: FontWeight.w800))),
                ),
                const SizedBox(width: AppTokens.d14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(ref.watch(localAuthModeProvider) ? context.l10n.authChooseSignedInTrial : context.l10n.authChooseSignedIn, style: ts(t.ink3, AppTokens.tSm)),
                  Text(who, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.2, ls: -0.3)),
                ])),
              ]),
              const SizedBox(height: AppTokens.s5),
              Text(context.l10n.authChooseTitle, style: ts(t.ink, AppTokens.tDisplay, w: FontWeight.w800, h: 1.12, ls: -0.7)),
              const SizedBox(height: AppTokens.s2),
              Text(context.l10n.authChooseLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
              const SizedBox(height: AppTokens.s5),
              _CreateCard(onTap: () => context.push('/workspace/create')),
              const SizedBox(height: AppTokens.d14),
              _JoinCard(controller: _link, onOpen: _openInvite, trial: ref.watch(localAuthModeProvider)),
              const SizedBox(height: AppTokens.s6),
              Center(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    ref.read(sessionProvider.notifier).chooseWorkspace();
                    context.go('/notes');
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppTokens.s3, horizontal: AppTokens.s3),
                    child: Text(context.l10n.authChooseLater, style: ts(t.primary, AppTokens.tBody, w: FontWeight.w700)),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.s2),
              Center(
                child: Text(
                  context.l10n.authChooseLaterHint,
                  textAlign: TextAlign.center,
                  style: ts(t.ink3, AppTokens.tXs),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateCard extends StatelessWidget {
  const _CreateCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: cardDecoration(t),
        child: Row(children: [
          Container(
            width: AppTokens.touch,
            height: AppTokens.touch,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(AppTokens.d14)),
            child: AppIcon('plus', color: t.primaryInk),
          ),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.l10n.authChooseCreate, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700)),
              const SizedBox(height: AppTokens.s1),
              Text(context.l10n.authChooseCreateHint, style: ts(t.ink3, AppTokens.tSm, h: 1.7)),
            ]),
          ),
          const SizedBox(width: AppTokens.s2),
          AppIcon('chevron_r', color: t.ink),
        ]),
      ),
    );
  }
}

class _JoinCard extends StatelessWidget {
  const _JoinCard({required this.controller, required this.onOpen, required this.trial});
  final TextEditingController controller;
  final VoidCallback onOpen;

  /// Bản dùng thử (phiên cục bộ): lời mời chưa mở được nên không hứa (Q360).
  final bool trial;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final empty = controller.text.trim().isEmpty;
    return Container(
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: cardDecoration(t),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: AppTokens.touch,
              height: AppTokens.touch,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.accentSoft, borderRadius: BorderRadius.circular(AppTokens.d14)),
              child: AppIcon('link', color: t.warn),
            ),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.l10n.authChooseJoin, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700)),
                const SizedBox(height: AppTokens.s1),
                Text(trial ? context.l10n.authChooseJoinHintTrial : context.l10n.authChooseJoinHint, style: ts(t.ink3, AppTokens.tSm, h: 1.7)),
              ]),
            ),
          ]),
          const SizedBox(height: AppTokens.d14),
          Row(children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: AppTokens.touch),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(AppTokens.rPill),
                  border: Border.all(color: t.line, width: 1.5),
                ),
                alignment: Alignment.centerLeft,
                child: TextField(
                  controller: controller,
                  style: ts(t.ink, AppTokens.tBody),
                  decoration: InputDecoration.collapsed(hintText: context.l10n.authChooseJoinInput, hintStyle: ts(t.ink3, AppTokens.tBody)),
                ),
              ),
            ),
            const SizedBox(width: AppTokens.s2),
            Container(
              width: AppTokens.touch,
              height: AppTokens.touch,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.primarySoft, shape: BoxShape.circle),
              child: AppIcon.sm('copy', color: t.primary),
            ),
          ]),
          const SizedBox(height: AppTokens.d14),
          PillButton(label: context.l10n.authChooseJoinOpen, height: 48, onTap: empty ? null : onOpen),
        ],
      ),
    );
  }
}
