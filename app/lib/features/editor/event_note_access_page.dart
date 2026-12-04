import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/workspace_role.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/meeting/note_access.dart';
import '../../data/providers/event_note_source_providers.dart';
import '../../data/providers/members_providers.dart';
import 'event_note_strings.dart';

/// SCR-EVN-ACCESS: ai xem/bình luận/sửa được ghi chú thuộc sự kiện. Quyền theo vai trò trong không gian, không theo danh sách người được mời.
class EventNoteAccessPage extends ConsumerWidget {
  const EventNoteAccessPage({super.key, required this.noteId});
  final String noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final members = ref.watch(membersProvider);
    final attendees = ref.watch(eventNoteSourceProvider(noteId))?.event.attendees.toSet() ?? const <String>{};
    final me = ref.watch(meIdProvider);
    final Widget body = members.when(
      skipLoadingOnRefresh: true,
      loading: () => const SingleChildScrollView(child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: EventNoteStrings.loadError,
        text: '',
        actions: [PillButton(label: EventNoteStrings.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(membersProvider))],
      ),
      data: (list) {
        final rows = accessRows(list, attendeeIds: attendees, meId: me);
        return ListView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
          children: [
            Text(EventNoteStrings.accessIntro, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
            const SizedBox(height: AppTokens.s3),
            const NoteBox(icon: 'info', text: EventNoteStrings.accessNote),
            const SizedBox(height: AppTokens.s3),
            if (rows.isEmpty) Text(EventNoteStrings.noMembers, key: const Key('access-empty'), style: ts(t.ink3, AppTokens.tSm)),
            for (final r in rows) _Row(key: Key('access-${r.member.id}'), row: r),
            const SizedBox(height: AppTokens.s3),
            Text(EventNoteStrings.accessNotMember, key: const Key('access-outsider'), style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
          ],
        );
      },
    );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: EventNoteStrings.accessTitle, backLabel: EventNoteStrings.accessBack, onBack: () => context.canPop() ? context.pop() : context.go('/notes/edit/$noteId')),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({super.key, required this.row});
  final AccessRow row;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final m = row.member;
    final a = row.access;
    final perms = [if (a.view) EventNoteStrings.canView, if (a.comment) EventNoteStrings.canComment, if (a.edit) EventNoteStrings.canEdit];
    final palette = t.eventColors;
    return Semantics(
      container: true,
      label: EventNoteStrings.rowLabel(row.isMe ? '${m.name} (${EventNoteStrings.me})' : m.name, m.role.label, perms.isEmpty ? EventNoteStrings.none : perms.join(', ')),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
        child: Row(children: [
          Container(
            width: AppTokens.touchMin,
            height: AppTokens.touchMin,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: palette[m.colorIndex % palette.length], shape: BoxShape.circle),
            child: Text(m.initial, style: ts(t.onColor, AppTokens.tBody, w: FontWeight.w800, h: 1)),
          ),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(row.isMe ? '${m.name} · ${EventNoteStrings.me}' : m.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
              Text(m.role.label + (row.inEvent ? ' · ${EventNoteStrings.inEvent}' : ''), style: ts(t.ink3, AppTokens.tSm)),
            ]),
          ),
          Wrap(spacing: AppTokens.s1, children: [for (final p in perms) _Perm(p)]),
        ]),
      ),
    );
  }
}

class _Perm extends StatelessWidget {
  const _Perm(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.s1),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
      child: Text(text, style: ts(t.ink2, AppTokens.tMicro, w: FontWeight.w600)),
    );
  }
}
