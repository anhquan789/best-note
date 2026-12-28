import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/late_toast.dart';
import '../../l10n/l10n.dart';
import 'reject_reason.dart';
import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/local/local_workspace_store.dart' show localWorkspaceId;
import '../../data/providers/sync_providers.dart';
import '../../data/providers/workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import '../../data/sync/rejected_resolver.dart';
import '../../data/firebase/firestore_remote_gateway.dart' show isPersonalWorkspaceId;
import '../../data/errors/err_code.dart';
import '../../l10n/error_l10n.dart';

enum _Done { none, kept, discarded }

/// SCR-SYNC-REJECTED — thay đổi bị máy chủ từ chối (mất quyền, ghi chú đã bị xóa...). Không bao giờ tự xóa chữ đã gõ:
/// giữ thành ghi chú mới (từ Người chỉnh sửa), sao chép, hoặc bỏ (có xác nhận).
/// TODO(chờ chủ dự án): chọn không gian đích khi tạo ghi chú mới (hiện một không gian) và tab "Trên máy chủ" (máy chủ chưa trả nội dung bị từ chối).
class SyncRejectedPage extends ConsumerStatefulWidget {
  const SyncRejectedPage({super.key, required this.opId});
  final String opId;

  @override
  ConsumerState<SyncRejectedPage> createState() => _SyncRejectedPageState();
}

class _SyncRejectedPageState extends ConsumerState<SyncRejectedPage> {
  _Done _done = _Done.none;
  String? _newId;

  /// Bản vừa giữ nằm ở không gian cá nhân (Q207): câu báo và nút mở khác đi.
  bool _personal = false;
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
    final gone = LateToast(context);
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await op();
    } catch (_) {
      if (!mounted) return gone.show(gone.l10n.errMsg(ErrCode.actionFailed.msg));
      setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _titleOf(RejectedChange c) => c.title.isNotEmpty ? c.title : (c.isComment ? context.l10n.syncEntComment : context.l10n.syncRejFallbackTitle);

  Future<bool> _confirmDiscard() async {
    final t = context.tokens;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: SingleChildScrollView(primary: false, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.l10n.syncDiscardTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25)),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.syncDiscardBody, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            const SizedBox(height: AppTokens.s5),
            PillButton(label: context.l10n.syncDiscard, kind: BtnKind.danger, onTap: () => Navigator.of(ctx).pop(true)),
            const SizedBox(height: AppTokens.s2),
            PillButton(label: context.l10n.syncCancel, kind: BtnKind.text, onTap: () => Navigator.of(ctx).pop(false)),
          ])),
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
    final wid = ref.watch(currentWorkspaceIdProvider);
    final toPersonal = !canEdit && !isPersonalWorkspaceId(wid); // không sửa được ở không gian chung
    final actions = ref.watch(rejectedActionsProvider);
    final loaded = change.asData?.value;
    final showBar = _done == _Done.none && loaded != null;

    Widget body(RejectedChange? c) {
      if (_done != _Done.none) {
        return StateBlock(
          art: const ToneArt(icon: 'check', tone: NoteTone.ok),
          title: _done == _Done.kept ? (_personal ? context.l10n.syncRejKeptPersonalTitle : context.l10n.syncRejKeptTitle) : context.l10n.syncRejDiscardedTitle,
          text: _done == _Done.kept ? (_personal ? context.l10n.syncRejKeptPersonalBody : context.l10n.syncRejKeptBody) : context.l10n.syncRejDiscardedBody,
          actions: [
            if (_done == _Done.kept && _newId != null) PillButton(label: context.l10n.syncOpenNewNote, expand: false, onTap: () {
              // Ghi chú ở cá nhân: chuyển sang đó trước, không thì trình soạn tìm ở không gian đang mở và không thấy.
              if (_personal) {
                ref.read(currentWorkspaceIdProvider.notifier).set(localWorkspaceId);
                ref.read(currentRoleProvider.notifier).set(WorkspaceRole.owner);
              }
              context.push('/notes/edit/$_newId');
            }),
            PillButton(label: context.l10n.syncBackToCenter, kind: BtnKind.tonal, expand: false, onTap: _back),
          ],
        );
      }
      if (c == null) {
        return StateBlock(
          art: const ToneArt(icon: 'check', tone: NoteTone.ok),
          title: context.l10n.syncRejDoneTitle,
          text: context.l10n.syncRejDoneBody,
          actions: [PillButton(label: context.l10n.syncBack, kind: BtnKind.tonal, expand: false, onTap: _back)],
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
                  Text(context.l10n.syncRejTitle(_titleOf(c)), style: ts(t.danger, AppTokens.tBody, w: FontWeight.w800, h: 1.3)),
                  const SizedBox(height: AppTokens.s1),
                  Text(rejectReasonText(context.l10n, c.reason), style: ts(t.ink, AppTokens.tSm, h: 1.45)),
                ]),
              ),
            ]),
          ),
        ),
        Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, 0), child: NoteBox(tone: NoteTone.ok, icon: 'check', text: context.l10n.syncRejOthersOk)),
        if (_failed) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, 0), child: NoteBox(tone: NoteTone.danger, icon: 'alert', text: context.l10n.syncRejActionFail)),
        Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s5, AppTokens.s5, AppTokens.s2), child: Text(context.l10n.syncRejContentHeader, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .72))),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_titleOf(c), style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800, h: 1.3)),
            const SizedBox(height: AppTokens.s2),
            if (c.lines.isEmpty) Text(context.l10n.syncRejNoText, style: ts(t.ink3, AppTokens.tSm)) else for (final l in c.lines) Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s1), child: Text(l, style: ts(t.ink, AppTokens.tLead, h: 1.5))),
          ]),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s2), child: Text(context.l10n.syncRejChoose, style: ts(t.ink3, AppTokens.tXs))),
        // Mã gốc chỉ để báo lỗi cho nhà phát triển.
        if (c.reason.isNotEmpty && isRejectCode(c.reason))
          Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s1, AppTokens.s5, AppTokens.s2), child: SelectableText(context.l10n.syncRejTechDetail(c.reason), key: const Key('rej-tech'), style: ts(t.ink3, AppTokens.tXs))),
        const SizedBox(height: AppTokens.s4),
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
                label: context.l10n.syncBack,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _back,
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Text(context.l10n.syncRejectedTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
            ]),
          ),
          Expanded(
            child: change.when(
              skipLoadingOnRefresh: false,
              loading: () => const KeyedSubtree(key: ValueKey('rj-loading'), child: NotesSkeleton()),
              error: (_, _) => StateBlock(
                art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
                title: context.l10n.syncRejLoadFail,
                text: context.l10n.syncRejLoadFailBody,
                actions: [PillButton(label: context.l10n.syncRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(rejectedChangeProvider(widget.opId)))],
              ),
              data: (c) => SingleChildScrollView(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: body(c)))),
            ),
          ),
          if (showBar)
            Container(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3),
              decoration: BoxDecoration(color: t.bg, border: Border(top: BorderSide(color: t.line))),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (loaded.canRetry) ...[
                  PillButton(
                    label: context.l10n.syncRetry,
                    leading: 'refresh',
                    kind: BtnKind.tonal,
                    onTap: _busy
                        ? null
                        : () => _run(() async {
                              await actions.retry(widget.opId);
                              if (mounted) _back();
                            }),
                  ),
                  const SizedBox(height: AppTokens.s2),
                ],
                if (loaded.canKeepAsNote)
                  PillButton(
                    label: toPersonal ? context.l10n.syncKeepPersonal : context.l10n.syncKeepMine,
                    leading: 'note',
                    onTap: (canEdit || toPersonal) && !_busy
                        ? () => _run(() async {
                              final id = toPersonal ? await actions.keepAsPersonalNote(widget.opId) : await actions.keepAsNewNote(widget.opId);
                              if (mounted) {
                                setState(() {
                                  _newId = id;
                                  _personal = toPersonal;
                                  _done = _Done.kept;
                                });
                              }
                            })
                        : null,
                  ),
                if (loaded.canKeepAsNote) const SizedBox(height: AppTokens.s2),
                Row(children: [
                  // Không có chữ nào (liên kết, lệnh xóa) thì không có gì để chép: nút sẽ đè bảng tạm bằng chuỗi rỗng.
                  if (loaded.title.isNotEmpty || loaded.lines.isNotEmpty) ...[
                    Expanded(
                      child: PillButton(
                        label: context.l10n.syncCopy,
                        kind: BtnKind.outline,
                        leading: 'copy',
                        onTap: _busy
                            ? null
                            : () async {
                                await actions.copy(widget.opId);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(SnackBar(content: Text(context.l10n.syncCopied)));
                                }
                              },
                      ),
                    ),
                    const SizedBox(width: AppTokens.s3),
                  ],
                  Expanded(
                    child: PillButton(
                      label: context.l10n.syncDiscard,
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
