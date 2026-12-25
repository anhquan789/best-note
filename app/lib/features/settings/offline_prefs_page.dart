import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/providers/workspace_admin_providers.dart';
import '../../data/settings/offline_prefs.dart';
import '../../data/settings/setting_scopes.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-SET-OFFLINE (Gói WP-15) — "Dùng khi không có mạng": chọn không gian giữ sẵn trên máy và số tháng lịch. Cài đặt của MÁY này.
/// Ngoại tuyến vẫn chọn được; việc tải xuống chờ có mạng. TODO(M1): tải thật theo lựa chọn này.
class OfflinePrefsPage extends ConsumerWidget {
  const OfflinePrefsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final prefs = ref.watch(offlinePrefsProvider);
    final offline = ref.watch(offlineProvider);
    final list = ref.watch(workspacesProvider);
    final n = ref.read(scopedSettingsProvider.notifier);
    final all = list.asData?.value.where((w) => !w.removed).toList();
    final known = <String>{...?all?.map((w) => w.id)};
    final chosen = prefs.workspaceIds.where(known.contains).length;
    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: context.l10n.settingsMoreOfflineTitle,
        children: [
          Text(
            offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.settingsMoreOfflineLead, otherwise: context.l10n.settingsMoreOfflineLeadLocal),
            style: ts(t.ink2, AppTokens.tBody, h: 1.5),
          ),
          if (offline)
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
          const SizedBox(height: AppTokens.s3),
          Semantics(
            liveRegion: true,
            child: Text(
              chosen == 0
                  ? context.l10n.settingsMoreOfflineNone
                  : context.l10n.settingsMoreOfflineSummary(chosen, prefs.months),
              style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800),
            ),
          ),
          SmHead(context.l10n.settingsMoreOfflineWorkspacesHead),
          if (all != null)
            SmCard(
              children: [
                for (final w in all)
                  SmSwitchRow(
                    id: 'offline-ws-${w.id}',
                    title: w.name,
                    value: prefs.workspaceIds.contains(w.id),
                    onChanged: (_) =>
                        n.toggleOfflineWorkspace(w.id, known: known),
                  ),
              ],
            )
          else if (list.isLoading)
            const SizedBox.shrink()
          else
            KeyedSubtree(
              key: Key('offline-no-workspaces'),
              child: StateBlock(
                art: ToneArt(icon: 'cloud_off', tone: NoteTone.neutral),
                title: context.l10n.settingsMoreOfflineNoList,
                text: context.l10n.settingsMoreOfflineNoListText,
              ),
            ),
          SmHead(context.l10n.settingsMoreOfflineMonthsHead),
          Wrap(
            spacing: AppTokens.s2,
            runSpacing: AppTokens.s2,
            children: [
              for (final m in offlineMonthChoices)
                KeyedSubtree(
                  key: Key('offline-months-$m'),
                  child: SmChoice(
                    label: context.l10n.settingsMoreMonths(m),
                    selected: prefs.months == m,
                    onTap: () => n.setOfflineMonths(m),
                  ),
                ),
            ],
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
          const SizedBox(height: AppTokens.s4),
          KeyedSubtree(
            key: const Key('offline-reset'),
            child: PillButton(
              label: context.l10n.settingsMoreOfflineReset,
              kind: BtnKind.dangerSoft,
              onTap: () {
                n.reset(defOfflineMonths);
                n.reset(defOfflineWorkspaces);
              },
            ),
          ),
        ],
      ),
    );
  }
}
