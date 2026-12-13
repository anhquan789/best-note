import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../widgets/auth_widgets.dart';
import 'delete_widgets.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/state/haptics.dart';

/// SCR-AUTH-DELETE-CONFIRM — 1) đăng nhập lại để xác minh, 2) giữ nút 2 giây (hoặc gõ "XÓA").
/// TODO(M1): xác minh bằng Firebase reauthenticate; xóa thật bằng Cloud Function.
class DeleteConfirmPage extends StatefulWidget {
  const DeleteConfirmPage({super.key});

  @override
  State<DeleteConfirmPage> createState() => _DeleteConfirmPageState();
}

class _DeleteConfirmPageState extends State<DeleteConfirmPage> with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(vsync: this, duration: AppMotion.holdToConfirm)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        ProviderScope.containerOf(context).read(hapticsProvider).warning();
        _finish();
      }
    });
  final _typed = TextEditingController();
  bool _verified = false;
  bool _typing = false;

  @override
  void initState() {
    super.initState();
    _typed.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _hold.dispose();
    _typed.dispose();
    super.dispose();
  }

  void _finish() {
    if (mounted) context.go('/delete/done');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DeleteScaffold(
      title: context.l10n.authDelConfirmTitle,
      bottom: PillButton(label: context.l10n.authDelConfirmCancel, kind: BtnKind.tonal, onTap: () => context.go('/settings/profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s5),
        children: [
          _Stepper(verified: _verified),
          const SizedBox(height: AppTokens.d14),
          Container(
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.d20), border: Border.all(color: t.line)),
            child: Column(children: [
              Row(children: [
                Container(
                  width: AppTokens.s10,
                  height: AppTokens.s10,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: _verified ? t.success : t.surface3, shape: BoxShape.circle),
                  child: _verified ? AppIcon('check', color: t.onColor) : AppIcon.sm('shield', color: t.ink2),
                ),
                const SizedBox(width: AppTokens.s3),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_verified ? context.l10n.authDelConfirmVerified : context.l10n.authDelConfirmVerify, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800)),
                    Text('quan@example.com', style: ts(t.ink3, AppTokens.tSm)),
                  ]),
                ),
              ]),
              if (!_verified) ...[
                const SizedBox(height: AppTokens.s3),
                ReauthGoogleButton(onTap: () => setState(() => _verified = true)),
              ],
            ]),
          ),
          const SizedBox(height: AppTokens.d30),
          Opacity(
            opacity: _verified ? 1 : .4,
            child: Column(children: [
              _HoldButton(controller: _hold, enabled: _verified),
              const SizedBox(height: AppTokens.d18),
              Text(context.l10n.authDelConfirmHoldTitle, style: ts(_verified ? t.ink : t.ink2, AppTokens.tH, w: FontWeight.w800)),
              const SizedBox(height: AppTokens.s1),
              Text(context.l10n.authDelConfirmHoldHint, style: ts(t.ink3, AppTokens.tXs)),
              const SizedBox(height: AppTokens.d14),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _verified ? () => setState(() => _typing = !_typing) : null,
                child: SizedBox(
                  height: AppTokens.touchMin,
                  child: Center(child: Text(context.l10n.authDelConfirmTypeInstead, style: ts(t.primary, AppTokens.tLead, w: FontWeight.w700))),
                ),
              ),
            ]),
          ),
          if (_verified && _typing) ...[
            const SizedBox(height: AppTokens.s3),
            Text(context.l10n.authDelConfirmTypePrompt, style: ts(t.ink, AppTokens.tLead, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s2),
            Container(
              height: AppTokens.touch,
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.d14), border: Border.all(color: t.line, width: 1.5)),
              alignment: Alignment.centerLeft,
              child: TextField(controller: _typed, textCapitalization: TextCapitalization.characters, style: ts(t.ink, AppTokens.tBody), decoration: const InputDecoration.collapsed(hintText: '')),
            ),
            const SizedBox(height: AppTokens.s3),
            PillButton(label: context.l10n.authDelConfirmFinal, kind: BtnKind.danger, onTap: _typed.text.trim().toUpperCase() == context.l10n.authDelConfirmWord ? _finish : null),
          ],
        ],
      ),
    );
  }
}

class ReauthGoogleButton extends StatelessWidget {
  const ReauthGoogleButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: context.l10n.authDelConfirmReauth,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(AppTokens.rLg),
            border: Border.all(color: t.line, width: 1.5),
            boxShadow: t.elev1,
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            ProviderButton.mark(),
            const SizedBox(width: AppTokens.s3),
            Flexible(child: Text(context.l10n.authDelConfirmReauth, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
          ]),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.verified});
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget dot(String n, bool done, bool active) => Container(
          width: AppTokens.d28,
          height: AppTokens.d28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: done ? t.success : t.surface3, shape: BoxShape.circle),
          child: done ? AppIcon('check', size: 16, color: t.onColor) : Text(n, style: ts(active ? t.ink : t.ink3, AppTokens.tCaption, w: FontWeight.w800)),
        );
    return Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: AppTokens.s2, children: [
      dot('1', verified, !verified),
      const SizedBox(width: AppTokens.s2),
      Text(context.l10n.authDelStepVerify, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w800)),
      const SizedBox(width: AppTokens.s3),
      SizedBox(width: AppTokens.touchLg, child: Divider(color: t.line, thickness: 1.5, height: 1)),
      const SizedBox(width: AppTokens.s3),
      dot('2', false, verified),
      const SizedBox(width: AppTokens.s2),
      Text(context.l10n.authDelStepHold, style: ts(verified ? t.ink : t.ink3, AppTokens.tSm, w: FontWeight.w800)),
    ]);
  }
}

/// Nút giữ 2 giây: vòng tiến độ bao quanh hình tròn đỏ nhạt có biểu tượng thùng rác.
class _HoldButton extends StatelessWidget {
  const _HoldButton({required this.controller, required this.enabled});
  final AnimationController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: context.l10n.authDelHoldLabel,
      child: GestureDetector(
        onTapDown: enabled ? (_) => controller.forward() : null,
        onTapUp: enabled ? (_) => controller.reverse() : null,
        onTapCancel: enabled ? () => controller.reverse() : null,
        child: AnimatedBuilder(
          animation: controller,
          builder: (_, _) => SizedBox(
            width: AppTokens.d124,
            height: AppTokens.d124,
            child: Stack(alignment: Alignment.center, children: [
              Container(width: AppTokens.d124, height: AppTokens.d124, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.surface3, width: 8))),
              SizedBox(
                width: AppTokens.d116,
                height: AppTokens.d116,
                child: CircularProgressIndicator(value: controller.value, strokeWidth: 8, color: t.danger, backgroundColor: Colors.transparent),
              ),
              Container(
                width: AppTokens.d100,
                height: AppTokens.d100,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.dangerSoft, shape: BoxShape.circle),
                child: AppIcon('trash', size: 30, color: t.danger),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
