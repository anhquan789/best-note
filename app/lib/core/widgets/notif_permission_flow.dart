import 'route_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../env/app_env.dart';
import '../../data/providers/reminder_providers.dart';
import '../../data/reminders/reminder_permission.dart';
import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';

/// Luồng xin quyền thông báo: đã cấp → true; chưa hỏi → màn giải thích (SCR-NOTIF-PRIMER, có xem thử thông báo) rồi hộp thoại hệ điều hành
/// (bản debug có hộp thoại MÔ PHỎNG, SCR-NOTIF-OSPROMPT); đã từ chối vĩnh viễn → màn "Thông báo đang tắt" (SCR-NOTIF-DENIED).
/// Trả true khi cuối cùng đã được cấp quyền. Dùng chung cho màn sự kiện (lời nhắc) và Cài đặt › Thông báo.
Future<bool> ensureReminderPermission(BuildContext context, WidgetRef ref) async {
  final coordinator = ref.read(reminderCoordinatorProvider);
  if (coordinator == null) return false; // lời nhắc chưa khả dụng
  var outcome = await coordinator.permission();
  if (outcome == GateOutcome.granted) return true;
  if (!context.mounted) return false;
  if (outcome == GateOutcome.showPrimer) {
    final go = await Navigator.of(context).push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const NotifPrimerPage()));
    if (go != true) return false;
    final svc = ref.read(reminderPermissionServiceProvider);
    if (svc is SimulatedPromptService && (svc as SimulatedPromptService).interactive) {
      if (!context.mounted) return false;
      final allow = await Navigator.of(context).push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const NotifOsPromptPage()));
      (svc as SimulatedPromptService).answerNext(allow == true ? ReminderPermission.granted : ReminderPermission.denied);
    }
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
            constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
            alignment: Alignment.centerLeft,
            child: Semantics(
              button: true,
              label: context.l10n.notifFlowClose,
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
              padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Semantics(header: true, child: Text(title, style: ts(t.ink, AppTokens.tDisplay, w: FontWeight.w800, h: 1.15))),
                const SizedBox(height: AppTokens.s3),
                Text(lead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
                const SizedBox(height: AppTokens.s5),
                body,
              ]),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3 + MediaQuery.paddingOf(context).bottom),
            decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
            child: bar,
          ),
        ]),
      ),
    );
  }
}

/// SCR-NOTIF-PRIMER — giải thích TRƯỚC khi hỏi quyền hệ điều hành, kèm xem thử thông báo. Trả true khi người dùng đồng ý (chưa hỏi hệ điều hành ở đây).
class NotifPrimerPage extends ConsumerStatefulWidget {
  const NotifPrimerPage({super.key});

  @override
  ConsumerState<NotifPrimerPage> createState() => _NotifPrimerPageState();
}

class _NotifPrimerPageState extends ConsumerState<NotifPrimerPage> {
  String? _shown;

  static Map<String, (String, String, String, String)> _samples(AppLocalizations l) => {
    'event': ('bell', l.notifFlowPreviewEvent, l.notifFlowPreviewEventTitle, l.notifFlowPreviewEventBody),
    'task': ('checklist', l.notifFlowPreviewTask, l.notifFlowPreviewTaskTitle, l.notifFlowPreviewTaskBody),
    'comment': ('note', l.notifFlowPreviewComment, l.notifFlowPreviewCommentTitle, l.notifFlowPreviewCommentBody),
  };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget badge(String label) => Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s1h),
          decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('check', color: t.primary), const SizedBox(width: AppTokens.s1h), Text(label, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700))]),
        );
    Widget row(String id, (String, String, String, String) s) {
      final on = _shown == id;
      return Semantics(
        button: true,
        selected: on,
        label: s.$2,
        excludeSemantics: true, onTap: () => setState(() => _shown = id),
        child: GestureDetector(
          key: Key('notif-preview-$id'),
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _shown = id),
          child: Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
            margin: const EdgeInsets.only(bottom: AppTokens.s2),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
            decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: on ? t.primary : t.line, width: on ? AppTokens.strokeStrong : AppTokens.stroke)),
            child: Row(children: [AppIcon.sm(s.$1, color: on ? t.primary : t.ink2), const SizedBox(width: AppTokens.s3), Expanded(child: Text(s.$2, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)))]),
          ),
        ),
      );
    }

    final sample = _shown == null ? null : _samples(context.l10n)[_shown]!;
    return _Frame(
      key: const Key('notif-primer'),
      title: context.l10n.notifFlowPrimerTitle,
      lead: context.l10n.notifFlowPrimerLead(ref.watch(appEnvProvider).appName),
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [badge(context.l10n.notifFlowPrimerBadge1), badge(context.l10n.notifFlowPrimerBadge2), badge(context.l10n.notifFlowPrimerBadge3)]),
        const SizedBox(height: AppTokens.s4),
        Text(context.l10n.notifFlowPreviewHint, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
        const SizedBox(height: AppTokens.s2),
        for (final e in _samples(context.l10n).entries) row(e.key, e.value),
        if (sample != null)
          Container(
            key: const Key('notif-preview-card'),
            margin: const EdgeInsets.only(top: AppTokens.s2),
            padding: const EdgeInsets.all(AppTokens.s3),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line), boxShadow: t.elev1),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.l10n.notifFlowPreviewApp(ref.watch(appEnvProvider).appName), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
              const SizedBox(height: AppTokens.s1),
              Text(sample.$3, key: const Key('notif-preview-title'), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
              Text(sample.$4, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
            ]),
          ),
        const SizedBox(height: AppTokens.s4),
        Text(context.l10n.notifFlowPrimerFoot, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
      ]),
      bar: Column(mainAxisSize: MainAxisSize.min, children: [
        KeyedSubtree(key: const Key('notif-primer-yes'), child: PillButton(label: context.l10n.notifFlowPrimerYes, leading: 'bell', onTap: () => Navigator.of(context).pop(true))),
        const SizedBox(height: AppTokens.s2),
        KeyedSubtree(key: const Key('notif-primer-later'), child: PillButton(label: context.l10n.notifFlowPrimerLater, kind: BtnKind.text, onTap: () => Navigator.of(context).pop(false))),
      ]),
    );
  }
}

/// SCR-NOTIF-OSPROMPT — hộp thoại hệ điều hành MÔ PHỎNG, chỉ ở bản debug với dịch vụ quyền giả tương tác. Trả true khi chọn "Cho phép".
class NotifOsPromptPage extends ConsumerWidget {
  const NotifOsPromptPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    return Scaffold(
      key: const Key('notif-osprompt'),
      backgroundColor: t.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.s5),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                padding: const EdgeInsets.all(AppTokens.s5),
                decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rXl), border: Border.all(color: t.line), boxShadow: t.elev1),
                child: Column(children: [
                  Semantics(header: true, child: Text(context.l10n.notifFlowOsTitle(ref.watch(appEnvProvider).appName), textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w700, h: 1.3))),
                  const SizedBox(height: AppTokens.s2),
                  Text(context.l10n.notifFlowOsBody, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
                  const SizedBox(height: AppTokens.s4),
                  KeyedSubtree(key: const Key('osprompt-allow'), child: PillButton(label: context.l10n.notifFlowOsAllow, onTap: () => Navigator.of(context).pop(true))),
                  const SizedBox(height: AppTokens.s2),
                  KeyedSubtree(key: const Key('osprompt-deny'), child: PillButton(label: context.l10n.notifFlowOsDeny, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop(false))),
                ]),
              ),
              const SizedBox(height: AppTokens.s3),
              Text(context.l10n.notifFlowOsNote, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// SCR-NOTIF-DENIED — thông báo bị tắt ở hệ điều hành: chỉ đường bật lại. Trả true khi sau khi quay về từ Cài đặt đã được cấp.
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
      if (isOnTop(context)) Navigator.of(context).pop(true);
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
          padding: const EdgeInsets.symmetric(vertical: AppTokens.s1h),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: AppTokens.s6 + AppTokens.s1, height: AppTokens.s6 + AppTokens.s1, alignment: Alignment.center, decoration: BoxDecoration(color: t.primarySoft, shape: BoxShape.circle), child: Text('$n', style: ts(t.primary, AppTokens.tSm, w: FontWeight.w800))),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: Padding(padding: const EdgeInsets.only(top: AppTokens.sHalf), child: Text(text, style: ts(t.ink, AppTokens.tBody)))),
          ]),
        );
    return _Frame(
      key: const Key('notif-denied'),
      title: context.l10n.notifFlowDeniedTitle,
      lead: context.l10n.notifFlowDeniedLead,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(context.l10n.notifFlowDeniedSub, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
        const SizedBox(height: AppTokens.s1),
        step(1, context.l10n.notifFlowDeniedStep1),
        step(2, context.l10n.notifFlowDeniedStep2(ref.watch(appEnvProvider).appName)),
        step(3, context.l10n.notifFlowDeniedStep3),
        const SizedBox(height: AppTokens.s2),
        Text(context.l10n.notifFlowDeniedNote, style: ts(t.ink3, AppTokens.tXs)),
        if (_stillOff) ...[const SizedBox(height: AppTokens.s4), NoteBox(key: Key('notif-denied-still-off'), tone: NoteTone.warn, icon: 'bell_off', text: context.l10n.notifFlowDeniedStillOff)],
      ]),
      bar: Column(mainAxisSize: MainAxisSize.min, children: [
        KeyedSubtree(key: const Key('notif-denied-open'), child: PillButton(label: context.l10n.notifFlowDeniedOpen, leading: 'settings', onTap: _busy ? null : _open)),
        const SizedBox(height: AppTokens.s2),
        KeyedSubtree(key: const Key('notif-denied-later'), child: PillButton(label: context.l10n.notifFlowPrimerLater, kind: BtnKind.text, onTap: () => Navigator.of(context).pop(false))),
      ]),
    );
  }
}
