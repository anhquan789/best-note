import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/env/app_env.dart';
import '../../../core/router/guards.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../widgets/auth_widgets.dart';

/// SCR-AUTH-DELETE-DONE — đã xóa, về màn hình đăng nhập.
class DeleteDonePage extends ConsumerWidget {
  const DeleteDonePage({super.key, this.cloud = false});

  /// true: vừa xóa thật tài khoản đám mây (Firebase); false: luồng cũ ở phiên cục bộ.
  final bool cloud;

  static List<String> _lines(BuildContext context, bool cloud) => cloud
      ? [context.l10n.authDelDoneCloud1, context.l10n.authDelDoneCloud2, context.l10n.authDelDoneCloud3]
      : [context.l10n.authDelDone1, context.l10n.authDelDone2];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: AuthStage(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s8, AppTokens.s5, AppTokens.s6),
          child: Column(children: [
            Container(
              width: AppTokens.d84,
              height: AppTokens.d84,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.success,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: t.success.withValues(alpha: .3), blurRadius: 24, offset: const Offset(0, 10), spreadRadius: -8)],
              ),
              child: AppIcon('check', size: 36, color: t.onColor),
            ),
            const SizedBox(height: AppTokens.d22),
            Text(cloud ? context.l10n.authDelDoneTitle : context.l10n.authDelDoneTitleTrial, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tHeadline, w: FontWeight.w800, h: 1.15, ls: -0.6)),
            const SizedBox(height: AppTokens.s2),
            Text(cloud ? context.l10n.authDelDoneLead(ref.watch(appEnvProvider).appName) : context.l10n.authDelDoneLeadTrial(ref.watch(appEnvProvider).appName), textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            const SizedBox(height: AppTokens.d22),
            for (final s in _lines(context, cloud)) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14, vertical: AppTokens.s3),
                decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: AppTokens.d28,
                    height: AppTokens.d28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.success, shape: BoxShape.circle),
                    child: AppIcon('check', size: 16, color: t.onColor),
                  ),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(child: Text(s, style: ts(t.ink, AppTokens.tSm))),
                ]),
              ),
              const SizedBox(height: AppTokens.s2h),
            ],
            const SizedBox(height: AppTokens.s2),
            // "Đăng ký lại là tài khoản mới" chỉ đúng khi đã xóa thật.
            if (cloud)
              NoteBox(
                tone: NoteTone.info,
                icon: 'info',
                text: context.l10n.authDelDoneNote,
              ),
            const SizedBox(height: AppTokens.d18),
            PillButton(label: context.l10n.authDelDoneBack, onTap: () {
              ProviderScope.containerOf(context).read(sessionProvider.notifier).signOut();
              context.go('/login');
            }),
          ]),
        ),
      ),
    );
  }
}
