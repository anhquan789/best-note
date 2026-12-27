import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/late_toast.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../data/providers/account_deletion_providers.dart';
import '../../../data/providers/workspace_admin_providers.dart';
import '../../../data/repositories/workspace_admin_repository.dart';
import '../../../data/workspace/workspace_policy.dart';
import '../../../l10n/admin_l10n.dart';
import '../widgets/auth_widgets.dart';
import 'delete_widgets.dart';

/// SCR-AUTH-DELETE-OWNER — chủ sở hữu phải chuyển quyền hoặc xóa từng không gian chung trước khi xóa tài khoản.
/// Danh sách là không gian thật; hai nút mở màn chuyển quyền/xóa thật, quay lại thì đọc lại. Máy chủ vẫn là nơi chặn cuối.
class DeleteOwnerPage extends ConsumerStatefulWidget {
  const DeleteOwnerPage({super.key});

  @override
  ConsumerState<DeleteOwnerPage> createState() => _DeleteOwnerPageState();
}

class _DeleteOwnerPageState extends ConsumerState<DeleteOwnerPage> {
  bool _opening = false;
  WorkspaceAdminError? _error;

  Future<void> _open(String id, String location) async {
    if (_opening) return;
    final gone = LateToast(context);
    setState(() {
      _opening = true;
      _error = null;
    });
    try {
      // Hai màn thật làm việc trên không gian đang mở: chuyển sang đúng không gian trước.
      ref.invalidate(workspacesProvider);
      await ref.read(workspacesProvider.notifier).switchTo(id);
      if (!mounted) return;
      await context.push(location);
    } on WorkspaceAdminException catch (e) {
      if (!mounted) return gone.show(gone.l10n.wsAdminErrorText(e.error));
      setState(() => _error = e.error);
    } catch (_) {
      if (mounted) setState(() => _error = WorkspaceAdminError.needsNetwork);
    } finally {
      if (mounted) {
        ref.invalidate(accountDeletionImpactProvider);
        setState(() => _opening = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final state = ref.watch(accountDeletionImpactProvider);
    final impact = state.hasError || state.isLoading ? null : state.asData?.value;
    final ready = impact != null && impact.owned.isEmpty;
    return DeleteScaffold(
      title: context.l10n.authDelOwnerTitle,
      bottom: Row(children: [
        Expanded(child: PillButton(label: context.l10n.authDelOwnerCancel, kind: BtnKind.tonal, onTap: () => context.go('/settings/profile'))),
        const SizedBox(width: AppTokens.s3),
        Expanded(child: PillButton(key: const Key('del-owner-continue'), label: context.l10n.authDelOwnerContinue, kind: BtnKind.danger, onTap: ready ? () => context.push('/delete/confirm') : null)),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s5),
        children: [
          if (state.isLoading)
            const NotesSkeleton()
          else if (state.hasError) ...[
            NoteBox(key: const Key('del-owner-load-error'), tone: NoteTone.danger, icon: 'alert', text: context.l10n.authDelOwnerLoadFail),
            const SizedBox(height: AppTokens.s3),
            PillButton(key: const Key('del-owner-retry'), label: context.l10n.authDelRetry, kind: BtnKind.tonal, leading: 'refresh', onTap: () => ref.invalidate(accountDeletionImpactProvider)),
          ] else if (impact != null) ...[
            if (ready)
              Text(context.l10n.authDelOwnerAllDone, key: const Key('del-owner-done'), style: ts(t.ink, AppTokens.tH, w: FontWeight.w800))
            else ...[
              NoteBox(tone: NoteTone.warn, icon: 'lock', text: context.l10n.authDelOwnerBanner),
              const SizedBox(height: AppTokens.d18),
              Text(context.l10n.authDelOwnerRemain(impact.owned.length), style: ts(t.ink, AppTokens.tH, w: FontWeight.w800)),
              Text(context.l10n.authDelOwnerSub, style: ts(t.ink3, AppTokens.tXs)),
              if (_error != null) ...[
                const SizedBox(height: AppTokens.s3),
                NoteBox(tone: NoteTone.danger, icon: 'alert', text: context.l10n.wsAdminErrorText(_error!)),
              ],
              for (final w in impact.owned) ...[
                const SizedBox(height: AppTokens.d14),
                _OwnedCard(
                  workspace: w,
                  onTransfer: _opening ? null : () => _open(w.id, '/settings/workspace/transfer?then=%2Fdelete%2Fowner'),
                  onDelete: _opening ? null : () => _open(w.id, '/settings/workspace/delete'),
                ),
              ],
            ],
            if (impact.pending.isNotEmpty) ...[
              const SizedBox(height: AppTokens.d18),
              NoteBox(tone: NoteTone.info, icon: 'info', text: context.l10n.authDelSharedPending(impact.pending.join(', '))),
            ],
          ],
        ],
      ),
    );
  }
}

class _OwnedCard extends StatelessWidget {
  const _OwnedCard({required this.workspace, required this.onTransfer, required this.onDelete});
  final WorkspaceSummary workspace;
  final VoidCallback? onTransfer, onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final w = workspace;
    return Container(
      key: Key('del-own-${w.id}'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.d20), border: Border.all(color: t.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: AppTokens.s10,
            height: AppTokens.s10,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.eventColors[w.colorIndex % t.eventColors.length], borderRadius: BorderRadius.circular(AppTokens.rMd)),
            child: Text(w.initial, style: ts(t.onColor, AppTokens.tLead, w: FontWeight.w800)),
          ),
          const SizedBox(width: AppTokens.s3),
          Expanded(child: Text(w.name, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800))),
        ]),
        const SizedBox(height: AppTokens.d14),
        PillButton(key: Key('del-transfer-${w.id}'), label: context.l10n.authDelOwnerTransfer, kind: BtnKind.tonal, leading: 'crown', small: true, height: AppTokens.touchMin, onTap: onTransfer),
        const SizedBox(height: AppTokens.s2),
        PillButton(key: Key('del-delete-${w.id}'), label: context.l10n.authDelOwnerDelete, kind: BtnKind.dangerSoft, leading: 'trash', small: true, height: AppTokens.touchMin, onTap: onDelete),
      ]),
    );
  }
}
