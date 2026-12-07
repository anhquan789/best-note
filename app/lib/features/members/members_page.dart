import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
import '../../core/widgets/members_strings.dart';
import '../../core/widgets/role_sheet.dart';

/// SCR-WS-MEMBERS — thanh tỉ lệ vai trò, lọc theo vai trò, tìm tên/email, lời mời đang chờ (admin+), đổi vai trò (có hoàn tác).
/// TODO(M5): màn chi tiết thành viên, Vai trò và quyền, Mời (nút hiện báo "sẽ có ở bước sau"); bố cục hai cột trên máy tính bảng.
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

  void _toast(String m, {SnackBarAction? action}) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m), action: action));

  Future<void> _change(Member m) async {
    if (ref.read(offlineProvider)) return _toast(MembersStrings.needNet);
    final actor = ref.read(currentRoleProvider);
    final picked = await showRoleSheet(context, member: m, actor: actor);
    if (picked == null || !mounted) return;
    try {
      final old = await ref.read(membersProvider.notifier).setRole(m.id, picked);
      if (!mounted) return;
      _toast(MembersStrings.roleChanged(m.name, picked.label), action: SnackBarAction(label: MembersStrings.undo, onPressed: () => _undo(m.id, old, picked)));
    } on MemberException catch (e) {
      if (mounted) _toast(e.message);
    }
  }

  /// Hoàn tác chỉ khi vai trò vẫn là [applied] (vai trò mình vừa đặt); đã bị người khác đổi thì báo xung đột, không đè.
  Future<void> _undo(String id, WorkspaceRole old, WorkspaceRole applied) async {
    try {
      await ref.read(membersProvider.notifier).setRole(id, old, expected: applied);
    } on MemberException catch (e) {
      if (mounted) _toast(e.message);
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
        title: MembersStrings.errorTitle,
        text: '${members.error}',
        actions: [PillButton(label: MembersStrings.retry, expand: false, onTap: () => ref.invalidate(membersProvider))],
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
            RoleFilterChip(label: '${MembersStrings.all} · ${all.length}', selected: _filter == null, onTap: () => setState(() => _filter = null)),
            for (final r in WorkspaceRole.values)
              if (counts[r]! > 0) ...[const SizedBox(width: AppTokens.s2), RoleFilterChip(label: '${r.label} · ${counts[r]}', selected: _filter == r, onTap: () => setState(() => _filter = r))],
          ]),
        ),
        if (pending.isNotEmpty && !alone) ...[
          SectionHeader(MembersStrings.pending),
          PendingList(items: pending, now: ref.watch(clockProvider)().toUtc()),
        ],
        SectionHeader(MembersStrings.count(shown.length)),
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
            title: MembersStrings.noResultTitle,
            text: MembersStrings.noResultText,
            actions: [PillButton(label: MembersStrings.all, kind: BtnKind.tonal, expand: false, onTap: () => setState(() {
                  _filter = null;
                  _q.clear();
                }))],
          )
        else if (alone)
          StateBlock(
            art: const ToneArt(icon: 'users', tone: NoteTone.neutral, size: 88),
            title: MembersStrings.aloneTitle,
            text: MembersStrings.aloneText,
            actions: [if (role.canAdmin) PillButton(label: MembersStrings.invite, leading: 'user_plus', expand: false, onTap: () => context.push('/settings/members/invite'))],
          ),
        const SizedBox(height: AppTokens.d104),
      ]);
    }

    return Scaffold(
      backgroundColor: t.bg,
      floatingActionButton: role.canAdmin
          ? Semantics(
              button: true,
              label: MembersStrings.invite,
              child: GestureDetector(
                onTap: () => context.push('/settings/members/invite'),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s5),
                  decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(AppTokens.rLg), boxShadow: t.elev2),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    AppIcon('user_plus', color: t.primaryInk),
                    const SizedBox(width: AppTokens.s2),
                    Text(MembersStrings.invite, style: ts(t.primaryInk, 16, w: FontWeight.w700)),
                  ]),
                ),
              ),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SizedBox(
            height: AppTokens.touchLg,
            child: Row(children: [
              Semantics(
                button: true,
                label: MembersStrings.back,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/settings'),
                  child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Semantics(header: true, child: Text(MembersStrings.title, style: ts(t.ink, 18, w: FontWeight.w800)))),
              Semantics(
                button: true,
                label: MembersStrings.rolesTooltip,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.push('/settings/members/roles'),
                  child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('shield', color: t.ink))),
                ),
              ),
            ]),
          ),
          if (offline) const Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: MembersStrings.offlineBanner)),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill), border: Border.all(color: t.line, width: 1.5)),
              child: Row(children: [
                AppIcon.sm('search', color: t.ink3),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: TextField(controller: _q, style: ts(t.ink, 16), decoration: InputDecoration.collapsed(hintText: role.canAdmin ? MembersStrings.searchHint : MembersStrings.searchHintName, hintStyle: ts(t.ink3, 16)))),
              ]),
            ),
          ),
          Expanded(child: SingleChildScrollView(child: body)),
        ]),
      ),
    );
  }
}
