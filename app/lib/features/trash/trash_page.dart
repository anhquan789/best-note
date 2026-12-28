import '../../core/widgets/late_toast.dart';
import '../../data/providers/with_loaded.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../l10n/app_localizations.dart';
import '../../core/state/today.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/folder.dart';
import '../../data/models/note.dart';
import '../../data/notes/note_actions.dart';
import '../../data/providers/folders_providers.dart';
import '../../data/repositories/trash_repository.dart';
import '../../data/providers/trash_providers.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/theme/app_motion.dart';
import '../../core/state/haptics.dart';
import '../../l10n/l10n.dart';
import '../../data/trash/trash_deleter.dart';
import '../../data/providers/members_providers.dart';
import '../../data/providers/workspace_peers.dart' show authorDirectoryProvider;

/// SCR-NOTE-TRASH — thùng rác giữ 30 ngày. Khôi phục: từ Người chỉnh sửa; xóa vĩnh viễn: từ Quản trị viên và cần mạng.
/// Trạng thái: default, empty, loading, error, ngoại tuyến, chỉ xem.
/// TODO(chờ chủ dự án): xem trước nội dung (sheet `pv`) và thanh "tua nhanh thời gian" của prototype chưa dựng.
class TrashPage extends ConsumerWidget {
  const TrashPage({super.key});

  void _toast(BuildContext c, String m, {SnackBarAction? action}) {
    final bar = ScaffoldMessenger.of(c);
    bar.hideCurrentSnackBar();
    showAppSnackBar(bar, m, action: action, duration: action == null ? AppMotion.toast : null);
  }

  /// Chạy một thao tác; lỗi từ notifier (mất mạng, repository) hiện thành thông báo.
  /// [late] dành cho nút trên thông báo: lấy sẵn lúc trang còn mở, vì bấm nút có thể là sau khi đã rời trang.
  Future<bool> _run(BuildContext context, Future<void> Function() op, [LateToast? late]) async {
    final gone = late ?? LateToast(context);
    try {
      await op();
      return true;
    } on TrashException catch (e) {
      context.mounted ? _toast(context, context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
      return false;
    }
  }

  /// Thư mục gốc đã bị xóa khi [folderId] không rỗng mà không còn trong danh sách thư mục hiện tại.
  static bool folderGone(String folderId, Map<String, String> names) => folderId.isNotEmpty && !names.containsKey(folderId);

  String _restoredText(AppLocalizations l10n, List<TrashedNote> l, Map<String, String> names) {
    if (l.length > 1) return l10n.trashRestoredMany(l.length);
    final n = l.single;
    final gone = folderGone(n.folderId, names);
    final where = n.folderId.isNotEmpty && !gone ? '“${names[n.folderId]}”' : l10n.trashRestoredMain;
    return l10n.trashRestoredOne(where, gone ? l10n.trashRestoredGone : '');
  }

  Future<bool> _confirm(BuildContext context, {required String title, required String text}) async {
    final t = context.tokens;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
        child: SingleChildScrollView(child: Padding(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25)),
            const SizedBox(height: AppTokens.s2),
            Text(text, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            const SizedBox(height: AppTokens.s5),
            PillButton(label: context.l10n.trashPurge, kind: BtnKind.danger, onTap: () => Navigator.of(ctx).pop(true)),
            const SizedBox(height: AppTokens.s2),
            PillButton(label: context.l10n.trashCancel, kind: BtnKind.text, onTap: () => Navigator.of(ctx).pop(false)),
          ]),
        )),
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final trash = ref.watch(trashProvider);
    final offline = ref.watch(offlineProvider);
    final role = ref.watch(currentRoleProvider);
    final trashActions = availableNoteActions(role, trashed: true);
    final folderNames = {for (final f in ref.watch(foldersProvider).asData?.value ?? const <Folder>[]) f.id: f.name};
    final now = watchToday(ref);
    final meId = ref.watch(meIdProvider);
    final members = ref.watch(authorDirectoryProvider).members.values.toList();
    // Mục đã hết hạn (kể cả khi màn hình mở qua nửa đêm) không hiện nữa.
    final items = (trash.asData?.value ?? const <TrashedNote>[]).where((n) => !n.isExpired(now)).toList();
    final notifier = ref.read(trashProvider.notifier);

    Future<void> restore(List<TrashedNote> l) async {
      final ok = await _run(context, () => l.length == 1 ? notifier.restore(l.single) : notifier.restoreAll());
      if (ok && context.mounted) {
        final haptics = ref.read(hapticsProvider);
        haptics.success();
        final container = ProviderScope.containerOf(context, listen: false);
        final gone = LateToast(context);
        _toast(context, _restoredText(context.l10n, l, folderNames), action: SnackBarAction(label: context.l10n.trashUndo, onPressed: () {
          haptics.tap();
          _run(context, () => withLoaded(container, trashProvider, (n) => n.undoRestore(l)), gone);
        }));
      }
    }

    Future<void> purge(TrashedNote n) async {
      // Việc chặn ngoại tuyến nằm trong notifier; ở đây hỏi xác nhận chỉ khi có mạng để khỏi hỏi vô ích.
      if (offline) {
        await _run(context, () => notifier.purge(n));
        return;
      }
      final ok = await _confirm(context, title: context.l10n.trashPurgeTitle(n.title), text: context.l10n.trashPurgeText);
      if (ok && context.mounted) await _run(context, () => notifier.purge(n));
    }

    Future<void> purgeAll() async {
      if (offline) {
        await _run(context, notifier.purgeAll);
        return;
      }
      final ok = await _confirm(context, title: context.l10n.trashEmptyConfirmTitle(items.length), text: context.l10n.trashEmptyConfirmText);
      if (ok && context.mounted) await _run(context, notifier.purgeAll);
    }

    final List<Widget> body = trash.when(
      skipLoadingOnRefresh: false,
      loading: () => const [SliverToBoxAdapter(child: NotesSkeleton())],
      error: (e, _) => [SliverToBoxAdapter(child: StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: context.l10n.trashErrorTitle,
        text: e is TrashException ? context.l10n.errMsg(e.message) : context.l10n.trashErrorText,
        actions: [PillButton(label: context.l10n.trashRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(trashProvider))],
      ))],
      data: (all) {
        final list = all.where((n) => !n.isExpired(now)).toList();
        if (list.isEmpty) {
          return [SliverToBoxAdapter(child: StateBlock(
            art: const ToneArt(icon: 'trash', tone: NoteTone.neutral),
            title: context.l10n.trashEmptyTitle,
            text: context.l10n.trashEmptyText,
            actions: [PillButton(label: context.l10n.trashEmptyAction, kind: BtnKind.tonal, expand: false, onTap: () => context.canPop() ? context.pop() : context.go('/notes'))],
          ))];
        }
        return [
          SliverList.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final n = list[i];
              return _TrashCard(
                note: n,
                deleter: deleterName(n.deletedBy, meId: meId, members: members, you: context.l10n.commentsMe),
                folderName: folderNames[n.folderId] ?? '',
                folderGone: folderGone(n.folderId, folderNames),
                now: now,
                canRestore: trashActions.contains(NoteAction.restore),
                canPurge: trashActions.contains(NoteAction.purge),
                offline: offline,
                onRestore: () => restore([n]),
                onPurge: () => purge(n),
              );
            },
          ),
          if (role.canAdmin)
            SliverToBoxAdapter(
              child: Semantics(
              button: true,
              label: context.l10n.trashEmptyAll,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: purgeAll,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  child: Center(
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      AppIcon.sm('trash', color: t.danger),
                      const SizedBox(width: AppTokens.s2),
                      Text(context.l10n.trashEmptyAllCount(list.length), style: ts(offline ? t.ink3 : t.danger, AppTokens.tBody, w: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),
            )),
        ];
      },
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s2, AppTokens.s1),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.trashBack,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/notes'),
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Text(context.l10n.trashTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
              if (items.isNotEmpty && role.canEdit)
                Semantics(
                  button: true,
                  label: context.l10n.trashRestoreAll,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => restore(items),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.touch),
                      child: Center(child: Text(context.l10n.trashRestoreAll, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700))),
                    ),
                  ),
                ),
            ]),
          ),
          if (offline) _Banner(icon: 'cloud_off', text: context.l10n.trashOffline, tone: NoteTone.warn),
          Expanded(
            child: CustomScrollView(slivers: [
              SliverToBoxAdapter(
                child: Column(children: [
                  _Banner(icon: 'trash', text: context.l10n.trashRetention, tone: NoteTone.info),
                  if (!role.canEdit) _Banner(icon: 'info', text: context.l10n.trashViewOnly, tone: NoteTone.neutral),
                  const SizedBox(height: AppTokens.s2),
                ]),
              ),
              ...body,
              const SliverToBoxAdapter(child: SizedBox(height: AppTokens.s8)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, required this.tone});
  final String icon, text;
  final NoteTone tone;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg) = switch (tone) {
      NoteTone.warn => (t.warnSoft, t.warn),
      NoteTone.neutral => (t.surface2, t.ink2),
      _ => (t.infoSoft, t.info),
    };
    return Container(
      margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0),
      padding: const EdgeInsets.all(AppTokens.s3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppIcon.sm(icon, color: fg),
        const SizedBox(width: AppTokens.s2),
        Expanded(child: Text(text, style: ts(fg, AppTokens.tSm, w: FontWeight.w600, h: 1.4))),
      ]),
    );
  }
}

class _TrashCard extends StatelessWidget {
  const _TrashCard({required this.note, required this.deleter, required this.folderName, required this.folderGone, required this.now, required this.canRestore, required this.canPurge, required this.offline, required this.onRestore, required this.onPurge});
  final TrashedNote note;
  final String? deleter;
  final String folderName;
  final bool folderGone;
  final DateTime now;
  final bool canRestore, canPurge, offline;
  final VoidCallback onRestore, onPurge;

  String _when(BuildContext context) => note.daysAgo(now) == 0 ? context.l10n.trashToday : context.l10n.trashDaysAgo(note.daysAgo(now));

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = note.daysLeft(now);
    final urgent = l <= 1, soon = l <= 7;
    final ringColor = urgent ? t.danger : (soon ? t.warn : t.primary);
    final remain = urgent ? context.l10n.trashExpiresTomorrow : context.l10n.trashDaysLeft(l);
    final metaColor = urgent ? t.danger : (soon ? t.warn : t.ink3);
    return Container(
      margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, 0),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(AppTokens.s4),
          child: Row(children: [
            SizedBox(
              width: AppTokens.touch,
              height: AppTokens.touch,
              child: Stack(alignment: Alignment.center, children: [
                CircularProgressIndicator(value: (l / TrashedNote.retentionDays).clamp(0, 1), strokeWidth: 4, color: ringColor, backgroundColor: t.surface3),
                Text('$l', style: ts(t.ink, AppTokens.tSm, w: FontWeight.w800, h: 1)),
              ]),
            ),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(note.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                const SizedBox(height: AppTokens.sHalf),
                Text(deleter == null ? context.l10n.trashDeletedAt(_when(context)) : context.l10n.trashDeletedBy(deleter!, _when(context)), style: ts(t.ink3, AppTokens.tXs)),
                Text('$remain${folderGone ? context.l10n.trashFolderGone : (folderName.isNotEmpty ? ' · $folderName' : '')}', style: ts(metaColor, AppTokens.tXs, w: soon ? FontWeight.w700 : FontWeight.w400)),
              ]),
            ),
          ]),
        ),
        if (canRestore || canPurge)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s4),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(spacing: 8, runSpacing: 8, children: [
              if (canRestore) PillButton(label: context.l10n.trashRestore, kind: BtnKind.tonal, leading: 'undo', expand: false, small: true, height: AppTokens.touch, onTap: onRestore),
              if (canPurge) Opacity(opacity: offline ? .55 : 1, child: PillButton(label: context.l10n.trashPurge, kind: BtnKind.dangerSoft, leading: 'trash', expand: false, small: true, height: AppTokens.touch, onTap: onPurge)),
            ]),
            ),
          ),
      ]),
    );
  }
}
