import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/providers/sync_providers.dart';
import '../../data/sync/rejected_resolver.dart';

enum _Done { none, kept, discarded }

/// SCR-SYNC-REJECTED — thay đổi bị máy chủ từ chối (mất quyền, ghi chú đã bị xóa...). Không bao giờ tự xóa chữ đã gõ:
/// giữ thành ghi chú mới (từ Người chỉnh sửa), sao chép, hoặc bỏ (có xác nhận).
/// TODO: chọn không gian đích khi tạo ghi chú mới (hiện một không gian) và tab "Trên máy chủ" (máy chủ chưa trả nội dung bị từ chối).
class SyncRejectedPage extends ConsumerStatefulWidget {
  const SyncRejectedPage({super.key, required this.opId});
  final String opId;

  @override
  ConsumerState<SyncRejectedPage> createState() => _SyncRejectedPageState();
}

class _SyncRejectedPageState extends ConsumerState<SyncRejectedPage> {
  _Done _done = _Done.none;
  String? _newId;
  bool _busy = false, _failed = false;

  void _back() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      context.go('/notes/sync');
    }
  }

  /// Chạy một hành động một lần (chạm đúp không chạy hai lần); lỗi hiện thông báo và giữ nguyên màn.
  Future<void> _run(Future<void> Function() op) async {
    if (_busy || _done != _Done.none) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await op();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirmDiscard() async {
    final t = context.tokens;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Bỏ nội dung này?', style: ts(t.ink, 20, w: FontWeight.w800, h: 1.25)),
            const SizedBox(height: AppTokens.s2),
            Text('Nội dung bạn đã nhập sẽ bị xóa khỏi máy này và không khôi phục được.', style: ts(t.ink2, 16, h: 1.5)),
            const SizedBox(height: AppTokens.s5),
            PillButton(label: 'Bỏ', kind: BtnKind.danger, onTap: () => Navigator.of(ctx).pop(true)),
            const SizedBox(height: AppTokens.s2),
            PillButton(label: 'Hủy', kind: BtnKind.text, onTap: () => Navigator.of(ctx).pop(false)),
          ]),
        ),
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final change = ref.watch(rejectedChangeProvider(widget.opId));
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final actions = ref.watch(rejectedActionsProvider);
    final loaded = change.asData?.value;
    final showBar = _done == _Done.none && loaded != null;

    Widget body(RejectedChange? c) {
      if (_done != _Done.none) {
        return StateBlock(
          art: const ToneArt(icon: 'check', tone: NoteTone.ok),
          title: _done == _Done.kept ? 'Đã tạo ghi chú mới' : 'Đã bỏ thay đổi',
          text: _done == _Done.kept ? 'Nội dung của bạn được giữ thành ghi chú mới và sẽ được gửi lên máy chủ khi có mạng.' : 'Nội dung đã được xóa khỏi máy này.',
          actions: [
            if (_done == _Done.kept && _newId != null) PillButton(label: 'Mở ghi chú mới', expand: false, onTap: () => context.push('/notes/edit/$_newId')),
            PillButton(label: 'Về trung tâm đồng bộ', kind: BtnKind.tonal, expand: false, onTap: _back),
          ],
        );
      }
      if (c == null) {
        return StateBlock(
          art: const ToneArt(icon: 'check', tone: NoteTone.ok),
          title: 'Thay đổi này đã được xử lý',
          text: 'Không còn gì cần làm ở đây.',
          actions: [PillButton(label: 'Quay lại', kind: BtnKind.tonal, expand: false, onTap: _back)],
        );
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          margin: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, 0),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.dangerSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
          child: Semantics(
            liveRegion: true,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppIcon('lock', color: t.danger),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Thay đổi “${c.title}” không được áp dụng', style: ts(t.danger, 16, w: FontWeight.w800, h: 1.3)),
                  const SizedBox(height: AppTokens.s1),
                  Text(c.reason.isEmpty ? 'Máy chủ không nhận thay đổi này.' : c.reason, style: ts(t.ink, 14, h: 1.45)),
                ]),
              ),
            ]),
          ),
        ),
        const Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, 0), child: NoteBox(tone: NoteTone.ok, icon: 'check', text: 'Các thay đổi khác của bạn vẫn đồng bộ bình thường.')),
        if (_failed) const Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, 0), child: NoteBox(tone: NoteTone.danger, icon: 'alert', text: 'Chưa thực hiện được. Nội dung của bạn vẫn an toàn trên máy. Thử lại nhé.')),
        Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s5, AppTokens.s5, AppTokens.s2), child: Text('NỘI DUNG BẠN ĐÃ NHẬP', style: ts(t.ink3, 12, w: FontWeight.w700, ls: .72))),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.title, style: ts(t.ink, 18, w: FontWeight.w800, h: 1.3)),
            const SizedBox(height: AppTokens.s2),
            if (c.lines.isEmpty) Text('Không có nội dung văn bản để hiển thị.', style: ts(t.ink3, 14)) else for (final l in c.lines) Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s1), child: Text(l, style: ts(t.ink, 15, h: 1.5))),
          ]),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s6), child: Text('Chúng tôi không xóa chữ nào bạn đã gõ. Hãy chọn nơi giữ nội dung này.', style: ts(t.ink3, 12))),
      ]);
    }

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s3, AppTokens.s1),
            child: Row(children: [
              Semantics(
                button: true,
                label: 'Quay lại',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _back,
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Text('Thay đổi bị từ chối', style: ts(t.ink, 17, w: FontWeight.w700))),
            ]),
          ),
          Expanded(
            child: change.when(
              skipLoadingOnRefresh: false,
              loading: () => const KeyedSubtree(key: ValueKey('rj-loading'), child: NotesSkeleton()),
              error: (_, _) => StateBlock(
                art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
                title: 'Chưa mở được thay đổi này',
                text: 'Nội dung của bạn vẫn an toàn trên máy.',
                actions: [PillButton(label: 'Thử lại', kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(rejectedChangeProvider(widget.opId)))],
              ),
              data: (c) => SingleChildScrollView(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: body(c)))),
            ),
          ),
          if (showBar)
            Container(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3),
              decoration: BoxDecoration(color: t.bg, border: Border(top: BorderSide(color: t.line))),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (loaded.canKeepAsNote)
                  PillButton(
                    label: 'Giữ bản của tôi',
                    leading: 'note',
                    onTap: canEdit && !_busy
                        ? () => _run(() async {
                              final id = await actions.keepAsNewNote(widget.opId);
                              if (mounted) {
                                setState(() {
                                  _newId = id;
                                  _done = _Done.kept;
                                });
                              }
                            })
                        : null,
                  ),
                if (loaded.canKeepAsNote) const SizedBox(height: AppTokens.s2),
                Row(children: [
                  Expanded(
                    child: PillButton(
                      label: 'Sao chép',
                      kind: BtnKind.outline,
                      leading: 'copy',
                      onTap: _busy
                          ? null
                          : () async {
                              await actions.copy(widget.opId);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(const SnackBar(content: Text('Đã sao chép nội dung')));
                              }
                            },
                    ),
                  ),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(
                    child: PillButton(
                      label: 'Bỏ',
                      kind: BtnKind.dangerSoft,
                      leading: 'trash',
                      onTap: _busy
                          ? null
                          : () async {
                              if (!await _confirmDiscard() || !mounted) return;
                              await _run(() async {
                                await actions.discard(widget.opId);
                                if (mounted) setState(() => _done = _Done.discarded);
                              });
                            },
                    ),
                  ),
                ]),
              ]),
            ),
        ]),
      ),
    );
  }
}
