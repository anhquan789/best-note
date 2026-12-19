import 'package:best_note/l10n/l10n.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/guards.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import 'widgets/auth_widgets.dart';

/// SCR-AUTH-SESSION-EXPIRED — vòng đếm ngược rồi khóa lại; `deleted` = tài khoản đã bị xóa.
/// TODO(M1): "Tiếp tục với …" gọi đăng nhập lại Firebase thật; hiện vào thẳng /notes.
class SessionExpiredPage extends StatefulWidget {
  const SessionExpiredPage({super.key, this.deleted = false});
  final bool deleted;

  @override
  State<SessionExpiredPage> createState() => _SessionExpiredPageState();
}

class _SessionExpiredPageState extends State<SessionExpiredPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arc = AnimationController(vsync: this);
  Timer? _lockTimer;
  bool _closed = false, _busy = false, _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Cần context (token chuyển động + giảm chuyển động) nên bắt đầu ở đây, một lần.
    if (!_started) {
      _started = true;
      _replay();
    }
  }

  void _replay() {
    _lockTimer?.cancel();
    setState(() => _closed = false);
    _arc.value = 1;
    final motion = context.motion;
    Future<void>.delayed(const Duration(milliseconds: 120), () {
      if (mounted) _arc.animateTo(0, duration: motion.countdown, curve: AppMotion.standard);
    });
    _lockTimer = Timer(const Duration(milliseconds: 2300), () {
      if (mounted) setState(() => _closed = true);
    });
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    _arc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final d = widget.deleted;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final gFg = BrandPalette.googleFg(dark);
    return Scaffold(
      backgroundColor: t.bg,
      body: AuthStage(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.touchLg, AppTokens.s5, AppTokens.s6),
          child: Column(
            children: [
              GestureDetector(
                onTap: _replay,
                child: SizedBox(
                  width: AppTokens.d132,
                  height: AppTokens.d132,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: AppTokens.d132,
                        height: AppTokens.d132,
                        child: AnimatedBuilder(
                          animation: _arc,
                          builder: (_, _) => CircularProgressIndicator(
                            value: _arc.value,
                            strokeWidth: 8 * 132 / 120,
                            strokeCap: StrokeCap.round,
                            color: t.warn,
                            backgroundColor: t.surface3,
                          ),
                        ),
                      ),
                      AnimatedScale(
                        scale: _closed ? 1.08 : 1,
                        duration: context.motion.slow,
                        curve: AppMotion.spring,
                        child: AnimatedContainer(
                          duration: context.motion.slow,
                          curve: AppMotion.standard,
                          width: 64,
                          height: 64,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _closed ? t.dangerSoft : t.warnSoft,
                            borderRadius: BorderRadius.circular(AppTokens.d20),
                          ),
                          child: AppIcon(
                            d ? 'x' : (_closed ? 'lock' : 'unlock'),
                            size: 32,
                            color: _closed ? t.danger : t.warn,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.s5),
              Text(
                d
                    ? context.l10n.authExpiredDeletedTitle
                    : context.l10n.authExpiredTitle,
                textAlign: TextAlign.center,
                style: ts(t.ink, AppTokens.tHeadline, w: FontWeight.w800, h: 1.12, ls: -0.7),
              ),
              const SizedBox(height: AppTokens.s2),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Text(
                  d
                      ? context.l10n.authExpiredDeletedLead
                      : context.l10n.authExpiredLead,
                  textAlign: TextAlign.center,
                  style: ts(t.ink2, AppTokens.tBody, h: 1.5),
                ),
              ),
              const SizedBox(height: AppTokens.s5),
              if (!d) ...[
                NoteBox(
                  tone: NoteTone.ok,
                  icon: 'shield',
                  text: context.l10n.authExpiredKept,
                ),
                const SizedBox(height: AppTokens.s5),
                GestureDetector(
                  onTap: _busy
                      ? null
                      : () {
                          setState(() => _busy = true);
                          final router = GoRouter.of(context);
                          Future<void>.delayed(
                            const Duration(milliseconds: 1300),
                            () {
                              if (mounted) router.go('/notes');
                            },
                          );
                        },
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 54),
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s5),
                    decoration: BoxDecoration(
                      color: BrandPalette.googleBg(dark),
                      borderRadius: BorderRadius.circular(AppTokens.rLg),
                      boxShadow: [
                        BoxShadow(
                          color: BrandPalette.googleLine(dark),
                          spreadRadius: 1.5,
                        ),
                        ...t.elev1,
                      ],
                    ),
                    child: _busy
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: AppTokens.s5,
                                height: AppTokens.s5,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: gFg,
                                ),
                              ),
                              const SizedBox(width: AppTokens.s3),
                              Text(
                                context.l10n.authExpiredSigningIn,
                                style: ts(gFg, AppTokens.tBody, w: FontWeight.w700),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              ProviderButton.mark(),
                              const SizedBox(width: AppTokens.s3),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.l10n.authExpiredContinueWith,
                                      style: ts(
                                        gFg.withValues(alpha: .7),
                                        AppTokens.tSm,
                                        h: 1.1,
                                      ),
                                    ),
                                    Text(
                                      'quan@example.com',
                                      overflow: TextOverflow.ellipsis,
                                      style: ts(
                                        gFg,
                                        AppTokens.tBody,
                                        w: FontWeight.w700,
                                        h: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: AppTokens.s3),
              ],
              PillButton(
                label: d ? context.l10n.authDelDoneBack : context.l10n.authExpiredOther,
                kind: d ? BtnKind.primary : BtnKind.tonal,
                onTap: () {
                  ProviderScope.containerOf(context).read(sessionProvider.notifier).signOut();
                  context.go('/login');
                },
              ),
              const SizedBox(height: AppTokens.s5),
              if (!d)
                Text(
                  context.l10n.authExpiredFooter,
                  textAlign: TextAlign.center,
                  style: ts(t.ink3, AppTokens.tXs),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
