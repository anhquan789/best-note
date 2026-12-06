import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/notif_permission_flow.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/state_block.dart';
import '../../data/notifications/inbox.dart';
import '../../data/notifications/notification_prefs.dart';
import '../../data/providers/inbox_providers.dart';
import '../../data/providers/notification_prefs_providers.dart';
import '../../data/reminders/reminder_permission.dart';
import '../../data/repositories/notification_inbox_repository.dart';
import 'notifications_strings.dart';

/// SCR-NOTIF-LIST — hộp thông báo: nhóm theo ngày, chấm chưa đọc (chạm hoặc vuốt phải để đánh dấu đã đọc), biểu ngữ ngoại tuyến và "thông báo đẩy đang tắt",
/// mục đã mất quyền xem chỉ hiện câu bảo vệ (không lộ nội dung).
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  String _icon(NotifyKind k) => switch (k) {
        NotifyKind.invited => 'user_plus',
        NotifyKind.changed => 'clock',
        NotifyKind.reminder => 'bell',
        NotifyKind.mention => 'user',
        NotifyKind.task => 'checklist',
        NotifyKind.reply => 'note',
      };

  String _time(InboxItem e, DateTime now, String tz, InboxDay day) {
    final w = wallTime(e.atUtc, tz);
    String two(int n) => n.toString().padLeft(2, '0');
    if (day == InboxDay.earlier) return '${two(w.day)}/${two(w.month)}';
    return '${two(w.hour)}:${two(w.minute)}';
  }

  Future<void> _open(BuildContext context, WidgetRef ref, InboxItem e) async {
    if (e.hidden) {
      await showEventSheet<void>(context, (ctx) {
        final t = ctx.tokens;
        final d = displayText(e);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.s5),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Semantics(header: true, child: Text(d.title, key: const Key('hidden-title'), style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
              const SizedBox(height: AppTokens.s2),
              Text(d.body, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
              const SizedBox(height: AppTokens.s4),
              PillButton(label: NotificationsStrings.understood, onTap: () => Navigator.of(ctx).pop()),
            ]),
          ),
        );
      });
    }
    await ref.read(inboxProvider.notifier).markRead(e.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final inbox = ref.watch(inboxProvider);
    final offline = ref.watch(offlineProvider);
    final perm = ref.watch(notificationPermissionProvider).asData?.value;
    final pushOff = perm != null && perm != ReminderPermission.granted;
    final now = ref.watch(clockProvider)().toUtc();
    final tz = ref.watch(viewerTzProvider);
    final items = inbox.asData?.value;
    final unread = items == null ? 0 : unreadCount(items);

    Widget body;
    if (inbox.isLoading && !inbox.hasValue) {
      body = Semantics(label: NotificationsStrings.loading, container: true, child: const Padding(padding: EdgeInsets.all(AppTokens.s5), child: Center(child: CircularProgressIndicator())));
    } else if (inbox.hasError && !inbox.hasValue) {
      final unavailable = inbox.error is InboxException && (inbox.error! as InboxException).error == InboxError.unavailable;
      body = StateBlock(
        art: const ToneArt(icon: 'cloud_off', tone: NoteTone.warn),
        title: unavailable ? NotificationsStrings.title : NotificationsStrings.errorTitle,
        text: unavailable ? NotificationsStrings.unavailable : NotificationsStrings.errorText,
        actions: [if (!unavailable) PillButton(label: NotificationsStrings.retry, expand: false, onTap: () => ref.invalidate(inboxProvider))],
      );
    } else if (items!.isEmpty) {
      body = const StateBlock(art: ToneArt(icon: 'bell', tone: NoteTone.neutral), title: NotificationsStrings.emptyTitle, text: NotificationsStrings.emptyText);
    } else {
      final groups = groupInbox(items, nowUtc: now, viewerTz: tz);
      final labels = {InboxDay.today: NotificationsStrings.today, InboxDay.yesterday: NotificationsStrings.yesterday, InboxDay.earlier: NotificationsStrings.earlier};
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final day in InboxDay.values)
          if (groups[day] != null) ...[
            Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s4, AppTokens.s5, AppTokens.s2), child: Semantics(header: true, child: Text(labels[day]!.toUpperCase(), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6)))),
            for (final e in groups[day]!)
              _Row(
                item: e,
                icon: _icon(e.kind),
                time: _time(e, now, tz, day),
                onOpen: () => _open(context, ref, e),
                onMarkRead: () => ref.read(inboxProvider.notifier).markRead(e.id),
              ),
          ],
        Padding(padding: const EdgeInsets.all(AppTokens.s5), child: Text(NotificationsStrings.hint, style: ts(t.ink3, AppTokens.tXs, h: 1.4))),
      ]);
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SizedBox(
            height: AppTokens.touchLg,
            child: Row(children: [
              Semantics(
                button: true,
                label: NotificationsStrings.back,
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => context.canPop() ? context.pop() : context.go('/notes'), child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('arrow_left', color: t.ink)))),
              ),
              Expanded(child: Semantics(header: true, child: Text(NotificationsStrings.title, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)))),
              if (unread > 0)
                Semantics(
                  button: true,
                  label: NotificationsStrings.markAll,
                  child: GestureDetector(
                    key: const Key('mark-all'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => ref.read(inboxProvider.notifier).markAllRead(),
                    child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('check', color: t.primary))),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.only(bottom: AppTokens.s6), children: [
              if (offline) const Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2), child: NoteBox(key: Key('offline-note'), tone: NoteTone.warn, icon: 'cloud_off', text: NotificationsStrings.offline)),
              if (pushOff)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const NoteBox(key: Key('push-off-note'), tone: NoteTone.info, icon: 'bell_off', text: NotificationsStrings.pushOff),
                    const SizedBox(height: AppTokens.s1),
                    PillButton(key: const Key('how-to-enable'), label: NotificationsStrings.howToEnable, kind: BtnKind.tonal, expand: false, onTap: () async {
                      await ensureReminderPermission(context, ref);
                      ref.invalidate(notificationPermissionProvider);
                    }),
                  ]),
                ),
              body,
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item, required this.icon, required this.time, required this.onOpen, required this.onMarkRead});
  final InboxItem item;
  final String icon, time;
  final VoidCallback onOpen, onMarkRead;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final d = displayText(item);
    final row = Semantics(
      button: true,
      label: '${d.title}. ${d.body}. $time${item.read ? '' : '. ${NotificationsStrings.unreadLabel}'}',
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('inbox-${item.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          color: item.read ? t.bg : t.primarySoft,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s5, vertical: AppTokens.s3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: AppTokens.touchMin - AppTokens.s2, height: AppTokens.touchMin - AppTokens.s2, alignment: Alignment.center, decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle), child: AppIcon.sm(item.hidden ? 'lock' : icon, color: t.ink2)),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: item.read ? FontWeight.w500 : FontWeight.w700, h: 1.3)),
                const SizedBox(height: AppTokens.s1),
                Text(d.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
              ]),
            ),
            const SizedBox(width: AppTokens.s2),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(time, style: ts(t.ink3, AppTokens.tXs)),
              if (!item.read)
                GestureDetector(
                  key: Key('dot-${item.id}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onMarkRead,
                  child: SizedBox(width: AppTokens.touchMin, height: AppTokens.touchMin - AppTokens.s3, child: Align(alignment: Alignment.centerRight, child: Container(width: AppTokens.s3, height: AppTokens.s3, decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle)))),
                ),
            ]),
          ]),
        ),
      ),
    );
    if (item.read) return row;
    return Dismissible(
      key: ValueKey('swipe-${item.id}'),
      direction: DismissDirection.startToEnd,
      confirmDismiss: (_) async {
        onMarkRead();
        return false;
      },
      background: Container(color: t.primarySoft, alignment: Alignment.centerLeft, padding: const EdgeInsets.only(left: AppTokens.s5), child: AppIcon('check', color: t.primary)),
      child: row,
    );
  }
}
