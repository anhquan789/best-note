import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/notif_permission_flow.dart';
import '../../data/notifications/notification_prefs.dart';
import '../../data/providers/notification_prefs_providers.dart';
import '../../data/providers/reminder_providers.dart';
import '../../data/reminders/reminder_permission.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-NOTIF — thông báo theo loại, giờ yên lặng, quyền hệ điều hành.
/// TODO: "Lời nhắc mặc định" và "Gửi thử một thông báo" của prototype chưa làm (cần plugin thông báo thật).
class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});

  static String _hm(double v) {
    final h = v.floor(), m = ((v - h) * 60).round();
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  static const _events = [
    (NotifyKind.invited, 'user_plus', SettingsStrings.notifInvited, SettingsStrings.notifInvitedSub),
    (NotifyKind.changed, 'clock', SettingsStrings.notifChanged, SettingsStrings.notifChangedSub),
    (NotifyKind.reminder, 'bell', SettingsStrings.notifReminder, SettingsStrings.notifReminderSub),
  ];
  static const _collab = [
    (NotifyKind.mention, 'user', SettingsStrings.notifMention, SettingsStrings.notifMentionSub),
    (NotifyKind.task, 'checklist', SettingsStrings.notifTask, SettingsStrings.notifTaskSub),
    (NotifyKind.reply, 'note', SettingsStrings.notifReply, SettingsStrings.notifReplySub),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final p = ref.watch(notificationPrefsProvider);
    final n = ref.read(notificationPrefsProvider.notifier);
    final perm = ref.watch(notificationPermissionProvider).asData?.value;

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

    Widget head(String s) => Padding(padding: const EdgeInsets.only(top: AppTokens.s6, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(s, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))));

    Widget kinds(List<(NotifyKind, String, String, String)> list) => card([for (final (k, icon, title, sub) in list) toggleRow('notif-kind-${k.name}', icon, title, sub, p.isOn(k), () => n.setKind(k, !p.isOn(k)))]);

    final denied = perm == ReminderPermission.denied || perm == ReminderPermission.permanentlyDenied;
    final granted = perm == ReminderPermission.granted;
    final available = ref.watch(remindersAvailableProvider);
    Future<void> runFlow() async {
      await ensureReminderPermission(context, ref);
      ref.invalidate(notificationPermissionProvider);
    }

    Future<void> showGuide() async {
      await Navigator.of(context).push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const NotifDeniedPage()));
      ref.invalidate(notificationPermissionProvider);
    }

    Widget permCard() {
      final tone = denied ? t.warnSoft : (granted ? t.successSoft : t.surface2);
      final fg = denied ? t.warn : (granted ? t.success : t.ink2);
      return Container(
        key: Key(denied ? 'notif-perm-denied' : (granted ? 'notif-perm-ok' : 'notif-perm-unknown')),
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(AppTokens.rLg)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AppIcon(denied ? 'bell_off' : 'bell', color: fg),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(denied ? SettingsStrings.notifPermOff : (granted ? SettingsStrings.notifPermOn : SettingsStrings.notifPermUnknown), style: ts(fg, AppTokens.tBody, w: FontWeight.w800)),
              const SizedBox(height: AppTokens.s1),
              Text(!available ? SettingsStrings.notifPermUnavailable : (denied ? SettingsStrings.notifPermOffSub : SettingsStrings.notifPermOnSub), style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
              if (denied && available) ...[
                const SizedBox(height: AppTokens.s2),
                Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
                  PillButton(key: const Key('notif-perm-open-settings'), label: SettingsStrings.notifPermHow, kind: BtnKind.tonal, small: true, height: AppTokens.touchMin, expand: false, onTap: () => ref.read(reminderPermissionServiceProvider)?.openSettings()),
                  PillButton(key: const Key('notif-perm-guide'), label: SettingsStrings.notifPermGuide, kind: BtnKind.outline, small: true, height: AppTokens.touchMin, expand: false, onTap: showGuide),
                ]),
              ],
              if (!denied && !granted && available) ...[
                const SizedBox(height: AppTokens.s2),
                PillButton(key: const Key('notif-perm-enable'), label: SettingsStrings.notifPermEnable, leading: 'bell', small: true, height: AppTokens.touchMin, expand: false, onTap: runFlow),
              ],
            ]),
          ),
        ]),
      );
    }

    Widget slider(String id, String label, double v, void Function(double) onChanged) => Padding(
          padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0),
          child: Column(children: [
            Row(children: [Expanded(child: Text(label, style: ts(t.ink2, AppTokens.tSm))), Text(_hm(v), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800))]),
            Slider(key: Key(id), min: 0, max: 23.5, divisions: 47, value: v, label: _hm(v), activeColor: t.primary, inactiveColor: t.surface3, onChanged: onChanged),
          ]),
        );

    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: SettingsStrings.notifTitle, children: [
        permCard(),
        head(SettingsStrings.notifEvents),
        kinds(_events),
        head(SettingsStrings.notifCollab),
        kinds(_collab),
        head(SettingsStrings.notifQuiet),
        card([
          toggleRow('notif-quiet', 'moon', SettingsStrings.notifQuietTitle, SettingsStrings.notifQuietSub, p.quiet.enabled, () => n.setQuiet(QuietHours(enabled: !p.quiet.enabled, start: p.quiet.start, end: p.quiet.end))),
          if (p.quiet.enabled) ...[
            slider('notif-quiet-start', SettingsStrings.notifQuietFrom, p.quiet.start, (v) => n.setQuiet(QuietHours(enabled: true, start: v, end: p.quiet.end))),
            slider('notif-quiet-end', SettingsStrings.notifQuietTo, p.quiet.end, (v) => n.setQuiet(QuietHours(enabled: true, start: p.quiet.start, end: v))),
          ],
        ]),
        const SizedBox(height: AppTokens.s3),
        Text(SettingsStrings.notifFoot, style: ts(t.ink3, AppTokens.tXs, h: 1.5)),
      ]),
    );
  }
}
