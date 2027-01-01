import 'package:flutter/material.dart';
import '../../data/db/db_health.dart';
import '../../core/widgets/late_toast.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/attachment_rules.dart';
import '../../core/utils/byte_format.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/note_attachment.dart';
import '../../data/providers/attachments_providers.dart';
import '../../data/providers/notes_providers.dart';
import '../../data/repositories/attachments_repository.dart';
import '../../data/repositories/file_picker_service.dart';
import '../../l10n/l10n.dart';
import '../../l10n/collab_l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-NOTE-ATTACH (Gói WP-02, lát 1) — Tệp đính kèm của một ghi chú: lưu cục bộ; chỉ nói tới tải lên khi có nơi tải ([fileUploadAvailableProvider]).
/// Kiểm cỡ/loại/tên khi thêm; tệp thất bại giữ lại để thử lại. Thêm/gỡ/thử lại từ editor; mọi vai trò xem được danh sách.
/// Trạng thái: default, rỗng, đang tải, lỗi, ngoại tuyến, chỉ xem. Chưa có nút tải xuống (cần Storage).
class AttachmentsPage extends ConsumerStatefulWidget {
  const AttachmentsPage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<AttachmentsPage> createState() => _AttachmentsPageState();
}

class _AttachmentsPageState extends ConsumerState<AttachmentsPage> {
  String? _problem;

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _add() async {
    final picker = ref.read(filePickerProvider);
    final remover = ref.read(localFileRemoverProvider);
    if (picker == null) {
      _toast(context.l10n.attachmentPickerUnavailable);
      return;
    }
    PickedFile? f;
    try {
      f = await picker.pickFile();
    } on PickerDeniedException {
      if (mounted) _toast(context.l10n.attachmentPermDenied);
      return;
    }
    if (f == null) return;
    if (!mounted) return remover?.call([f.path]); // rời trang lúc đang chọn: không thêm, dọn bản chép trong kho
    final file = f;
    final gone = LateToast(context);
    try {
      await ref.read(attachmentsProvider(widget.noteId).notifier).add(name: file.name, sizeBytes: file.sizeBytes, localPath: file.path);
      if (mounted) setState(() => _problem = null);
    } on AttachmentException catch (e) {
      if (!mounted) return gone.show(gone.l10n.attachmentProblemText(e.problem, file.name));
      setState(() => _problem = context.l10n.attachmentProblemText(e.problem, file.name));
    } on AttachmentDeniedException catch (e) {
      mounted ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
    }
  }

  Future<void> _guard(Future<void> Function() op) async {
    final gone = LateToast(context);
    try {
      await op();
    } on AttachmentDeniedException catch (e) {
      mounted ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
    } catch (e) {
      final text = isDiskFull(e) ? gone.l10n.dbFailFull : gone.l10n.attachmentActionFailed;
      mounted ? _toast(text) : gone.show(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final uploads = ref.watch(fileUploadAvailableProvider);
    final att = ref.watch(attachmentsProvider(widget.noteId));
    final title = ref.watch(notesProvider).asData?.value.notes.where((n) => n.id == widget.noteId).firstOrNull?.title ?? context.l10n.attachmentNoteFallback;
    final notifier = ref.read(attachmentsProvider(widget.noteId).notifier);

    Widget body = att.when(
      skipLoadingOnRefresh: false,
      loading: () => const NotesSkeleton(),
      error: (e, _) => StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: context.l10n.attachmentErrorTitle,
        text: '',
        actions: [PillButton(label: context.l10n.attachmentRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(attachmentsProvider(widget.noteId)))],
      ),
      data: (list) {
        if (list.isEmpty) {
          return StateBlock(
            art: const ToneArt(icon: 'file', tone: NoteTone.neutral),
            title: context.l10n.attachmentEmptyTitle,
            text: canEdit ? teamCopy(ref, context.l10n.attachmentEmptyText, solo: context.l10n.attachmentEmptyTextSolo) : context.l10n.attachmentEmptyViewOnly,
            actions: [if (canEdit) KeyedSubtree(key: const Key('att-empty-add'), child: PillButton(label: context.l10n.attachmentAdd, leading: 'plus', expand: false, onTap: _add))],
          );
        }
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(children: [
            for (var i = 0; i < list.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
              _Row(
                a: list[i],
                uploads: uploads,
                canEdit: canEdit,
                onRemove: () => _guard(() => notifier.remove(list[i].id)),
                onRetry: () => _guard(() => notifier.retry(list[i].id)),
              ),
            ],
          ]),
        );
      },
    );

    final list = att.asData?.value;
    final total = list?.fold<int>(0, (s, a) => s + a.sizeBytes) ?? 0;
    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
            child: Row(children: [
              _IconBtn(icon: 'arrow_left', label: context.l10n.attachmentBack, onTap: () => context.canPop() ? context.pop() : context.go('/notes')),
              Expanded(child: Semantics(header: true, child: Text(context.l10n.attachmentTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800)))),
              if (canEdit) KeyedSubtree(key: const Key('att-add'), child: _IconBtn(icon: 'paperclip', label: context.l10n.attachmentAdd, onTap: _add)),
            ]),
          ),
          if (offline)
            Container(
              margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s2),
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Row(children: [AppIcon.sm('cloud_off', color: t.warn), const SizedBox(width: AppTokens.s2), Expanded(child: Text(!uploads ? context.l10n.offlineLocalOnly : offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.attachmentOffline), style: ts(t.warn, AppTokens.tSm, w: FontWeight.w600, h: 1.4)))]),
            ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s8), children: [
              Container(
                padding: const EdgeInsets.all(AppTokens.s3),
                decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
                child: Row(children: [
                  AppIcon('note', color: t.ink2),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                      if (list != null) Text(context.l10n.attachmentCountText(list.length, formatBytes(total, lang: context.l10n.localeName)), style: ts(t.ink3, AppTokens.tXs)),
                    ]),
                  ),
                ]),
              ),
              if (_problem != null) ...[const SizedBox(height: AppTokens.s3), NoteBox(tone: NoteTone.warn, icon: 'alert', text: _problem!)],
              const SizedBox(height: AppTokens.s3),
              body,
              if (canEdit && (list?.isNotEmpty ?? false)) ...[const SizedBox(height: AppTokens.s4), PillButton(label: context.l10n.attachmentAdd, leading: 'plus', onTap: _add)],
              const SizedBox(height: AppTokens.s4),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [AppIcon.sm('info', color: t.ink3), const SizedBox(width: AppTokens.s2), Expanded(child: Text(context.l10n.attachmentLimits, style: ts(t.ink3, AppTokens.tXs, h: 1.45)))]),
              if (!canEdit) Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Text(context.l10n.attachmentViewOnly, style: ts(t.ink3, AppTokens.tXs, h: 1.45))),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.a, required this.uploads, required this.canEdit, required this.onRemove, required this.onRetry});
  final NoteAttachment a;
  final bool uploads, canEdit;
  final VoidCallback onRemove, onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final kind = attachmentKindOf(a.name);
    final (String label, Color fg, Color bg) = switch (kind) {
      AttachmentKind.pdf => ('PDF', t.danger, t.dangerSoft),
      AttachmentKind.document => ('DOC', t.info, t.infoSoft),
      AttachmentKind.spreadsheet => ('XLS', t.success, t.successSoft),
      AttachmentKind.presentation => ('PPT', t.warn, t.warnSoft),
      AttachmentKind.image => ('IMG', t.primary, t.primarySoft),
      _ => ('TXT', t.ink2, t.surface3),
    };
    final size = formatBytes(a.sizeBytes, lang: context.l10n.localeName);
    final (String meta, Color metaColor) = switch (a.status) {
      AttachmentStatus.uploaded => ('$size · ${a.addedBy} · ${a.addedAt.toLocal().day}/${a.addedAt.toLocal().month}', t.ink3),
      AttachmentStatus.local => uploads ? ('$size · ${context.l10n.attachmentWaiting}', t.warn) : (size, t.ink3),
      AttachmentStatus.failed => (context.l10n.attachmentFailed, t.danger),
    };
    return Container(
      key: Key('att-${a.id}'),
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
      child: Row(children: [
        Container(width: AppTokens.touchMin, height: AppTokens.touchMin, alignment: Alignment.center, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: Text(label, style: ts(fg, AppTokens.tXs, w: FontWeight.w800))),
        const SizedBox(width: AppTokens.s3),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600, h: 1.35)),
            Text(meta, style: ts(metaColor, AppTokens.tXs, h: 1.4)),
          ]),
        ),
        if (canEdit && a.status == AttachmentStatus.failed)
          Semantics(
            button: true,
            label: context.l10n.attachmentRetryLabel(a.name),
            excludeSemantics: true, onTap: onRetry,
            child: GestureDetector(
              key: Key('att-retry-${a.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: onRetry,
              child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('refresh', color: t.primary))),
            ),
          ),
        if (canEdit)
          Semantics(
            button: true,
            label: context.l10n.attachmentRemoveLabel(a.name),
            excludeSemantics: true, onTap: onRemove,
            child: GestureDetector(
              key: Key('att-rm-${a.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: onRemove,
              child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm('trash', color: t.ink2))),
            ),
          ),
      ]),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink)))),
    );
  }
}
