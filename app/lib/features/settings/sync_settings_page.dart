import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/sync_providers.dart';
import '../../data/providers/sync_settings_providers.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sync_text.dart';

/// SCR-SET-SYNC — khi nào app gửi/nhận: "Chỉ Wi-Fi", "Tiết kiệm dữ liệu", tạm dừng 1 giờ, quy tắc đang áp dụng theo từng loại mạng.
/// Dù chọn gì, thay đổi luôn được giữ trên máy tới khi gửi được. TODO(chờ chủ dự án): nhật ký cài đặt, đặt lại nhóm, mô phỏng mạng của prototype.
class SyncSettingsPage extends ConsumerStatefulWidget {
  const SyncSettingsPage({super.key});

  @override
  ConsumerState<SyncSettingsPage> createState() => _SyncSettingsPageState();
}

class _SyncSettingsPageState extends ConsumerState<SyncSettingsPage> with WidgetsBindingObserver {
  /// Hẹn đúng lúc hết tạm dừng để thẻ và nút tự đổi; hủy khi rời màn.
  Timer? _resumeTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _resumeTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Hẹn giờ có thể không chạy khi app ở nền: quay lại thì đọc đồng hồ lại.
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final s = ref.watch(syncSettingsProvider);
    final n = ref.read(syncSettingsProvider.notifier);
    final now = ref.watch(clockProvider)();
    final paused = s.isPaused(now);
    _resumeTimer?.cancel();
    if (paused) {
      _resumeTimer = Timer(s.pausedUntil!.difference(now), () => setState(() {}));
    }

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

    // "Đồng bộ lên tài khoản": MẶC ĐỊNH TẮT; cần tài khoản thật + đã đồng ý. Thiếu điều kiện thì chỉ giải thích, không có công tắc.
    final block = ref.watch(syncBlockProvider);
    final optIn = ref.watch(syncOptInProvider);
    final account = switch (block) {
      SyncBlock.notRealAccount => ruleRow('cloud_off', context.l10n.syncAccountTitle, 'sync-account-need', context.l10n.syncAccountNeedAccount),
      SyncBlock.noConsent => ruleRow('cloud_off', context.l10n.syncAccountTitle, 'sync-account-need', context.l10n.syncAccountNeedConsent),
      _ => toggleRow(
          'sync-account',
          'cloud_sync',
          context.l10n.syncAccountTitle,
          switch (block) { SyncBlock.none => context.l10n.syncAccountSubOn, SyncBlock.noServer => context.l10n.syncAccountNoServer, _ => context.l10n.syncAccountSubOff },
          optIn.enabled,
          () => optIn.enabled ? ref.read(syncOptInProvider.notifier).disable() : ref.read(syncOptInProvider.notifier).enable(),
        ),
    };

    final cellular = s.wifiOnly ? context.l10n.settingsSyncRuleCellularWifiOnly : (s.lowData ? context.l10n.settingsSyncRuleCellularLow : context.l10n.settingsSyncRuleCellularNormal);

    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: context.l10n.settingsSyncTitle, children: [
        Text(context.l10n.settingsSyncLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
        const SizedBox(height: AppTokens.s4),
        card([account]),
        if (paused) ...[
          const SizedBox(height: AppTokens.s4),
          Container(
            key: const Key('sync-paused-card'),
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.l10n.settingsSyncPausedTitle, style: ts(t.warn, AppTokens.tBody, w: FontWeight.w800)),
              const SizedBox(height: AppTokens.s1),
              Text(context.l10n.settingsSyncPausedSub, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
              const SizedBox(height: AppTokens.s3),
              PillButton(key: const Key('sync-resume-btn'), label: context.l10n.settingsSyncResume, kind: BtnKind.tonal, onTap: n.resume),
            ]),
          ),
        ],
        head(context.l10n.settingsSyncWhen),
        card([
          toggleRow('sync-wifi', 'cloud_sync', context.l10n.settingsSyncWifiOnly, context.l10n.settingsSyncWifiOnlySub, s.wifiOnly, () => n.setWifiOnly(!s.wifiOnly)),
          toggleRow('sync-low', 'cloud', context.l10n.settingsSyncLowData, context.l10n.settingsSyncLowDataSub, s.lowData, () => n.setLowData(!s.lowData)),
        ]),
        if (!paused) ...[
          const SizedBox(height: AppTokens.s3),
          PillButton(key: const Key('sync-pause-btn'), label: context.l10n.settingsSyncPause, kind: BtnKind.tonal, leading: 'clock', onTap: n.pauseForOneHour),
          const SizedBox(height: AppTokens.s1),
          Text(context.l10n.settingsSyncPauseHint, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
        ],
        head(context.l10n.settingsSyncRules),
        card([
          ruleRow('cloud_sync', context.l10n.settingsSyncNetWifi, null, context.l10n.settingsSyncRuleWifi),
          ruleRow('cloud', context.l10n.settingsSyncNetCellular, 'sync-rule-cellular', cellular),
          ruleRow('cloud_off', context.l10n.settingsSyncNetNone, null, offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.settingsSyncRuleNone, otherwise: context.l10n.settingsSyncRuleNoneLocal)),
        ]),
        head(context.l10n.settingsSyncRelated),
        card([
          Semantics(
            button: true,
            label: context.l10n.settingsSyncCenter,
            excludeSemantics: true, onTap: () => context.push('/notes/sync'),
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
                  Expanded(child: Text(context.l10n.settingsSyncCenter, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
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
