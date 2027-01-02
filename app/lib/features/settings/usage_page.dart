import '../../l10n/formats.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/privacy_providers.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';

/// SCR-PRIV-MANAGE — chia sẻ dữ liệu sử dụng ẩn danh + báo lỗi + lịch sử lựa chọn. Lựa chọn của THIẾT BỊ: không cần đăng nhập, ngoại tuyến vẫn đổi được.
/// TODO(chờ chủ dự án): bộ đếm sự kiện và hoạt cảnh luồng dữ liệu của prototype chưa làm.
class UsagePage extends ConsumerWidget {
  const UsagePage({super.key});

  static String _when(String lang, DateTime at) {
    final l = at.toLocal();
    return '${formatNumericDate(lang, l)} ${formatClock(lang, l.hour, l.minute)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final s = ref.watch(privacyProvider);
    final n = ref.read(privacyProvider.notifier);

    Widget row({required String id, required String icon, required String title, required String sub, required bool on, required VoidCallback? onTap}) {
      return Semantics(
        container: true,
        toggled: on,
        enabled: onTap != null,
        label: title,
        hint: sub,
        excludeSemantics: true,
        onTap: onTap,
        child: GestureDetector(
          key: Key('usage-$id-row'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Opacity(
            opacity: onTap == null ? .5 : 1,
            child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
              child: Row(children: [
                AppIcon(icon, color: t.ink2),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)), Text(sub, style: ts(t.ink3, AppTokens.tSm, h: 1.4))])),
                const SizedBox(width: AppTokens.s3),
                Switch(
                  key: Key('usage-$id-switch'),
                  value: on,
                  onChanged: onTap == null ? null : (_) => onTap(),
                  activeTrackColor: t.primary,
                  activeThumbColor: t.primaryInk,
                  inactiveTrackColor: t.surface3,
                  inactiveThumbColor: t.ink3,
                ),
              ]),
            ),
          ),
        ),
      );
    }

    Widget card(List<Widget> children) => Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(children: children),
        );

    final history = s.history.reversed.toList();
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: context.l10n.settingsUsageTitle, children: [
        card([
          row(
            id: 'share',
            icon: 'shield',
            title: context.l10n.settingsUsageShare,
            sub: s.shareUsage ? context.l10n.settingsUsageShareOn : context.l10n.settingsUsageShareOff,
            on: s.shareUsage,
            onTap: () => n.choose(shareUsage: !s.shareUsage, crashReports: s.crashReports),
          ),
          Divider(height: 1, color: t.line),
          row(
            id: 'crash',
            icon: 'info',
            title: context.l10n.settingsUsageCrash,
            sub: context.l10n.settingsUsageCrashSub,
            on: s.crashReports,
            onTap: s.shareUsage ? () => n.choose(shareUsage: true, crashReports: !s.crashReports) : null,
          ),
        ]),
        const SizedBox(height: AppTokens.s6),
        Semantics(header: true, child: Text(context.l10n.settingsUsageHistory, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
        const SizedBox(height: AppTokens.s2),
        if (history.isEmpty)
          Text(context.l10n.settingsUsageHistoryEmpty, style: ts(t.ink3, AppTokens.tSm))
        else
          card([
            for (var i = 0; i < history.length; i++) ...[
              if (i > 0) Divider(height: 1, color: t.line),
              Container(
                key: Key('usage-history-$i'),
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
                child: Text(context.l10n.settingsUsageHistoryText(_when(context.l10n.localeName, history[i].at), history[i].shareUsage, history[i].crashReports), style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
              ),
            ],
          ]),
        const SizedBox(height: AppTokens.s6),
        Semantics(header: true, child: Text(context.l10n.settingsUsageMore, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
        const SizedBox(height: AppTokens.s2),
        card([
          Semantics(
            button: true,
            label: context.l10n.settingsUsagePolicy,
            excludeSemantics: true, onTap: () => context.push('/legal?tab=privacy'),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push('/legal?tab=privacy'),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                child: Row(children: [
                  AppIcon('file', color: t.ink2),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(child: Text(context.l10n.settingsUsagePolicy, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
                  AppIcon('chevron_r', color: t.ink3),
                ]),
              ),
            ),
          ),
        ]),
        const SizedBox(height: AppTokens.s3),
        Text(context.l10n.settingsUsageFoot, style: ts(t.ink3, AppTokens.tXs, h: 1.5)),
      ]),
    );
  }
}
