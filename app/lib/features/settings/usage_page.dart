import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/privacy_providers.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-PRIV-MANAGE — chia sẻ dữ liệu sử dụng ẩn danh + báo lỗi + lịch sử lựa chọn. Lựa chọn của THIẾT BỊ: không cần đăng nhập, ngoại tuyến vẫn đổi được.
/// TODO: bộ đếm sự kiện và hoạt cảnh luồng dữ liệu của prototype chưa làm.
class UsagePage extends ConsumerWidget {
  const UsagePage({super.key});

  static String _when(DateTime at) {
    final l = at.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(l.day)}/${two(l.month)}/${l.year} ${two(l.hour)}:${two(l.minute)}';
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(children: [
                AppIcon(icon, color: t.ink2),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: ts(t.ink, 16, w: FontWeight.w700)), Text(sub, style: ts(t.ink3, 14, h: 1.4))])),
                const SizedBox(width: 12),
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
      child: SettingsSubpage(title: SettingsStrings.usageTitle, children: [
        card([
          row(
            id: 'share',
            icon: 'shield',
            title: SettingsStrings.usageShare,
            sub: s.shareUsage ? SettingsStrings.usageShareOn : SettingsStrings.usageShareOff,
            on: s.shareUsage,
            onTap: () => n.choose(shareUsage: !s.shareUsage, crashReports: s.crashReports),
          ),
          Divider(height: 1, color: t.line),
          row(
            id: 'crash',
            icon: 'info',
            title: SettingsStrings.usageCrash,
            sub: SettingsStrings.usageCrashSub,
            on: s.crashReports,
            onTap: s.shareUsage ? () => n.choose(shareUsage: true, crashReports: !s.crashReports) : null,
          ),
        ]),
        const SizedBox(height: 24),
        Semantics(header: true, child: Text(SettingsStrings.usageHistory, style: ts(t.ink3, 12, w: FontWeight.w800))),
        const SizedBox(height: 8),
        if (history.isEmpty)
          Text(SettingsStrings.usageHistoryEmpty, style: ts(t.ink3, 14))
        else
          card([
            for (var i = 0; i < history.length; i++) ...[
              if (i > 0) Divider(height: 1, color: t.line),
              Container(
                key: Key('usage-history-$i'),
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(SettingsStrings.usageHistoryLine(_when(history[i].at), history[i].shareUsage, history[i].crashReports), style: ts(t.ink2, 14, h: 1.4)),
              ),
            ],
          ]),
        const SizedBox(height: 24),
        Semantics(header: true, child: Text(SettingsStrings.usageMore, style: ts(t.ink3, 12, w: FontWeight.w800))),
        const SizedBox(height: 8),
        card([
          Semantics(
            button: true,
            label: SettingsStrings.usagePolicy,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push('/legal?tab=privacy'),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(children: [
                  AppIcon('file', color: t.ink2),
                  const SizedBox(width: 12),
                  Expanded(child: Text(SettingsStrings.usagePolicy, style: ts(t.ink, 16, w: FontWeight.w700))),
                  AppIcon('chevron_r', color: t.ink3),
                ]),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        Text(SettingsStrings.usageFoot, style: ts(t.ink3, 12, h: 1.5)),
      ]),
    );
  }
}
