import 'package:flutter/material.dart';
import '../../core/state/today.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/devices_providers.dart';
import '../../data/security/devices.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';

/// SCR-SET-DEVICES — máy đã đăng nhập tài khoản và đăng xuất từ xa. Máy đang cầm không có nút đăng xuất; đăng xuất máy khác cần mạng.
/// Cổng thật (Firebase) chờ M4: release báo "chưa khả dụng".
class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key});

  Future<bool> _confirm(BuildContext context, String title, String text) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            key: const Key('devices-confirm-no'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.settingsSecConfirmNo),
          ),
          TextButton(
            key: const Key('devices-confirm-yes'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.settingsSecConfirmYes),
          ),
        ],
      ),
    );
    return r ?? false;
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String okText,
  ) async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    String text;
    try {
      await action();
      text = okText;
    } on DevicesActionException catch (e) {
      text = switch (e.error) {
        DevicesError.needsNetwork => l.settingsSecNeedsNetwork,
        DevicesError.unavailable => l.settingsSecDevicesUnavailable,
        _ => l.settingsSecSignOutFailed,
      };
    }
    m
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final async = ref.watch(devicesProvider);
    final now = watchToday(ref).toUtc();
    final n = ref.read(devicesProvider.notifier);
    final data = async.asData?.value;
    final all = sortDevices(data?.devices ?? const []);
    final me = all.where((d) => d.isCurrent).toList();
    final others = otherDevices(all);

    Widget row(SignedInDevice d) => Container(
      key: Key('device-${d.id}'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.s4,
        vertical: AppTokens.s3,
      ),
      child: Row(
        children: [
          AppIcon(
            d.platform == DevicePlatform.web ? 'globe' : 'user',
            color: t.ink2,
          ),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  d.name,
                  style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700),
                ),
                Text(
                  [
                    context.l10n.settingsSecPlatformName(d.platform.index),
                    if (d.place.isNotEmpty) d.place,
                  ].join(' · '),
                  style: ts(t.ink3, AppTokens.tSm, h: 1.4),
                ),
                Text(
                  d.isCurrent
                      ? context.l10n.settingsSecCurrentBadge
                      : context.l10n.settingsSecLastActiveText(now, d.lastActiveUtc),
                  style: ts(
                    d.isCurrent ? t.success : t.ink3,
                    AppTokens.tSm,
                    w: d.isCurrent ? FontWeight.w700 : FontWeight.w400,
                    h: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (!d.isCurrent) ...[
            const SizedBox(width: AppTokens.s2),
            Semantics(
              label: context.l10n.settingsSecSignOutLabel(d.name),
              child: PillButton(
                key: Key('device-signout-${d.id}'),
                label: context.l10n.settingsSecSignOut,
                kind: BtnKind.dangerSoft,
                expand: false,
                small: true,
                onTap: canSignOutDevice(d, offline: offline)
                    ? () async {
                        if (await _confirm(
                              context,
                              context.l10n.settingsSecConfirmOneTitle(d.name),
                              context.l10n.settingsSecConfirmOneText,
                            ) &&
                            context.mounted) {
                          await _run(
                            context,
                            () => n.signOut(d.id),
                            context.l10n.settingsSecSignedOutOne,
                          );
                        }
                      }
                    : null,
              ),
            ),
          ],
        ],
      ),
    );

    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(
        title: context.l10n.settingsSecDevicesTitle,
        children: [
          if (offline)
            Padding(
              padding: EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(
                key: Key('devices-offline'),
                tone: NoteTone.warn,
                icon: 'cloud_off',
                text: context.l10n.settingsSecDevicesOffline,
              ),
            ),
          Text(
            context.l10n.settingsSecDevicesLead,
            style: ts(t.ink2, AppTokens.tBody, h: 1.5),
          ),
          if (async.hasError)
            Padding(
              padding: const EdgeInsets.only(top: AppTokens.s4),
              child:
                  async.error is DevicesActionException &&
                      (async.error as DevicesActionException).error ==
                          DevicesError.unavailable
                  ? NoteBox(
                      key: Key('devices-unavailable'),
                      tone: NoteTone.warn,
                      icon: 'info',
                      text: context.l10n.settingsSecDevicesUnavailable,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NoteBox(
                          key: Key('devices-failed'),
                          tone: NoteTone.danger,
                          icon: 'alert',
                          text: context.l10n.settingsSecDevicesFailed,
                        ),
                        const SizedBox(height: AppTokens.s2),
                        PillButton(
                          key: const Key('devices-retry'),
                          label: context.l10n.settingsSecDevicesRetry,
                          kind: BtnKind.tonal,
                          expand: false,
                          onTap: () => ref.invalidate(devicesProvider),
                        ),
                      ],
                    ),
            )
          else if (data != null) ...[
            SmHead(context.l10n.settingsSecThisDevice),
            SmCard(children: [for (final d in me) row(d)]),
            SmHead(context.l10n.settingsSecOtherDevices),
            if (others.isEmpty)
              Container(
                key: const Key('devices-empty'),
                width: double.infinity,
                padding: const EdgeInsets.all(AppTokens.s4),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(AppTokens.rLg),
                  border: Border.all(color: t.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.settingsSecNoOthers,
                      style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700),
                    ),
                    Text(
                      context.l10n.settingsSecNoOthersSub,
                      style: ts(t.ink3, AppTokens.tSm, h: 1.4),
                    ),
                  ],
                ),
              )
            else ...[
              SmCard(children: [for (final d in others) row(d)]),
              if (!offline) ...[
                const SizedBox(height: AppTokens.s4),
                PillButton(
                  key: const Key('devices-signout-all'),
                  label: context.l10n.settingsSecSignOutAll,
                  kind: BtnKind.dangerSoft,
                  leading: 'logout',
                  onTap: () async {
                    if (await _confirm(
                          context,
                          context.l10n.settingsSecConfirmAllTitle,
                          context.l10n.settingsSecConfirmAllText,
                        ) &&
                        context.mounted) {
                      await _run(
                        context,
                        n.signOutOthers,
                        context.l10n.settingsSecSignedOutAll,
                      );
                    }
                  },
                ),
              ],
            ],
            SmHead(context.l10n.settingsSecWhyHead),
            SmCard(
              padding: const EdgeInsets.all(AppTokens.s4),
              children: [
                for (final w in context.l10n.settingsSecWhy)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppTokens.s2),
                    child: Text(
                      '• $w',
                      style: ts(t.ink2, AppTokens.tSm, h: 1.45),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.s3),
            Text(
              context.l10n.settingsSecPlaceNote,
              style: ts(t.ink3, AppTokens.tXs, h: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
