import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/env/app_env.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import 'widgets/auth_widgets.dart';

/// SCR-AUTH-LANG (WELCOME có nút đổi ngôn ngữ).
class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: AuthStage(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s6, AppTokens.s5, AppTokens.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppLogo(size: 44),
                    const SizedBox(height: AppTokens.s4),
                    Text(context.l10n.authWelcomeTitle(ref.watch(appEnvProvider).appName), style: ts(t.ink, AppTokens.tDisplay, w: FontWeight.w800, h: 1.12, ls: -0.7)),
                    const SizedBox(height: AppTokens.s2),
                    Text(context.l10n.authWelcomeLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
                    const SizedBox(height: AppTokens.s5),
                    // Hình mô phỏng màn Ghi chú: là tranh minh họa nên không phóng chữ theo cỡ chữ hệ thống (Q342).
                    Center(child: MediaQuery.withNoTextScaling(child: const _PhonePreview())),
                    const SizedBox(height: AppTokens.s3),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon.sm('clock', color: t.ink2),
                          const SizedBox(width: AppTokens.s1h),
                          Flexible(child: Text(context.l10n.authWelcomeDate, style: ts(t.ink2, AppTokens.tSm))),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTokens.d18),
                    Container(
                      constraints: const BoxConstraints(minHeight: AppTokens.d56),
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s5),
                      decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                      child: Row(
                        children: [
                          AppIcon('globe', color: t.primary),
                          const SizedBox(width: AppTokens.s3),
                          // Đủ chỗ thì nằm một hàng; chữ lớn thì "Đổi ngôn ngữ" xuống hàng dưới, không cắt chữ (Q347).
                          Expanded(
                            child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: AppTokens.s2, children: [
                              Text.rich(
                                TextSpan(children: [
                                  TextSpan(text: context.l10n.authWelcomeLangLabel, style: ts(t.primary, AppTokens.tBody, w: FontWeight.w700)),
                                  TextSpan(text: 'Tiếng Việt', style: ts(t.primary, AppTokens.tBody, w: FontWeight.w800)),
                                ]),
                              ),
                              Text(context.l10n.authWelcomeChangeLang, style: ts(t.primary, AppTokens.tBody, w: FontWeight.w700)),
                            ]),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTokens.d14),
                    NoteBox(
                      tone: NoteTone.info,
                      icon: 'globe',
                      text: context.l10n.authWelcomeLangHint,
                    ),
                    const SizedBox(height: AppTokens.s3),
                    Text(context.l10n.authWelcomeLangNote, style: ts(t.ink3, AppTokens.tXs)),
                  ],
                ),
              ),
            ),
            BottomBar(child: PillButton(label: context.l10n.authIntroStart, onTap: () => context.go('/login'))),
          ],
        ),
      ),
    );
  }
}

/// `.lg-phone` — thẻ mô phỏng màn Ghi chú.
class _PhonePreview extends StatelessWidget {
  const _PhonePreview();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget row(String title, String sub, Color bar) => Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: t.line))),
          child: Row(children: [
            Container(width: AppTokens.d4, height: AppTokens.d36, decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(AppTokens.rGrab))),
            const SizedBox(width: AppTokens.s2h),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(sub, style: ts(t.ink3, AppTokens.tXs)),
              ]),
            ),
          ]),
        );
    return Container(
      width: AppTokens.d300,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(AppTokens.d26),
        border: Border.all(color: t.line),
        boxShadow: t.elev2,
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppTokens.s3, bottom: AppTokens.touchLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppTokens.s3, AppTokens.sHalf, AppTokens.s3, AppTokens.s2),
                  child: Row(children: [
                    Container(
                      width: AppTokens.d26,
                      height: AppTokens.d26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: t.eventColors[0], borderRadius: BorderRadius.circular(AppTokens.rSm)),
                      child: Text('H', style: ts(t.onColor, AppTokens.tXs, w: FontWeight.w800)),
                    ),
                    const SizedBox(width: AppTokens.s2),
                    Expanded(child: Text('Studio Hoa Mai', style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.d3),
                      decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                      child: Text(context.l10n.authWelcomeToday, style: ts(t.primary, AppTokens.tXs, w: FontWeight.w700)),
                    ),
                  ]),
                ),
                Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s3, 0, AppTokens.s3, AppTokens.s1h), child: Text(context.l10n.authWelcomeNotes, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.2, ls: -0.4))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppTokens.s3, 0, AppTokens.s3, AppTokens.s2h),
                  child: Row(children: [
                    Container(
                      height: AppTokens.d32,
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h),
                      decoration: BoxDecoration(color: t.successSoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: AppTokens.s2, height: AppTokens.s2, decoration: BoxDecoration(color: t.success, shape: BoxShape.circle)),
                        const SizedBox(width: AppTokens.s1h),
                        Text(context.l10n.authIntroSynced, style: ts(t.success, AppTokens.tXs, w: FontWeight.w700)),
                      ]),
                    ),
                    const SizedBox(width: AppTokens.s2),
                    Text(context.l10n.authWelcomeNotesCount, style: ts(t.ink3, AppTokens.tXs)),
                  ]),
                ),
                row(context.l10n.authDemoMeetingTitle, context.l10n.authWelcomeRow1Sub, t.eventColors[0]),
                row(context.l10n.authDemoJaNote, context.l10n.authDelOwnerRoleEditor, t.eventColors[2]),
              ],
            ),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14, vertical: AppTokens.s2h),
              decoration: BoxDecoration(
                color: t.primary,
                borderRadius: BorderRadius.circular(AppTokens.rLg),
                boxShadow: t.elev2,
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AppIcon.sm('plus', color: t.primaryInk),
                const SizedBox(width: AppTokens.s1h),
                Text(context.l10n.authWelcomeCreate, style: ts(t.primaryInk, AppTokens.tSm, w: FontWeight.w700)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
