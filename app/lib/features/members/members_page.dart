import 'package:flutter/material.dart';
import '../../core/widgets/late_toast.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/state/today.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/role_l10n.dart';
import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/text_fold.dart' show foldText;
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/member.dart';
import '../../data/providers/members_providers.dart';
import '../../data/repositories/members_repository.dart';
import '../../core/widgets/member_widgets.dart';
import '../../core/widgets/role_sheet.dart';
import '../../l10n/l10n.dart';
import '../../l10n/member_name_l10n.dart';
import '../../data/providers/entry_providers.dart';

/// SCR-WS-MEMBERS — thanh tỉ lệ vai trò, lọc theo vai trò, tìm tên/email, lời mời đang chờ (admin+), đổi vai trò (có hoàn tác).
/// TODO(chờ chủ dự án): bố cục hai cột trên máy tính bảng.
class MembersPage extends ConsumerStatefulWidget {
  const MembersPage({super.key});

  @override
  ConsumerState<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends ConsumerState<MembersPage> {
  final _q = TextEditingController();
  WorkspaceRole? _filter;

  @override
  void initState() {
    super.initState();
    _q.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _toast(String m, {SnackBarAction? action}) => showAppSnackBar(ScaffoldMessenger.of(context)..hideCurrentSnackBar(), m, action: action);

  Future<void> _change(Member m) async {
    if (ref.read(offlineProvider)) return _toast(context.l10n.membersPageNeedNet);
    final actor = ref.read(currentRoleProvider);
    final picked = await showRoleSheet(context, member: m, actor: actor);
    if (picked == null || !mounted) return;
    final gone = LateToast(context);
    try {
      final old = await ref.read(membersProvider.notifier).setRole(m.id, picked);
      if (!mounted) return;
      final container = ProviderScope.containerOf(context, listen: false);
      final late = LateToast(context);
      _toast(context.l10n.withMember(m.name, (n) => context.l10n.membersPageRoleChanged(n, context.l10n.roleName(picked))), action: SnackBarAction(label: context.l10n.membersPageUndo, onPressed: () => _undo(container, late, m.id, old, picked)));
    } on MemberException catch (e) {
      mounted ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
    }
  }

  /// Hoàn tác chỉ khi vai trò vẫn là [applied] (vai trò mình vừa đặt); đã bị người khác đổi thì báo xung đột, không đè.
  Future<void> _undo(ProviderContainer container, LateToast gone, String id, WorkspaceRole old, WorkspaceRole applied) async {
    try {
      await container.read(membersProvider.notifier).setRole(id, old, expected: applied);
    } on MemberException catch (e) {
      mounted ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final meId = ref.watch(meIdProvider);
    final members = ref.watch(membersProvider);
    final pending = role.canAdmin ? ref.watch(pendingInvitesProvider).asData?.value ?? const [] : const <PendingInvite>[];

    Widget body;
    if (members.isLoading && !members.hasValue) {
      body = const MembersSkeleton();
    } else if (members.hasError && !members.hasValue) {
      body = StateBlock(
        art: const ToneArt(icon: 'cloud_off', tone: NoteTone.warn),
        title: context.l10n.membersPageErrorTitle,
        text: '${members.error}',
        actions: [PillButton(label: context.l10n.membersPageRetry, expand: false, onTap: () => ref.invalidate(membersProvider))],
      );
    } else {
      final all = members.requireValue;
      final counts = {for (final r in WorkspaceRole.values) r: all.where((m) => m.role == r).length};
      final qf = foldText(_q.text.trim()).text;
      final shown = [
        for (final m in all)
          if ((_filter == null || m.role == _filter) && (qf.isEmpty || foldText('${m.name} ${role.canAdmin ? m.email ?? '' : ''}').text.contains(qf))) m,
      ];
      final alone = all.length == 1 && all.first.id == meId;
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        RoleBar(counts: counts, filter: _filter),
        SizedBox(
          height: AppTokens.d52,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s1), children: [
            RoleFilterChip(label: '${context.l10n.membersPageAll} · ${all.length}', selected: _filter == null, onTap: () => setState(() => _filter = null)),
            for (final r in WorkspaceRole.values)
              if (counts[r]! > 0) ...[const SizedBox(width: AppTokens.s2), RoleFilterChip(label: '${context.l10n.roleName(r)} · ${counts[r]}', selected: _filter == r, onTap: () => setState(() => _filter = r))],
          ]),
        ),
        if (pending.isNotEmpty && !alone) ...[
          SectionHeader(context.l10n.membersPagePending),
          PendingList(items: pending, now: watchToday(ref).toUtc()),
        ],
        SectionHeader(context.l10n.membersPageCount(shown.length)),
        if (shown.isNotEmpty)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTokens.rLg - AppTokens.stroke),
              child: Column(children: [
                for (var i = 0; i < shown.length; i++) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                  MemberRow(member: shown[i], isMe: shown[i].id == meId, canChange: canChangeRole(role, meId, shown[i]), onChange: () => _change(shown[i]), onOpen: () => context.push('/settings/members/${shown[i].id}')),
                ],
              ]),
            ),
          ),
        if (shown.isEmpty)
          StateBlock(
            art: const ToneArt(icon: 'search', tone: NoteTone.neutral, size: 88),
            title: context.l10n.membersPageNoResultTitle,
            text: context.l10n.membersPageNoResultText,
            actions: [PillButton(label: context.l10n.membersPageAll, kind: BtnKind.tonal, expand: false, onTap: () => setState(() {
                  _filter = null;
                  _q.clear();
                }))],
          )
        else if (alone)
          StateBlock(
            art: const ToneArt(icon: 'users', tone: NoteTone.neutral, size: 88),
            title: context.l10n.membersPageAloneTitle,
            text: ref.watch(entryAvailableProvider(Entry.inviteLink)) ? context.l10n.membersPageAloneText : context.l10n.membersPageAloneSoloText,
            actions: [if (role.canAdmin && ref.watch(entryAvailableProvider(Entry.inviteLink))) PillButton(label: context.l10n.membersPageInvite, leading: 'user_plus', expand: false, onTap: () => context.push('/settings/members/invite'))],
          ),
        const SizedBox(height: AppTokens.d104),
      ]);
    }

    return Scaffold(
      backgroundColor: t.bg,
      floatingActionButton: role.canAdmin && ref.watch(entryAvailableProvider(Entry.inviteLink))
          ? Semantics(
              button: true,
              label: context.l10n.membersPageInvite,
              child: GestureDetector(
                onTap: () => context.push('/settings/members/invite'),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s5),
                  decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(AppTokens.rLg), boxShadow: t.elev2),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    AppIcon('user_plus', color: t.primaryInk),
                    const SizedBox(width: AppTokens.s2),
                    Text(context.l10n.membersPageInvite, style: ts(t.primaryInk, AppTokens.tBody, w: FontWeight.w700)),
                  ]),
                ),
              ),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.membersPageBack,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/settings'),
                  child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Semantics(header: true, child: Text(context.l10n.membersPageTitle, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)))),
              Semantics(
                button: true,
                label: context.l10n.membersPageRolesTooltip,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.push('/settings/members/roles'),
                  child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('shield', color: t.ink))),
                ),
              ),
            ]),
          ),
          if (offline) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.membersPageOfflineBanner)),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill), border: Border.all(color: t.line, width: 1.5)),
              child: Row(children: [
                AppIcon.sm('search', color: t.ink3),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: TextField(controller: _q, style: ts(t.ink, AppTokens.tBody), decoration: InputDecoration.collapsed(hintText: role.canAdmin ? context.l10n.membersPageSearchHint : context.l10n.membersPageSearchHintName, hintStyle: ts(t.ink3, AppTokens.tBody)))),
              ]),
            ),
          ),
          Expanded(child: SingleChildScrollView(child: body)),
        ]),
      ),
    );
  }
}
