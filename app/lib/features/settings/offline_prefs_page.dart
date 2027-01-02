import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-SET-OFFLINE — "Dùng khi không có mạng": nói đúng dữ liệu nào có sẵn trên máy. Đồng bộ tải toàn bộ mọi không gian
/// nên không có lựa chọn không gian hay số tháng (Q255).
class OfflinePrefsPage extends ConsumerWidget {
  const OfflinePrefsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final syncing = ref.watch(syncBlockProvider) == SyncBlock.none;
    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: context.l10n.settingsMoreOfflineTitle,
        children: [
          Text(
            offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.settingsMoreOfflineLead, otherwise: context.l10n.settingsMoreOfflineLeadLocal),
            style: ts(t.ink2, AppTokens.tBody, h: 1.5),
          ),
          if (offline && syncing)
            Padding(
              padding: EdgeInsets.only(top: AppTokens.s3),
              child: KeyedSubtree(
                key: Key('offline-wait-note'),
                child: NoteBox(
                  tone: NoteTone.warn,
                  icon: 'cloud_off',
                  text: context.l10n.settingsMoreOfflineWait,
                ),
              ),
            ),
          const SizedBox(height: AppTokens.s6),
          SmCard(
            children: [
              KeyedSubtree(
                key: const Key('offline-open-storage'),
                child: InkWell(
                  onTap: () => context.push('/settings/storage'),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: AppTokens.touchLg,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.s4,
                      vertical: AppTokens.s3,
                    ),
                    child: Row(
                      children: [
                        AppIcon('folder', color: t.ink2),
                        const SizedBox(width: AppTokens.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.settingsMoreOfflineStorage,
                                style: ts(
                                  t.ink,
                                  AppTokens.tBody,
                                  w: FontWeight.w700,
                                ),
                              ),
                              Text(
                                context.l10n.settingsMoreOfflineStorageSub,
                                style: ts(t.ink3, AppTokens.tSm),
                              ),
                            ],
                          ),
                        ),
                        AppIcon('chevron_r', color: t.ink3),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
