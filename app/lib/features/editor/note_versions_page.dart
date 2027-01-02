import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/utils/zoned_time.dart';
import 'note_version_name_sheet.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/models/member.dart';
import '../../data/providers/workspace_peers.dart' show authorDirectoryProvider;
import '../../l10n/l10n.dart';
import '../../data/providers/versions_providers.dart';
import '../../data/versions/version_history.dart';
import 'note_version_widgets.dart';
import 'note_versions_strings.dart';

/// SCR-VER-LIST (Gói WP-06, lát 1) — lịch sử phiên bản của một ghi chú dạng dòng thời gian (prototype `ver-list.html`): nhóm theo ngày của người xem,
/// mỗi bản là một thẻ trên trục có chấm, kèm avatar người sửa, bộ đếm khối thêm/xóa so với bản liền trước, dấu "Bản hiện tại", sao cho bản đặt tên và nút "⋮".
/// Lọc "Tất cả / Bản đặt tên". Chạm thân thẻ để xem; nút "⋮" mở Xem, So sánh với bản hiện tại, Đặt tên, Khôi phục. Người xem/bình luận xem và so sánh được, không đặt tên/khôi phục.
/// Trạng thái: default, đang tải, lỗi (kể cả khi lịch sử chưa khả dụng ở bản này).
class NoteVersionsPage extends ConsumerStatefulWidget {
  const NoteVersionsPage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<NoteVersionsPage> createState() => _NoteVersionsPageState();
}

class _NoteVersionsPageState extends ConsumerState<NoteVersionsPage> {
  bool _namedOnly = false;

  String get noteId => widget.noteId;

  Future<void> _menu(DocVersion v, {required bool isCurrent, required bool canEdit, required String currentId}) => showEventSheet<void>(context, (ctx) {
        final t = ctx.tokens;
        VoidCallback? closing(VoidCallback? onTap) => onTap == null
            ? null
            : () {
                Navigator.of(ctx).pop();
                onTap();
              };
        Widget item(String key, String icon, String label, VoidCallback? onTap) => Semantics(
              button: true,
              enabled: onTap != null,
              label: label,
              excludeSemantics: true,
              onTap: closing(onTap),
              child: GestureDetector(
                key: Key(key),
                behavior: HitTestBehavior.opaque,
                onTap: closing(onTap),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s5), child: Row(children: [AppIcon(icon, color: onTap == null ? t.ink3 : t.ink2), const SizedBox(width: AppTokens.s3), Expanded(child: Text(label, style: ts(onTap == null ? t.ink3 : t.ink, AppTokens.tBody, w: FontWeight.w600)))])),
                ),
              ),
            );
        return SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SheetGrabber(topMargin: AppTokens.s2),
            item('ver-act-view', 'eye', ctx.edVer.menuView, () => context.push('/notes/edit/$noteId/versions/${v.id}')),
            item('ver-act-compare', 'compare', ctx.edVer.menuCompare, isCurrent ? null : () => context.push('/notes/edit/$noteId/versions/compare?a=${v.id}&b=$currentId')),
            if (canEdit) ...[
              item('ver-act-name', 'star', v.name == null ? ctx.edVer.nameAdd : ctx.edVer.nameEdit, () => showVersionNameSheet(context, noteId: noteId, version: v)),
              item('ver-act-restore', 'refresh', ctx.edVer.restore, isCurrent ? null : () => context.push('/notes/edit/$noteId/versions/${v.id}/restore')),
            ],
            const SizedBox(height: AppTokens.s2),
          ]),
        );
      });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final async = ref.watch(versionHistoryProvider(noteId));
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final dir = ref.watch(authorDirectoryProvider), members = dir.members;
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
    void back() => context.canPop() ? context.pop() : context.go('/notes/edit/$noteId');
    final Widget body = async.when(
      skipLoadingOnRefresh: true,
      loading: () => const SingleChildScrollView(child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: context.edVer.loadError,
        text: context.edVer.loadErrorText,
        actions: [PillButton(label: context.edVer.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(versionHistoryProvider(noteId)))],
      ),
      data: (list) {
        final asc = [...list]..sort((a, b) {
            final c = a.createdAt.compareTo(b.createdAt);
            return c != 0 ? c : a.id.compareTo(b.id);
          });
        final whenOf = {for (final v in list) v.id: versionWhen(v.createdAt, tz, labels)};
        final deltas = versionDeltas(list);
        final currentId = newestFirst(list).firstOrNull?.id ?? '';
        String summaryOf(DocVersion v) {
          final i = asc.indexWhere((x) => x.id == v.id);
          if (i <= 0) return context.edVer.first;
          final d = compareVersions(asc, asc[i - 1].id, v.id)!;
          return context.edVer.summary(added: d.added, removed: d.removed, changed: d.changed, title: d.titleChanged);
        }

        final shown = _namedOnly ? namedOnly(list) : list;
        final groups = groupVersionsByDay(shown, tz: tz);
        Widget chip(String key, String label, bool on, String? icon, VoidCallback tap) => Semantics(
              button: true,
              selected: on,
              label: label,
              excludeSemantics: true, onTap: tap,
              child: GestureDetector(
                key: Key(key),
                behavior: HitTestBehavior.opaque,
                onTap: tap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  child: Center(
                    widthFactor: 1,
                    child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14, vertical: AppTokens.s2),
                    decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: on ? Border.all(color: t.primary, width: AppTokens.d1p5) : null),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (icon != null) ...[AppIcon.sm(icon, color: on ? t.primary : t.warn), const SizedBox(width: AppTokens.s1h)],
                      Text(label, style: ts(on ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w600)),
                    ]),
                  ),
                  ),
                ),
              ),
            );

        return ListView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
          children: [
            if (!canEdit) ...[NoteBox(icon: 'lock', text: context.edVer.viewOnlyNote), const SizedBox(height: AppTokens.s3)],
            NoteBox(key: const Key('ver-info'), icon: 'info', text: context.edVer.info),
            const SizedBox(height: AppTokens.s3),
            if (list.length > 1) ...[
              Row(children: [
                Expanded(child: PillButton(key: const Key('ver-compare-open'), label: context.edVer.compareChip, kind: BtnKind.tonal, leading: 'compare', small: true, height: AppTokens.touchMin, onTap: () => context.push('/notes/edit/$noteId/versions/compare'))),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: PillButton(key: const Key('ver-scrub-open'), label: context.edVer.scrubChip, kind: BtnKind.tonal, leading: 'clock', small: true, height: AppTokens.touchMin, onTap: () => context.push('/notes/edit/$noteId/versions/scrub'))),
              ]),
              const SizedBox(height: AppTokens.s3),
            ],
            Wrap(spacing: AppTokens.s2, children: [
              chip('ver-filter-all', context.edVer.filterAll, !_namedOnly, null, () => setState(() => _namedOnly = false)),
              chip('ver-filter-named', context.edVer.filterNamed, _namedOnly, 'star', () => setState(() => _namedOnly = true)),
            ]),
            if (groups.isEmpty)
              Padding(padding: const EdgeInsets.all(AppTokens.s5), child: Text(context.edVer.namedEmpty, key: const Key('ver-named-empty'), textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tSm, h: 1.45))),
            for (final g in groups) ...[
              Padding(
                padding: const EdgeInsets.only(top: AppTokens.s3, bottom: AppTokens.s2),
                child: Semantics(header: true, child: Text(labels.dayLabel(g.day), key: Key('ver-day-${g.day.year}-${g.day.month.toString().padLeft(2, '0')}-${g.day.day.toString().padLeft(2, '0')}'), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6))),
              ),
              for (final (i, v) in g.versions.indexed)
                _Row(
                  version: v,
                  isCurrent: v.id == currentId,
                  isLastInDay: i == g.versions.length - 1,
                  time: labels.hm(wallTime(v.createdAt, tz)),
                  when: whenOf[v.id]!,
                  member: members[v.authorId],
                  author: dir.nameOf(v.authorId, unnamed: context.l10n.membersPageNoName, former: context.edVer.unknownAuthor),
                  restoredFrom: v.restoredFromId == null ? null : whenOf[v.restoredFromId],
                  summary: summaryOf(v),
                  delta: deltas[v.id] ?? (added: 0, removed: 0),
                  onTap: () => context.push('/notes/edit/$noteId/versions/${v.id}'),
                  onMore: () => _menu(v, isCurrent: v.id == currentId, canEdit: canEdit, currentId: currentId),
                ),
            ],
          ],
        );
      },
    );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.edVer.listTitle, backLabel: context.edVer.back, onBack: back),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.version, required this.isCurrent, required this.isLastInDay, required this.time, required this.when, required this.member, required this.author, required this.restoredFrom, required this.summary, required this.delta, required this.onTap, required this.onMore});
  final DocVersion version;
  final bool isCurrent, isLastInDay;
  final String time, when, author, summary;
  final Member? member;
  final String? restoredFrom;
  final ({int added, int removed}) delta;
  final VoidCallback onTap, onMore;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final id = version.id;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: AppTokens.s6,
          child: Stack(alignment: Alignment.topCenter, children: [
            Positioned(top: 0, bottom: isLastInDay ? null : 0, height: isLastInDay ? AppTokens.s4 : null, child: Container(width: AppTokens.d1p5, color: t.line)),
            Positioned(
              top: AppTokens.s4,
              child: Container(
                key: Key('ver-dot-$id'),
                width: AppTokens.s3,
                height: AppTokens.s3,
                decoration: BoxDecoration(color: isCurrent ? t.primary : t.surface, shape: BoxShape.circle, border: Border.all(color: isCurrent ? t.primary : t.ink3, width: AppTokens.d1p5)),
              ),
            ),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.s2),
            child: Container(
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: isCurrent ? t.primary : t.line)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: context.edVer.rowLabel(when: when, author: author, current: isCurrent, summary: summary),
                    excludeSemantics: true, onTap: onTap,
                    child: GestureDetector(
                      key: Key('ver-row-$id'),
                      behavior: HitTestBehavior.opaque,
                      onTap: onTap,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(AppTokens.s3, AppTokens.s3, 0, AppTokens.s3),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            KeyedSubtree(key: Key('ver-avatar-$id'), child: SheetAvatar(initial: member?.initial ?? '?', colorIndex: member?.colorIndex ?? 0, size: AppTokens.d36)),
                            const SizedBox(width: AppTokens.s3),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s1, crossAxisAlignment: WrapCrossAlignment.center, children: [
                                  Text(time, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                                  if (isCurrent)
                                    Container(
                                      key: const Key('ver-current-badge'),
                                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
                                      decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                                      child: Text(context.edVer.current, style: ts(t.primary, AppTokens.tXs, w: FontWeight.w700)),
                                    ),
                                  if (delta.added > 0 || delta.removed > 0)
                                    Row(key: Key('ver-delta-$id'), mainAxisSize: MainAxisSize.min, children: [
                                      if (delta.added > 0) Text('+${delta.added}', style: ts(t.success, AppTokens.tXs, w: FontWeight.w800)),
                                      if (delta.added > 0 && delta.removed > 0) const SizedBox(width: AppTokens.s1),
                                      if (delta.removed > 0) Text('−${delta.removed}', style: ts(t.danger, AppTokens.tXs, w: FontWeight.w800)),
                                    ]),
                                ]),
                                if (versionNameChip(context, version, key: Key('ver-name-$id')) case final chip?) Padding(padding: const EdgeInsets.only(top: AppTokens.sHalf), child: chip),
                                Text(author, style: ts(t.ink2, AppTokens.tSm)),
                                if (restoredFrom != null) Text(context.edVer.restoredFrom(restoredFrom!), style: ts(t.warn, AppTokens.tSm, w: FontWeight.w600)),
                                Text(summary, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
                              ]),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: context.edVer.menuOptions,
                  excludeSemantics: true, onTap: onMore,
                  child: GestureDetector(
                    key: Key('ver-more-$id'),
                    behavior: HitTestBehavior.opaque,
                    onTap: onMore,
                    child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('more_v', color: t.ink2))),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
