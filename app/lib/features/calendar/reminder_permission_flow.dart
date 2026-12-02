import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/reminder_providers.dart';
import '../../data/reminders/reminder_permission.dart';
import 'calendar_strings.dart';

/// Luồng xin quyền thông báo cho lời nhắc: đã cấp → true; chưa hỏi → màn giải thích (NOTIF-PRIMER) rồi hộp thoại hệ điều hành;
/// đã từ chối vĩnh viễn → màn "Thông báo đang tắt" (NOTIF-DENIED). Trả true khi cuối cùng đã được cấp quyền.
/// Chưa có phần xem thử thông báo trên màn hình khóa của prototype.
Future<bool> ensureReminderPermission(BuildContext context, WidgetRef ref) async {
  final coordinator = ref.read(reminderCoordinatorProvider);
  if (coordinator == null) return false; // lời nhắc chưa khả dụng
  var outcome = await coordinator.permission();
  if (outcome == GateOutcome.granted) return true;
  if (!context.mounted) return false;
  if (outcome == GateOutcome.showPrimer) {
    final go = await Navigator.of(context).push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const NotifPrimerPage()));
    if (go != true) return false;
    outcome = await coordinator.requestAfterPrimer();
    if (outcome == GateOutcome.granted) return true;
    if (outcome != GateOutcome.openSettings || !context.mounted) return false;
  }
  if (outcome == GateOutcome.openSettings) {
    return await Navigator.of(context).push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const NotifDeniedPage())) ?? false;
  }
  return false;
}

class _Frame extends StatelessWidget {
  const _Frame({super.key, required this.title, required this.lead, required this.body, required this.bar});
  final String title, lead;
  final Widget body, bar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(children: [
          Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            child: Semantics(
              button: true,
              label: CalendarStrings.close,
              child: GestureDetector(
                key: const Key('notif-close'),
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pop(false),
                child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('x', color: t.ink))),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Semantics(header: true, child: Text(title, style: ts(t.ink, 28, w: FontWeight.w800, h: 1.15))),
                const SizedBox(height: 12),
                Text(lead, style: ts(t.ink2, 16, h: 1.5)),
                const SizedBox(height: 20),
                body,
              ]),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
            decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
            child: bar,
          ),
        ]),
      ),
    );
  }
}

/// NOTIF-PRIMER — giải thích TRƯỚC khi hỏi quyền hệ điều hành. Trả true khi người dùng đồng ý (chưa hỏi hệ điều hành ở đây).
class NotifPrimerPage extends StatelessWidget {
  const NotifPrimerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget badge(String label) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('check', color: t.primary), const SizedBox(width: 6), Text(label, style: ts(t.primary, 14, w: FontWeight.w700))]),
        );
    return _Frame(
      key: const Key('notif-primer'),
      title: CalendarStrings.primerTitle,
      lead: CalendarStrings.primerLead,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [badge(CalendarStrings.primerBadge1), badge(CalendarStrings.primerBadge2), badge(CalendarStrings.primerBadge3)]),
        const SizedBox(height: 16),
        Text(CalendarStrings.primerFoot, style: ts(t.ink3, 14, h: 1.4)),
      ]),
      bar: Column(mainAxisSize: MainAxisSize.min, children: [
        KeyedSubtree(key: const Key('notif-primer-yes'), child: PillButton(label: CalendarStrings.primerYes, leading: 'bell', onTap: () => Navigator.of(context).pop(true))),
        const SizedBox(height: 8),
        KeyedSubtree(key: const Key('notif-primer-later'), child: PillButton(label: CalendarStrings.primerLater, kind: BtnKind.text, onTap: () => Navigator.of(context).pop(false))),
      ]),
    );
  }
}

/// NOTIF-DENIED — thông báo bị tắt ở hệ điều hành: chỉ đường bật lại. Trả true khi sau khi quay về từ Cài đặt đã được cấp.
class NotifDeniedPage extends ConsumerStatefulWidget {
  const NotifDeniedPage({super.key});

  @override
  ConsumerState<NotifDeniedPage> createState() => _NotifDeniedPageState();
}

class _NotifDeniedPageState extends ConsumerState<NotifDeniedPage> {
  bool _stillOff = false, _busy = false;

  Future<void> _open() async {
    setState(() => _busy = true);
    final outcome = await ref.read(reminderCoordinatorProvider)?.openSettings();
    if (!mounted) return;
    if (outcome == GateOutcome.granted) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _stillOff = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget step(int n, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 28, height: 28, alignment: Alignment.center, decoration: BoxDecoration(color: t.primarySoft, shape: BoxShape.circle), child: Text('$n', style: ts(t.primary, 14, w: FontWeight.w800))),
            const SizedBox(width: 12),
            Expanded(child: Padding(padding: const EdgeInsets.only(top: 3), child: Text(text, style: ts(t.ink, 16)))),
          ]),
        );
    return _Frame(
      key: const Key('notif-denied'),
      title: CalendarStrings.deniedTitle,
      lead: CalendarStrings.deniedLead,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(CalendarStrings.deniedSub, style: ts(t.ink2, 14, w: FontWeight.w600)),
        const SizedBox(height: 4),
        step(1, CalendarStrings.deniedStep1),
        step(2, CalendarStrings.deniedStep2),
        step(3, CalendarStrings.deniedStep3),
        const SizedBox(height: 8),
        Text(CalendarStrings.deniedNote, style: ts(t.ink3, 12)),
        if (_stillOff) ...[const SizedBox(height: 16), const NoteBox(key: Key('notif-denied-still-off'), tone: NoteTone.warn, icon: 'bell_off', text: CalendarStrings.deniedStillOff)],
      ]),
      bar: Column(mainAxisSize: MainAxisSize.min, children: [
        KeyedSubtree(key: const Key('notif-denied-open'), child: PillButton(label: CalendarStrings.deniedOpen, leading: 'settings', onTap: _busy ? null : _open)),
        const SizedBox(height: 8),
        KeyedSubtree(key: const Key('notif-denied-later'), child: PillButton(label: CalendarStrings.primerLater, kind: BtnKind.text, onTap: () => Navigator.of(context).pop(false))),
      ]),
    );
  }
}
