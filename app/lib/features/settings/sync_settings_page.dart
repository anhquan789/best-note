import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/sync_settings_providers.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-SYNC — khi nào app gửi/nhận: "Chỉ Wi-Fi", "Tiết kiệm dữ liệu", tạm dừng 1 giờ, quy tắc đang áp dụng theo từng loại mạng.
/// Dù chọn gì, thay đổi luôn được giữ trên máy tới khi gửi được. TODO: nhật ký cài đặt, đặt lại nhóm, mô phỏng mạng của prototype.
class SyncSettingsPage extends ConsumerWidget {
  const SyncSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final s = ref.watch(syncSettingsProvider);
    final n = ref.read(syncSettingsProvider.notifier);
    final now = ref.watch(clockProvider)();
    final paused = s.isPaused(now);

    Widget toggleRow(String id, String icon, String title, String sub, bool on, VoidCallback onTap) => Semantics(
          container: true,
          toggled: on,
          label: title,
          hint: sub,
          excludeSemantics: true,
          onTap: onTap,
          child: GestureDetector(
            key: Key('$id-row'),
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
              child: Row(children: [
                AppIcon(icon, color: t.ink2),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)), Text(sub, style: ts(t.ink3, AppTokens.tSm, h: 1.4))])),
                const SizedBox(width: AppTokens.s3),
                Switch(key: Key('$id-switch'), value: on, onChanged: (_) => onTap(), activeTrackColor: t.primary, activeThumbColor: t.primaryInk, inactiveTrackColor: t.surface3, inactiveThumbColor: t.ink3),
              ]),
            ),
          ),
        );

    Widget card(List<Widget> children) => Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(children: [for (var i = 0; i < children.length; i++) ...[if (i > 0) Divider(height: 1, color: t.line), children[i]]]),
        );

    Widget head(String x) => Padding(padding: const EdgeInsets.only(top: AppTokens.s6, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(x, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))));

    Widget ruleRow(String icon, String title, String? key, String text) => Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppIcon(icon, color: t.ink2),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)), Text(text, key: key == null ? null : Key(key), style: ts(t.ink3, AppTokens.tSm, h: 1.4))])),
          ]),
        );

    final cellular = s.wifiOnly ? SettingsStrings.syncRuleCellularWifiOnly : (s.lowData ? SettingsStrings.syncRuleCellularLow : SettingsStrings.syncRuleCellularNormal);

    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: SettingsStrings.syncTitle, children: [
        Text(SettingsStrings.syncLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
        if (paused) ...[
          const SizedBox(height: AppTokens.s4),
          Container(
            key: const Key('sync-paused-card'),
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(SettingsStrings.syncPausedTitle, style: ts(t.warn, AppTokens.tBody, w: FontWeight.w800)),
              const SizedBox(height: AppTokens.s1),
              Text(SettingsStrings.syncPausedSub, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
              const SizedBox(height: AppTokens.s3),
              PillButton(key: const Key('sync-resume-btn'), label: SettingsStrings.syncResume, kind: BtnKind.tonal, onTap: n.resume),
            ]),
          ),
        ],
        head(SettingsStrings.syncWhen),
        card([
          toggleRow('sync-wifi', 'cloud_sync', SettingsStrings.syncWifiOnly, SettingsStrings.syncWifiOnlySub, s.wifiOnly, () => n.setWifiOnly(!s.wifiOnly)),
          toggleRow('sync-low', 'cloud', SettingsStrings.syncLowData, SettingsStrings.syncLowDataSub, s.lowData, () => n.setLowData(!s.lowData)),
        ]),
        if (!paused) ...[
          const SizedBox(height: AppTokens.s3),
          PillButton(key: const Key('sync-pause-btn'), label: SettingsStrings.syncPause, kind: BtnKind.tonal, leading: 'clock', onTap: n.pauseForOneHour),
          const SizedBox(height: AppTokens.s1),
          Text(SettingsStrings.syncPauseHint, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
        ],
        head(SettingsStrings.syncRules),
        card([
          ruleRow('cloud_sync', SettingsStrings.syncNetWifi, null, SettingsStrings.syncRuleWifi),
          ruleRow('cloud', SettingsStrings.syncNetCellular, 'sync-rule-cellular', cellular),
          ruleRow('cloud_off', SettingsStrings.syncNetNone, null, SettingsStrings.syncRuleNone),
        ]),
        head(SettingsStrings.syncRelated),
        card([
          Semantics(
            button: true,
            label: SettingsStrings.syncCenter,
            excludeSemantics: true,
            child: GestureDetector(
              key: const Key('sync-center-link'),
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push('/notes/sync'),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                child: Row(children: [
                  AppIcon('cloud_sync', color: t.ink2),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(child: Text(SettingsStrings.syncCenter, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
                  AppIcon('chevron_r', color: t.ink3),
                ]),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}
