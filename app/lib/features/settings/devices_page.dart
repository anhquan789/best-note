import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/devices_providers.dart';
import '../../data/security/devices.dart';
import 'settings_more_widgets.dart';
import 'settings_security_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-DEVICES — máy đã đăng nhập tài khoản và đăng xuất từ xa. Máy đang cầm không có nút đăng xuất; đăng xuất máy khác cần mạng.
/// Cổng thật (Firebase) chờ M4: release báo "chưa khả dụng".
class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key});

  Future<bool> _confirm(BuildContext context, String title, String text) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            key: const Key('devices-confirm-no'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(SecurityStrings.confirmNo),
          ),
          TextButton(
            key: const Key('devices-confirm-yes'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(SecurityStrings.confirmYes),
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
    String text;
    try {
      await action();
      text = okText;
    } on DevicesActionException catch (e) {
      text = switch (e.error) {
        DevicesError.needsNetwork => SecurityStrings.needsNetwork,
        DevicesError.unavailable => SecurityStrings.devicesUnavailable,
        _ => SecurityStrings.signOutFailed,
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
    final now = ref.watch(clockProvider)().toUtc();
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
                    SecurityStrings.platform(d.platform.index),
                    if (d.place.isNotEmpty) d.place,
                  ].join(' · '),
                  style: ts(t.ink3, AppTokens.tSm, h: 1.4),
                ),
                Text(
                  d.isCurrent
                      ? SecurityStrings.currentBadge
                      : SecurityStrings.lastActive(now, d.lastActiveUtc),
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
              label: SecurityStrings.signOutLabel(d.name),
              child: PillButton(
                key: Key('device-signout-${d.id}'),
                label: SecurityStrings.signOut,
                kind: BtnKind.dangerSoft,
                expand: false,
                small: true,
                onTap: canSignOutDevice(d, offline: offline)
                    ? () async {
                        if (await _confirm(
                              context,
                              SecurityStrings.confirmOneTitle(d.name),
                              SecurityStrings.confirmOneText,
                            ) &&
                            context.mounted) {
                          await _run(
                            context,
                            () => n.signOut(d.id),
                            SecurityStrings.signedOutOne,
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
        title: SecurityStrings.devicesTitle,
        children: [
          if (offline)
            const Padding(
              padding: EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(
                key: Key('devices-offline'),
                tone: NoteTone.warn,
                icon: 'cloud_off',
                text: SecurityStrings.devicesOffline,
              ),
            ),
          Text(
            SecurityStrings.devicesLead,
            style: ts(t.ink2, AppTokens.tBody, h: 1.5),
          ),
          if (async.hasError)
            Padding(
              padding: const EdgeInsets.only(top: AppTokens.s4),
              child:
                  async.error is DevicesActionException &&
                      (async.error as DevicesActionException).error ==
                          DevicesError.unavailable
                  ? const NoteBox(
                      key: Key('devices-unavailable'),
                      tone: NoteTone.warn,
                      icon: 'info',
                      text: SecurityStrings.devicesUnavailable,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const NoteBox(
                          key: Key('devices-failed'),
                          tone: NoteTone.danger,
                          icon: 'alert',
                          text: SecurityStrings.devicesFailed,
                        ),
                        const SizedBox(height: AppTokens.s2),
                        PillButton(
                          key: const Key('devices-retry'),
                          label: SecurityStrings.devicesRetry,
                          kind: BtnKind.tonal,
                          expand: false,
                          onTap: () => ref.invalidate(devicesProvider),
                        ),
                      ],
                    ),
            )
          else if (data != null) ...[
            const SmHead(SecurityStrings.thisDevice),
            SmCard(children: [for (final d in me) row(d)]),
            const SmHead(SecurityStrings.otherDevices),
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
                      SecurityStrings.noOthers,
                      style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700),
                    ),
                    Text(
                      SecurityStrings.noOthersSub,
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
                  label: SecurityStrings.signOutAll,
                  kind: BtnKind.dangerSoft,
                  leading: 'logout',
                  onTap: () async {
                    if (await _confirm(
                          context,
                          SecurityStrings.confirmAllTitle,
                          SecurityStrings.confirmAllText,
                        ) &&
                        context.mounted) {
                      await _run(
                        context,
                        n.signOutOthers,
                        SecurityStrings.signedOutAll,
                      );
                    }
                  },
                ),
              ],
            ],
            const SmHead(SecurityStrings.whyHead),
            SmCard(
              padding: const EdgeInsets.all(AppTokens.s4),
              children: [
                for (final w in SecurityStrings.why)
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
              SecurityStrings.placeNote,
              style: ts(t.ink3, AppTokens.tXs, h: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
