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
import '../../data/providers/folders_providers.dart';
import '../../data/repositories/trash_repository.dart';
import '../../data/providers/trash_providers.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/theme/app_motion.dart';
import '../../core/state/haptics.dart';

/// SCR-NOTE-TRASH — thùng rác giữ 30 ngày. Khôi phục: từ Người chỉnh sửa; xóa vĩnh viễn: từ Quản trị viên và cần mạng.
/// Trạng thái: default, empty, loading, error, ngoại tuyến, chỉ xem.
/// TODO: xem trước nội dung (sheet `pv`) và thanh "tua nhanh thời gian" của prototype chưa dựng.
class TrashPage extends ConsumerWidget {
  const TrashPage({super.key});

  void _toast(BuildContext c, String m, {SnackBarAction? action}) {
    final bar = ScaffoldMessenger.of(c);
    bar.hideCurrentSnackBar();
    bar.showSnackBar(SnackBar(content: Text(m), action: action, duration: action == null ? AppMotion.toast : AppMotion.toastWithAction));
  }

  /// Chạy một thao tác; lỗi từ notifier (mất mạng, repository) hiện thành thông báo.
  Future<bool> _run(BuildContext context, Future<void> Function() op) async {
    try {
      await op();
      return true;
    } on TrashException catch (e) {
      if (context.mounted) _toast(context, e.message);
      return false;
    }
  }

  /// Thư mục gốc đã bị xóa khi [folderId] không rỗng mà không còn trong danh sách thư mục hiện tại.
  static bool folderGone(String folderId, Map<String, String> names) => folderId.isNotEmpty && !names.containsKey(folderId);

  String _restoredText(List<TrashedNote> l, Map<String, String> names) {
    if (l.length > 1) return 'Đã khôi phục ${l.length} ghi chú';
    final n = l.single;
    final gone = folderGone(n.folderId, names);
    final where = n.folderId.isNotEmpty && !gone ? '“${names[n.folderId]}”' : 'danh sách chính';
    return 'Đã khôi phục về $where${gone ? ' (thư mục cũ đã mất)' : ''} cùng lịch sử phiên bản';
  }

  Future<bool> _confirm(BuildContext context, {required String title, required String text}) async {
    final t = context.tokens;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: ts(t.ink, 20, w: FontWeight.w800, h: 1.25)),
            const SizedBox(height: AppTokens.s2),
            Text(text, style: ts(t.ink2, 16, h: 1.5)),
            const SizedBox(height: AppTokens.s5),
            PillButton(label: 'Xóa vĩnh viễn', kind: BtnKind.danger, onTap: () => Navigator.of(ctx).pop(true)),
            const SizedBox(height: AppTokens.s2),
            PillButton(label: 'Hủy', kind: BtnKind.text, onTap: () => Navigator.of(ctx).pop(false)),
          ]),
        ),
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
    final folderNames = {for (final f in ref.watch(foldersProvider).asData?.value ?? const <Folder>[]) f.id: f.name};
    final now = ref.watch(clockProvider)();
    // Mục đã hết hạn (kể cả khi màn hình mở qua nửa đêm) không hiện nữa.
    final items = (trash.asData?.value ?? const <TrashedNote>[]).where((n) => !n.isExpired(now)).toList();
    final notifier = ref.read(trashProvider.notifier);

    Future<void> restore(List<TrashedNote> l) async {
      final ok = await _run(context, () => l.length == 1 ? notifier.restore(l.single) : notifier.restoreAll());
      if (ok && context.mounted) {
        final haptics = ref.read(hapticsProvider);
        haptics.success();
        _toast(context, _restoredText(l, folderNames), action: SnackBarAction(label: 'Hoàn tác', onPressed: () {
          haptics.tap();
          _run(context, () => notifier.undoRestore(l));
        }));
      }
    }

    Future<void> purge(TrashedNote n) async {
      // Việc chặn ngoại tuyến nằm trong notifier; ở đây hỏi xác nhận chỉ khi có mạng để khỏi hỏi vô ích.
      if (offline) {
        await _run(context, () => notifier.purge(n));
        return;
      }
      final ok = await _confirm(context, title: 'Xóa vĩnh viễn “${n.title}”?', text: 'Không thể khôi phục sau khi xóa.');
      if (ok && context.mounted) await _run(context, () => notifier.purge(n));
    }

    Future<void> purgeAll() async {
      if (offline) {
        await _run(context, notifier.purgeAll);
        return;
      }
      final ok = await _confirm(context, title: 'Dọn thùng rác (${items.length})?', text: 'Toàn bộ ghi chú trong thùng rác sẽ bị xóa vĩnh viễn, không thể khôi phục.');
      if (ok && context.mounted) await _run(context, notifier.purgeAll);
    }

    final Widget body = trash.when(
      skipLoadingOnRefresh: false,
      loading: () => const NotesSkeleton(),
      error: (e, _) => StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: 'Chưa tải được thùng rác',
        text: e is TrashException ? e.message : 'Thử lại khi có mạng.',
        actions: [PillButton(label: 'Thử lại', kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(trashProvider))],
      ),
      data: (all) {
        final list = all.where((n) => !n.isExpired(now)).toList();
        if (list.isEmpty) {
          return StateBlock(
            art: const ToneArt(icon: 'trash', tone: NoteTone.neutral),
            title: 'Thùng rác trống',
            text: 'Ghi chú bạn xóa sẽ nằm ở đây 30 ngày trước khi mất hẳn.',
            actions: [PillButton(label: 'Về danh sách ghi chú', kind: BtnKind.tonal, expand: false, onTap: () => context.canPop() ? context.pop() : context.go('/notes'))],
          );
        }
        return Column(children: [
          for (final n in list)
            _TrashCard(
              note: n,
              folderName: folderNames[n.folderId] ?? '',
              folderGone: folderGone(n.folderId, folderNames),
              now: now,
              canRestore: role.canEdit,
              canPurge: role.canAdmin,
              offline: offline,
              onRestore: () => restore([n]),
              onPurge: () => purge(n),
            ),
          if (role.canAdmin)
            Semantics(
              button: true,
              label: 'Dọn thùng rác',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: purgeAll,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  child: Center(
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      AppIcon.sm('trash', color: t.danger),
                      const SizedBox(width: AppTokens.s2),
                      Text('Dọn thùng rác (${list.length})', style: ts(offline ? t.ink3 : t.danger, 16, w: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),
            ),
        ]);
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
                label: 'Quay lại',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/notes'),
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Text('Thùng rác', style: ts(t.ink, 17, w: FontWeight.w700))),
              if (items.isNotEmpty && role.canEdit)
                Semantics(
                  button: true,
                  label: 'Khôi phục tất cả',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => restore(items),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.touch),
                      child: Center(child: Text('Khôi phục tất cả', style: ts(t.primary, 14, w: FontWeight.w700))),
                    ),
                  ),
                ),
            ]),
          ),
          if (offline) _Banner(icon: 'cloud_off', text: 'Ngoại tuyến — khôi phục được; xóa vĩnh viễn cần mạng', tone: NoteTone.warn),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: AppTokens.s8),
              child: Column(children: [
                _Banner(icon: 'trash', text: 'Ghi chú ở đây được giữ 30 ngày rồi tự xóa hẳn.', tone: NoteTone.info),
                if (!role.canEdit) _Banner(icon: 'info', text: 'Bạn chỉ có quyền xem: đọc được nhưng không khôi phục hay xóa.', tone: NoteTone.neutral),
                const SizedBox(height: AppTokens.s2),
                body,
              ]),
            ),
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
        Expanded(child: Text(text, style: ts(fg, 14, w: FontWeight.w600, h: 1.4))),
      ]),
    );
  }
}

class _TrashCard extends StatelessWidget {
  const _TrashCard({required this.note, required this.folderName, required this.folderGone, required this.now, required this.canRestore, required this.canPurge, required this.offline, required this.onRestore, required this.onPurge});
  final TrashedNote note;
  final String folderName;
  final bool folderGone;
  final DateTime now;
  final bool canRestore, canPurge, offline;
  final VoidCallback onRestore, onPurge;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = note.daysLeft(now);
    final urgent = l <= 1, soon = l <= 7;
    final ringColor = urgent ? t.danger : (soon ? t.warn : t.primary);
    final remain = urgent ? 'Hết hạn ngày mai' : 'Còn $l ngày';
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
                Text('$l', style: ts(t.ink, 14, w: FontWeight.w800, h: 1)),
              ]),
            ),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(note.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, 16, w: FontWeight.w700)),
                const SizedBox(height: AppTokens.sHalf),
                Text('${note.deletedBy} đã xóa · ${note.daysAgo(now) == 0 ? 'hôm nay' : '${note.daysAgo(now)} ngày trước'}', style: ts(t.ink3, 12)),
                Text('$remain${folderGone ? ' · Thư mục cũ (đã xóa)' : (folderName.isNotEmpty ? ' · $folderName' : '')}', style: ts(metaColor, 12, w: soon ? FontWeight.w700 : FontWeight.w400)),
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
              if (canRestore) PillButton(label: 'Khôi phục', kind: BtnKind.tonal, leading: 'undo', expand: false, small: true, height: AppTokens.touch, onTap: onRestore),
              if (canPurge) Opacity(opacity: offline ? .55 : 1, child: PillButton(label: 'Xóa vĩnh viễn', kind: BtnKind.dangerSoft, leading: 'trash', expand: false, small: true, height: AppTokens.touch, onTap: onPurge)),
            ]),
            ),
          ),
      ]),
    );
  }
}
