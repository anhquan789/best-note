import '../../l10n/formats.dart';
import '../../core/state/today.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/late_toast.dart';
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
import '../../l10n/l10n.dart';

/// SCR-NOTIF-LIST — hộp thông báo: nhóm theo ngày, chấm chưa đọc (chạm hoặc vuốt phải để đánh dấu đã đọc), biểu ngữ ngoại tuyến và "thông báo đẩy đang tắt",
/// mục đã mất quyền xem chỉ hiện câu bảo vệ (không lộ nội dung).
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  /// Chip lọc: false = "Tất cả", true = "Chưa đọc".
  bool _unreadOnly = false;

  String _icon(NotifyKind k) => switch (k) {
        NotifyKind.invited => 'user_plus',
        NotifyKind.changed => 'clock',
        NotifyKind.reminder => 'bell',
        NotifyKind.mention => 'user',
        NotifyKind.task => 'checklist',
        NotifyKind.reply => 'note',
      };

  String _time(String lang, InboxItem e, DateTime now, String tz, InboxDay day) {
    final w = wallTime(e.atUtc, tz);
    if (day == InboxDay.earlier) return formatMonthDay(lang, w);
    return formatClock(lang, w.hour, w.minute);
  }

  /// Đánh dấu đã đọc; không được thì báo, kể cả khi đã rời màn.
  Future<void> _mark(LateToast late, Future<bool> Function() op) async {
    if (!await op()) late.show(late.l10n.errActionFailed);
  }

  Future<void> _open(BuildContext context, WidgetRef ref, InboxItem e) async {
    final late = LateToast(context);
    final inbox = ref.read(inboxProvider.notifier);
    if (e.hidden) {
      await showEventSheet<void>(context, (ctx) {
        final t = ctx.tokens;
        final d = displayText(e, ctx.l10n);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.s5),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Semantics(header: true, child: Text(d.title, key: const Key('hidden-title'), style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
              const SizedBox(height: AppTokens.s2),
              Text(d.body, maxLines: 10, overflow: TextOverflow.ellipsis, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
              const SizedBox(height: AppTokens.s4),
              PillButton(label: context.l10n.notifUnderstood, onTap: () => Navigator.of(ctx).pop()),
            ]),
          ),
        );
      });
    }
    await _mark(late, () => inbox.markRead(e.id));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final inbox = ref.watch(inboxProvider);
    final offline = ref.watch(offlineProvider);
    final perm = ref.watch(notificationPermissionProvider).asData?.value;
    final pushOff = perm != null && perm != ReminderPermission.granted;
    final now = watchToday(ref).toUtc();
    final tz = ref.watch(viewerTzProvider);
    final items = inbox.asData?.value;
    final unread = items == null ? 0 : unreadCount(items);

    Widget body;
    if (inbox.isLoading && !inbox.hasValue) {
      body = Semantics(label: context.l10n.notifLoading, container: true, child: const Padding(padding: EdgeInsets.all(AppTokens.s5), child: Center(child: CircularProgressIndicator())));
    } else if (inbox.hasError && !inbox.hasValue) {
      final unavailable = inbox.error is InboxException && (inbox.error! as InboxException).error == InboxError.unavailable;
      body = StateBlock(
        art: const ToneArt(icon: 'cloud_off', tone: NoteTone.warn),
        title: unavailable ? context.l10n.notifTitle : context.l10n.notifErrorTitle,
        text: unavailable ? context.l10n.notifUnavailable : context.l10n.notifErrorText,
        actions: [if (!unavailable) PillButton(label: context.l10n.notifRetry, expand: false, onTap: () => ref.invalidate(inboxProvider))],
      );
    } else if (items!.isEmpty) {
      body = StateBlock(art: ToneArt(icon: 'bell', tone: NoteTone.neutral), title: context.l10n.notifEmptyTitle, text: context.l10n.notifEmptyText);
    } else if (_unreadOnly && unread == 0) {
      body = StateBlock(art: const ToneArt(icon: 'check', tone: NoteTone.ok), title: context.l10n.notifCaughtUpTitle, text: context.l10n.notifCaughtUpText);
    } else {
      final shown = _unreadOnly ? [for (final e in items) if (!e.read) e] : items;
      final groups = groupInbox(shown, nowUtc: now, viewerTz: tz);
      final labels = {InboxDay.today: context.l10n.notifToday, InboxDay.yesterday: context.l10n.notifYesterday, InboxDay.earlier: context.l10n.notifEarlier};
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final day in InboxDay.values)
          if (groups[day] != null) ...[
            Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s4, AppTokens.s5, AppTokens.s2), child: Semantics(header: true, child: Text(labels[day]!.toUpperCase(), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6)))),
            Container(
              key: Key('notif-card-${day.name}'),
              margin: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
              child: Column(children: [
                for (final (n, e) in groups[day]!.indexed)
                  _Row(
                    item: e,
                    first: n == 0,
                    icon: _icon(e.kind),
                    time: _time(context.l10n.localeName, e, now, tz, day),
                    onOpen: () => _open(context, ref, e),
                    onMarkRead: () => _mark(LateToast(context), () => ref.read(inboxProvider.notifier).markRead(e.id)),
                  ),
              ]),
            ),
          ],
        Padding(padding: const EdgeInsets.all(AppTokens.s5), child: Text(context.l10n.notifHint, style: ts(t.ink3, AppTokens.tXs, h: 1.4))),
      ]);
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.notifBack,
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => context.canPop() ? context.pop() : context.go('/notes'), child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('arrow_left', color: t.ink)))),
              ),
              Expanded(child: Semantics(header: true, child: Text(context.l10n.notifTitle, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)))),
              if (unread > 0)
                Semantics(
                  button: true,
                  label: context.l10n.notifMarkAll,
                  child: GestureDetector(
                    key: const Key('mark-all'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _mark(LateToast(context), ref.read(inboxProvider.notifier).markAllRead),
                    child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('check', color: t.primary))),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.only(bottom: AppTokens.s6), children: [
              if (offline) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2), child: NoteBox(key: Key('offline-note'), tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.notifOffline)),
              if (pushOff)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    NoteBox(key: Key('push-off-note'), tone: NoteTone.info, icon: 'bell_off', text: context.l10n.notifPushOff),
                    const SizedBox(height: AppTokens.s1),
                    PillButton(key: const Key('how-to-enable'), label: context.l10n.notifHowToEnable, kind: BtnKind.tonal, expand: false, onTap: () async {
                      await ensureReminderPermission(context, ref);
                      ref.invalidate(notificationPermissionProvider);
                    }),
                  ]),
                ),
              if (items != null && items.isNotEmpty) _FilterChips(unreadOnly: _unreadOnly, unread: unread, onChanged: (v) => setState(() => _unreadOnly = v)),
              body,
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item, required this.first, required this.icon, required this.time, required this.onOpen, required this.onMarkRead});
  final InboxItem item;
  final bool first;
  final String icon, time;
  final VoidCallback onOpen, onMarkRead;

  Color _badgeColor(AppTokens t) => switch (item.kind) {
        NotifyKind.invited => t.primary,
        NotifyKind.changed => t.warn,
        NotifyKind.reminder => t.accent,
        NotifyKind.mention => t.info,
        NotifyKind.task => t.success,
        NotifyKind.reply => t.ink2,
      };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final d = displayText(item, context.l10n);
    // Avatar người gửi chỉ khi biết người gửi và nội dung không bị ẩn (mục mất quyền không lộ tên).
    final actor = item.hidden ? null : item.actorName;
    final avatar = actor == null
        ? Container(width: AppTokens.touchMin - AppTokens.s2, height: AppTokens.touchMin - AppTokens.s2, alignment: Alignment.center, decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle), child: AppIcon.sm(icon, color: t.ink2))
        : Stack(clipBehavior: Clip.none, children: [
            KeyedSubtree(key: Key('row-avatar-${item.id}'), child: SheetAvatar(initial: actor.characters.first.toUpperCase(), colorIndex: actor.codeUnits.fold<int>(0, (a, b) => a + b), size: AppTokens.touchMin - AppTokens.s2)),
            PositionedDirectional(
              end: -AppTokens.s1,
              bottom: -AppTokens.s1,
              child: Container(
                key: Key('row-badge-${item.id}'),
                width: AppTokens.d22,
                height: AppTokens.d22,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _badgeColor(t), shape: BoxShape.circle, border: Border.all(color: t.surface, width: AppTokens.sHalf)),
                child: AppIcon.sm(icon, color: t.onColor),
              ),
            ),
          ]);
    Widget pill(Key key, String text, Color bg, Color fg, {String? lead}) => Container(
          key: key,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.d1p5),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (lead != null) ...[AppIcon.sm(lead, color: fg), const SizedBox(width: AppTokens.s1)],
            Text(text, style: ts(fg, AppTokens.tXs, w: FontWeight.w700)),
          ]),
        );
    final row = Semantics(
      button: true,
      label: '${d.title}. ${d.body}. $time${item.read ? '' : '. ${context.l10n.notifNew}'}',
      excludeSemantics: true,
      onTap: onOpen,
      // Chấm "đã đọc" là con đã bị loại khỏi cây trợ năng: đưa thành thao tác riêng của dòng.
      customSemanticsActions: item.read ? null : {CustomSemanticsAction(label: context.l10n.notifMarkRead): onMarkRead},
      child: GestureDetector(
        key: Key('inbox-${item.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: Container(
          key: Key('row-bg-${item.id}'),
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          decoration: BoxDecoration(
            gradient: item.read ? null : LinearGradient(colors: [t.primarySoft, t.surface], stops: const [0, AppTokens.notifUnreadFade]),
            border: first ? null : Border(top: BorderSide(color: t.line)),
          ),
          padding: const EdgeInsetsDirectional.fromSTEB(AppTokens.s4, AppTokens.s3, 0, AppTokens.s3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: AppTokens.sHalf), child: avatar),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Chữ do người khác viết (tên, bình luận) nên vẫn chặn, nhưng đủ dòng cho cỡ chữ 200% ở 300 px (Q347).
                Text(d.title, maxLines: 6, overflow: TextOverflow.ellipsis, style: ts(item.read ? t.ink2 : t.ink, AppTokens.tBody, w: item.read ? FontWeight.w500 : FontWeight.w700, h: 1.3)),
                const SizedBox(height: AppTokens.s1),
                Text(d.body, maxLines: 10, overflow: TextOverflow.ellipsis, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
                const SizedBox(height: AppTokens.s1),
                Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s1, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(time, style: ts(t.ink3, AppTokens.tXs)),
                  if (!item.read) pill(Key('row-new-${item.id}'), context.l10n.notifNew, t.warnSoft, t.warn),
                  if (item.hidden) pill(Key('row-noaccess-${item.id}'), context.l10n.notifNoAccess, t.dangerSoft, t.danger, lead: 'lock'),
                ]),
              ]),
            ),
            if (!item.read)
              GestureDetector(
                key: Key('dot-${item.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: onMarkRead,
                child: SizedBox(width: AppTokens.touchMin + AppTokens.s1, height: AppTokens.touchMin, child: Center(child: Container(width: AppTokens.s3, height: AppTokens.s3, decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle)))),
              )
            else
              const SizedBox(width: AppTokens.s4),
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

/// Chip lọc đầu hộp thông báo: "Tất cả" và "Chưa đọc · N" (N là số chưa đọc thật).
class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.unreadOnly, required this.unread, required this.onChanged});
  final bool unreadOnly;
  final int unread;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget chip(String key, String label, bool on, VoidCallback tap) => Semantics(
          button: true,
          selected: on,
          label: label,
          onTap: tap,
          excludeSemantics: true,
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14, vertical: AppTokens.s2),
                decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: on ? Border.all(color: t.primary, width: AppTokens.d1p5) : null),
                child: Text(label, style: ts(on ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w600)),
              ),
            ),
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
      child: Row(children: [
        chip('notif-filter-all', context.l10n.notifFilterAll, !unreadOnly, () => onChanged(false)),
        const SizedBox(width: AppTokens.s2),
        chip('notif-filter-unread', context.l10n.notifFilterUnread(unread), unreadOnly, () => onChanged(true)),
      ]),
    );
  }
}
