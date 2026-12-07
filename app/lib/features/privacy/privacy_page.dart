import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart' show ts;
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/privacy/privacy_state.dart';
import '../../data/privacy/remote_flags.dart';
import '../../data/providers/privacy_center_providers.dart';
import '../../data/providers/privacy_providers.dart';
import 'privacy_widgets.dart';
import '../../l10n/l10n.dart';
import '../../l10n/privacy_l10n.dart';

/// SCR-SET-PRIVACY (Gói WP-15) — trung tâm quyền riêng tư: trạng thái đồng ý, chia sẻ dữ liệu, báo lỗi, chính sách, xem lại giới thiệu.
/// Lựa chọn của THIẾT BỊ: không cần đăng nhập, ngoại tuyến vẫn đọc và đổi được. Phần "Dữ liệu của tôi" (xuất/xóa) là đề xuất sau 1.0, chưa làm.
class PrivacyPage extends ConsumerWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final s = ref.watch(privacyProvider);
    final version = ref.watch(privacyPolicyVersionProvider);
    final off = killSwitchView(ref.watch(remoteFlagsProvider)).off;
    final needs = needsChoice(s, currentVersion: version);
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(
        title: context.l10n.privacyTitle,
        backLabel: context.l10n.privacyBack,
        children: [
          Text(context.l10n.privacyLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          const SizedBox(height: AppTokens.s4),
          Container(
            key: const Key('privacy-status'),
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(
              color: needs ? t.warnSoft : t.infoSoft,
              borderRadius: BorderRadius.circular(AppTokens.rLg),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIcon('shield', color: needs ? t.warn : t.info),
                const SizedBox(width: AppTokens.s3),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      context.l10n.privacyStatusText(s, needsChoice: needs),
                      style: ts(
                        needs ? t.warn : t.info,
                        AppTokens.tSm,
                        w: FontWeight.w700,
                        h: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.s4),
          PrivacyCard(
            children: [
              KeyedSubtree(
                key: const Key('privacy-row-usage'),
                child: PrivacyRow(
                  icon: 'shield',
                  title: context.l10n.privacyUsage,
                  sub: context.l10n.privacyUsageSub,
                  onTap: () => context.push('/settings/usage'),
                ),
              ),
              KeyedSubtree(
                key: const Key('privacy-row-crash'),
                child: PrivacyRow(
                  icon: 'alert',
                  title: context.l10n.privacyCrash,
                  sub: context.l10n.privacyCrashSub,
                  onTap: () => context.push('/settings/privacy/crash'),
                ),
              ),
              if (off.isNotEmpty)
                KeyedSubtree(
                  key: const Key('privacy-row-features'),
                  child: PrivacyRow(
                    icon: 'info',
                    title: context.l10n.privacyFeatures,
                    sub: context.l10n.privacyFeaturesSub(off.length),
                    onTap: () => context.push('/settings/privacy/features'),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppTokens.s3),
          PrivacyCard(
            children: [
              KeyedSubtree(
                key: const Key('privacy-row-legal'),
                child: PrivacyRow(
                  icon: 'file',
                  title: context.l10n.privacyLegal,
                  onTap: () => context.push('/legal?tab=privacy'),
                ),
              ),
              KeyedSubtree(
                key: const Key('privacy-row-intro'),
                child: PrivacyRow(
                  icon: 'eye',
                  title: context.l10n.privacyIntro,
                  sub: context.l10n.privacyIntroSub,
                  onTap: () => context.push('/intro'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
