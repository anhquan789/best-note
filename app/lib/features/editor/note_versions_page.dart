import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/models/member.dart';
import '../../data/providers/members_providers.dart';
import '../../data/providers/versions_providers.dart';
import '../../data/versions/version_history.dart';
import 'note_version_widgets.dart';
import 'note_versions_strings.dart';

/// SCR-VER-LIST (Gói WP-06, lát 1) — lịch sử phiên bản của một ghi chú, mới nhất lên đầu: thời điểm, tác giả, tóm tắt thay đổi so với bản liền trước,
/// dấu "Bản hiện tại" và "Khôi phục từ …". Chạm một dòng để xem/so sánh. Người xem/bình luận xem và so sánh được, không khôi phục.
/// Trạng thái: default, đang tải, lỗi (kể cả khi lịch sử chưa khả dụng ở bản này).
class NoteVersionsPage extends ConsumerWidget {
  const NoteVersionsPage({super.key, required this.noteId});
  final String noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final async = ref.watch(versionHistoryProvider(noteId));
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final members = {for (final m in ref.watch(membersProvider).asData?.value ?? const <Member>[]) m.id: m};
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
    void back() => context.canPop() ? context.pop() : context.go('/notes/edit/$noteId');
    final Widget body = async.when(
      skipLoadingOnRefresh: true,
      loading: () => const SingleChildScrollView(child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: NoteVersionsStrings.loadError,
        text: NoteVersionsStrings.loadErrorText,
        actions: [PillButton(label: NoteVersionsStrings.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(versionHistoryProvider(noteId)))],
      ),
      data: (list) {
        final asc = [...list]..sort((a, b) {
            final c = a.createdAt.compareTo(b.createdAt);
            return c != 0 ? c : a.id.compareTo(b.id);
          });
        final whenOf = {for (final v in list) v.id: versionWhen(v.createdAt, tz, labels)};
        String summaryOf(DocVersion v) {
          final i = asc.indexWhere((x) => x.id == v.id);
          if (i <= 0) return NoteVersionsStrings.first;
          final d = compareVersions(asc, asc[i - 1].id, v.id)!;
          return NoteVersionsStrings.summary(added: d.added, removed: d.removed, changed: d.changed, title: d.titleChanged);
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
          children: [
            if (!canEdit) ...[const NoteBox(icon: 'lock', text: NoteVersionsStrings.viewOnlyNote), const SizedBox(height: AppTokens.s3)],
            if (list.length > 1) ...[
              Row(children: [
                Expanded(child: PillButton(key: const Key('ver-compare-open'), label: NoteVersionsStrings.compareChip, kind: BtnKind.tonal, leading: 'compare', small: true, height: AppTokens.touchMin, onTap: () => context.push('/notes/edit/$noteId/versions/compare'))),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: PillButton(key: const Key('ver-scrub-open'), label: NoteVersionsStrings.scrubChip, kind: BtnKind.tonal, leading: 'clock', small: true, height: AppTokens.touchMin, onTap: () => context.push('/notes/edit/$noteId/versions/scrub'))),
              ]),
              const SizedBox(height: AppTokens.s3),
            ],
            Container(
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
              child: Column(children: [
                for (var i = 0; i < list.length; i++) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                  _Row(
                    version: list[i],
                    isCurrent: i == 0,
                    when: whenOf[list[i].id]!,
                    author: members[list[i].authorId]?.name ?? NoteVersionsStrings.unknownAuthor,
                    restoredFrom: list[i].restoredFromId == null ? null : whenOf[list[i].restoredFromId],
                    summary: summaryOf(list[i]),
                    onTap: () => context.push('/notes/edit/$noteId/versions/${list[i].id}'),
                  ),
                ],
              ]),
            ),
          ],
        );
      },
    );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: NoteVersionsStrings.listTitle, backLabel: NoteVersionsStrings.back, onBack: back),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.version, required this.isCurrent, required this.when, required this.author, required this.restoredFrom, required this.summary, required this.onTap});
  final DocVersion version;
  final bool isCurrent;
  final String when, author, summary;
  final String? restoredFrom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: NoteVersionsStrings.rowLabel(when: when, author: author, current: isCurrent, summary: summary),
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('ver-row-${version.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.only(top: AppTokens.sHalf), child: AppIcon(version.restoredFromId == null ? 'clock' : 'refresh', color: isCurrent ? t.primary : t.ink2)),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s1, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(when, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                    if (isCurrent)
                      Container(
                        key: const Key('ver-current-badge'),
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
                        decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                        child: Text(NoteVersionsStrings.current, style: ts(t.primary, AppTokens.tXs, w: FontWeight.w700)),
                      ),
                  ]),
                  if (versionNameChip(context, version, key: Key('ver-name-${version.id}')) case final chip?) Padding(padding: const EdgeInsets.only(top: AppTokens.sHalf), child: chip),
                  Text(author, style: ts(t.ink2, AppTokens.tSm)),
                  if (restoredFrom != null) Text(NoteVersionsStrings.restoredFrom(restoredFrom!), style: ts(t.accent, AppTokens.tSm, w: FontWeight.w600)),
                  Text(summary, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
                ]),
              ),
              AppIcon.sm('chevron_r', color: t.ink3),
            ]),
          ),
        ),
      ),
    );
  }
}
