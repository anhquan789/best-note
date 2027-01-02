import 'late_toast.dart';
import 'sheet_message.dart';
import '../../data/errors/err_code.dart';
import 'dart:async';

import '../../l10n/error_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/workspace_role.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';
import 'state_block.dart';
import '../../data/models/share_link.dart';
import '../../data/providers/share_link_providers.dart' show sharePortProvider;
import '../../data/providers/share_providers.dart';
import '../../data/repositories/share_repository.dart';
import '../../l10n/l10n.dart';
import 'route_guard.dart';
import 'send_button.dart';
import 'sheet_parts.dart';

/// SCR-SHARE-NOTE — sheet chia sẻ ghi chú: liên kết thành viên (mở theo vai trò của từng người, không cấp thêm quyền)
/// hoặc liên kết công khai (chỉ chủ/quản trị viên bật, có xác nhận). Sao chép liên kết; "Gửi…" chờ bảng chia sẻ của hệ điều hành.
/// Trạng thái: default, ngoại tuyến (có/chưa có liên kết), thùng rác, không có quyền xem, loading, error.
/// "Gửi" đi qua [sharePortProvider]. TODO(chờ chủ dự án): trang xem công khai.
Future<void> showShareNoteSheet(BuildContext context, {required String noteId, required String title}) {
  final container = ProviderScope.containerOf(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    backgroundColor: context.tokens.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
    builder: (_) => UncontrolledProviderScope(container: container, child: ShareNoteSheet(noteId: noteId, title: title)),
  );
}

class ShareNoteSheet extends ConsumerStatefulWidget {
  const ShareNoteSheet({super.key, required this.noteId, required this.title});
  final String noteId, title;

  @override
  ConsumerState<ShareNoteSheet> createState() => _ShareNoteSheetState();
}

class _ShareNoteSheetState extends ConsumerState<ShareNoteSheet> {
  WorkspaceRole _preview = WorkspaceRole.commenter;
  bool _warn = false, _copied = false, _busy = false;
  Timer? _copyTimer;

  @override
  void dispose() {
    _copyTimer?.cancel();
    super.dispose();
  }

  void _toast(String m) => showSheetMessage(context, m);

  /// Câu lỗi của lần tạo liên kết thành viên hỏng; null = chưa hỏng. Có lỗi thì bảng hiện nút thử lại thay cho khung chờ.
  Object? _linkError;

  Future<void> _ensureLink() async {
    final gone = LateToast(context);
    try {
      await ref.read(shareProvider(widget.noteId).notifier).ensureMemberLink();
    } catch (e) {
      if (!mounted) return gone.show(e is ShareException ? gone.l10n.errMsg(e.message) : gone.l10n.errMsg(ErrCode.actionFailed.msg));
      setState(() => _linkError = e);
    }
  }

  void _retryLink() {
    setState(() => _linkError = null);
    unawaited(_ensureLink());
  }

  Future<void> _run(Future<void> Function() op) async {
    final gone = LateToast(context);
    setState(() => _busy = true);
    try {
      await op();
    } on ShareException catch (e) {
      mounted && !isClosed(context) ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy(ShareLink link) async {
    final host = ref.read(shareHostProvider);
    if (host == null) return;
    await Clipboard.setData(ClipboardData(text: link.url(host)));
    if (!mounted) return;
    setState(() => _copied = true);
    _toast(context.l10n.shareCopiedToast);
    _copyTimer?.cancel();
    _copyTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final share = ref.watch(shareProvider(widget.noteId));
    final offline = ref.watch(offlineProvider);
    final role = ref.watch(currentRoleProvider);
    final host = ref.watch(shareHostProvider);
    final workspace = ref.watch(currentWorkspaceNameProvider);

    // Tự tạo liên kết thành viên khi có mạng và chưa có (prototype: khung xương rồi hiện mã).
    ref.listen(shareProvider(widget.noteId), (_, next) {
      final s = next.asData?.value;
      if (host != null && s != null && s.blocked == null && s.member == null && !ref.read(offlineProvider)) {
        unawaited(_ensureLink());
      }
    });

    Widget body;
    if (host == null) {
      // Flavor chưa có tên miền chia sẻ (prod): không tạo hay hiện liên kết nào.
      body = KeyedSubtree(
        key: const Key('share-unavailable'),
        child: StateBlock(
          art: const ToneArt(icon: 'link', tone: NoteTone.neutral),
          title: context.l10n.shareSheetTitle,
          text: context.l10n.shareUnavailableText,
          actions: [PillButton(label: context.l10n.shareClose, kind: BtnKind.tonal, expand: false, onTap: () => Navigator.of(context).pop())],
        ),
      );
    } else if (share.isLoading && !share.hasValue) {
      body = Semantics(label: context.l10n.shareLoading, child: const Padding(padding: EdgeInsets.symmetric(vertical: AppTokens.s6), child: Center(child: CircularProgressIndicator())));
    } else if (share.hasError && !share.hasValue) {
      body = StateBlock(
        art: const ToneArt(icon: 'cloud_off', tone: NoteTone.warn),
        title: context.l10n.shareSheetTitle,
        text: share.error is ShareException ? context.l10n.errMsg((share.error! as ShareException).message) : '${share.error}',
        actions: [PillButton(label: context.l10n.shareRetry, expand: false, onTap: () => ref.invalidate(shareProvider(widget.noteId)))],
      );
    } else {
      final s = share.requireValue;
      if (s.blocked != null) {
        final trash = s.blocked == ShareBlock.trash;
        body = StateBlock(
          art: ToneArt(icon: trash ? 'trash' : 'lock', tone: NoteTone.neutral),
          title: trash ? context.l10n.shareTrashTitle : context.l10n.shareNoAccessTitle,
          text: trash ? context.l10n.shareTrashText : context.l10n.shareNoAccessText,
          actions: [PillButton(label: context.l10n.shareClose, kind: BtnKind.tonal, expand: false, onTap: () => Navigator.of(context).pop())],
        );
      } else {
        final noLink = s.member == null && offline;
        final active = s.public ?? s.member;
        final isPub = s.public != null;
        final canPublic = role.canAdmin;
        body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _ObjectCard(title: widget.title),
          if (noLink) NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.shareOfflineNoLink) else if (offline) NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.shareOfflineHasLink),
          if (offline) const SizedBox(height: AppTokens.s3),
          _Section(context.l10n.shareWhoCanOpen),
          _Option(
            selected: !isPub,
            icon: 'users',
            title: context.l10n.shareMembers(workspace),
            text: context.l10n.shareMembersText,
            onTap: () {
              if (isPub && !_busy) _run(ref.read(shareProvider(widget.noteId).notifier).disablePublic);
              setState(() => _warn = false);
            },
          ),
          _Option(
            selected: isPub,
            locked: !canPublic,
            disabled: offline,
            icon: 'globe',
            title: context.l10n.sharePublicOption,
            text: canPublic ? context.l10n.sharePublicOptionText : context.l10n.shareAdminOnly,
            onTap: () {
              if (!canPublic) return _toast(context.l10n.shareAdminOnly);
              if (offline) return _toast(context.l10n.shareNeedNetPublic);
              if (!isPub) setState(() => _warn = true);
            },
          ),
          if (_warn && !isPub)
            Container(
              margin: const EdgeInsets.symmetric(vertical: AppTokens.s2),
              padding: const EdgeInsets.all(AppTokens.s4),
              decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Semantics(liveRegion: true, child: Text(context.l10n.shareWarnTitle, style: ts(t.warn, AppTokens.tBody, w: FontWeight.w800))),
                const SizedBox(height: AppTokens.s2),
                Text(context.l10n.shareWarnText, style: ts(t.ink, AppTokens.tSm, h: 1.4)),
                const SizedBox(height: AppTokens.s3),
                Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
                  PillButton(label: context.l10n.shareCancel, kind: BtnKind.text, expand: false, onTap: () => setState(() => _warn = false)),
                  PillButton(
                    label: context.l10n.shareWarnYes,
                    expand: false,
                    small: true,
                    onTap: _busy
                        ? null
                        : () {
                            setState(() => _warn = false);
                            _run(ref.read(shareProvider(widget.noteId).notifier).enablePublic);
                          },
                  ),
                ]),
              ]),
            ),
          const SizedBox(height: AppTokens.s3),
          if (!isPub) _MemberPerm(preview: _preview, workspace: workspace, onPick: (r) => setState(() => _preview = r)) else _PublicPerm(onOff: _busy ? null : () => _run(ref.read(shareProvider(widget.noteId).notifier).disablePublic)),
          _Section(context.l10n.shareLink),
          if (active == null && _linkError != null && !offline) ...[
            Semantics(
              liveRegion: true,
              child: NoteBox(
                key: const Key('share-link-error'),
                tone: NoteTone.danger,
                icon: 'alert',
                text: switch (_linkError) { final ShareException e => context.l10n.errMsg(e.message), _ => context.l10n.errText(ErrCode.linkCreateNet) },
              ),
            ),
            const SizedBox(height: AppTokens.s2),
            PillButton(label: context.l10n.shareRetry, kind: BtnKind.tonal, leading: 'refresh', onTap: _retryLink),
          ] else
            _LinkBox(link: active, host: host, noLink: noLink, flash: _copied),
          if (!noLink) ...[
            const SizedBox(height: AppTokens.s2),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppIcon.sm('lock', color: t.ink3),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: Text(context.l10n.shareAnatomy, style: ts(t.ink3, AppTokens.tXs, h: 1.4))),
            ]),
          ],
          const SizedBox(height: AppTokens.s3),
          PillButton(label: _copied ? context.l10n.shareCopied : context.l10n.shareCopy, kind: BtnKind.tonal, leading: _copied ? 'check' : 'copy', onTap: noLink || active == null ? null : () => _copy(active)),
          // Chưa có bảng chia sẻ của hệ điều hành ở bản phát hành thì ẩn "Gửi" (vẫn còn "Sao chép").
          if (ref.watch(sharePortProvider) != null) ...[
            const SizedBox(height: AppTokens.s2),
            SendButton(label: context.l10n.shareSend, leading: 'share_ios', enabled: !noLink && active != null && ref.watch(shareHostProvider) != null, text: () => active!.url(ref.read(shareHostProvider)!)),
          ],
        ]);
      }
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SheetGrabber(),
        const SizedBox(height: AppTokens.s3),
        Semantics(header: true, child: Text(context.l10n.shareSheetTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
        const SizedBox(height: AppTokens.s3),
        body,
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, AppTokens.s5, 0, AppTokens.s2),
        child: Semantics(header: true, child: Text(text.toUpperCase(), style: ts(context.tokens.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6))),
      );
}

class _ObjectCard extends StatelessWidget {
  const _ObjectCard({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return Container(
      margin: const EdgeInsets.only(bottom: AppTokens.s3),
      padding: const EdgeInsets.all(AppTokens.s3),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
      child: Row(children: [
        Container(width: AppTokens.s10, height: AppTokens.s10, alignment: Alignment.center, decoration: BoxDecoration(color: palette.first, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: AppIcon('note', color: t.onColor)),
        const SizedBox(width: AppTokens.s3),
        Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
      ]),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.selected, required this.icon, required this.title, required this.text, required this.onTap, this.locked = false, this.disabled = false});
  final bool selected, locked, disabled;
  final String icon, title, text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: !locked && !disabled,
      label: '$title. $text',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: locked || disabled ? .55 : 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            margin: const EdgeInsets.only(bottom: AppTokens.s2),
            padding: const EdgeInsets.all(AppTokens.s3),
            decoration: BoxDecoration(color: selected ? t.primarySoft : t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: selected ? t.primary : t.line, width: selected ? 2 : 1.5)),
            child: Row(children: [
              Container(width: AppTokens.s10, height: AppTokens.s10, alignment: Alignment.center, decoration: BoxDecoration(color: selected ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: AppIcon(icon, color: selected ? t.primaryInk : t.ink2)),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
                  Text(text, style: ts(t.ink3, AppTokens.tXs, h: 1.35)),
                ]),
              ),
              if (locked) Padding(padding: const EdgeInsets.only(left: AppTokens.s2), child: AppIcon.sm('lock', color: t.ink3)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _MemberPerm extends StatelessWidget {
  const _MemberPerm({required this.preview, required this.workspace, required this.onPick});
  final WorkspaceRole preview;
  final String workspace;
  final ValueChanged<WorkspaceRole> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final roles = [(WorkspaceRole.viewer, context.l10n.shareRoleViewer), (WorkspaceRole.commenter, context.l10n.shareRoleCommenter), (WorkspaceRole.editor, context.l10n.shareRoleEditor)];
    final caps = [(context.l10n.shareCapView, 0), (context.l10n.shareCapComment, 1), (context.l10n.shareCapEdit, 2)];
    final level = switch (preview) { WorkspaceRole.viewer => 0, WorkspaceRole.commenter => 1, _ => 2 };
    return Container(
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.l10n.shareNoExtra, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w800)),
        const SizedBox(height: AppTokens.s1),
        Text(context.l10n.shareRoleHelp(workspace), style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
        const SizedBox(height: AppTokens.s3),
        Container(
          padding: const EdgeInsets.all(AppTokens.s1),
          decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Row(children: [
            for (final (r, label) in roles)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: preview == r,
                  label: label,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onPick(r),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: preview == r ? t.surface : null, borderRadius: BorderRadius.circular(AppTokens.rPill), boxShadow: preview == r ? t.elev1 : null),
                      child: Text(label, style: ts(preview == r ? t.ink : t.ink2, AppTokens.tSm, w: FontWeight.w700)),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: AppTokens.s3),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (label, need) in caps)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.d3),
              decoration: BoxDecoration(color: level >= need ? t.successSoft : t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AppIcon.sm(level >= need ? 'check' : 'x', color: level >= need ? t.success : t.ink3),
                const SizedBox(width: AppTokens.s1),
                Text(label, style: ts(level >= need ? t.success : t.ink3, AppTokens.tXs, w: FontWeight.w700).copyWith(decoration: level >= need ? null : TextDecoration.lineThrough)),
              ]),
            ),
        ]),
      ]),
    );
  }
}

class _PublicPerm extends StatelessWidget {
  const _PublicPerm({required this.onOff});
  final VoidCallback? onOff;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.l10n.sharePublicOn, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s1),
            Text(context.l10n.sharePublicOnText, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
          ]),
        ),
        const SizedBox(width: AppTokens.s3),
        Semantics(
          toggled: true,
          label: context.l10n.sharePublicOn,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onOff,
            child: SizedBox(
              width: AppTokens.touchLg,
              height: AppTokens.touchMin,
              child: Center(
                child: Container(
                  width: AppTokens.touch,
                  height: AppTokens.d28,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.all(AppTokens.d3),
                  decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Container(width: AppTokens.d22, height: AppTokens.d22, decoration: BoxDecoration(color: t.primaryInk, shape: BoxShape.circle)),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _LinkBox extends StatelessWidget {
  const _LinkBox({required this.link, required this.host, required this.noLink, required this.flash});
  final ShareLink? link;
  final String host;
  final bool noLink, flash;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final mono = ts(t.ink3, AppTokens.tSm, w: FontWeight.w600).copyWith(fontFamily: AppTokens.fontMono, fontFamilyFallback: AppTokens.fontMonoFallback);
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
      decoration: BoxDecoration(color: flash ? t.successSoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg), border: flash ? Border.all(color: t.success, width: 2) : null),
      child: noLink
          ? Text(context.l10n.shareNoLinkYet, style: ts(t.ink3, AppTokens.tSm))
          : link == null
              ? Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [Text('$host/n/', style: mono), Container(width: AppTokens.d80, height: AppTokens.d18, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.d6)))])
              : Semantics(
                  label: link!.url(host),
                  child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(link!.display(host), style: mono),
                    Container(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s1h, vertical: AppTokens.sHalf), decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.d6)), child: Text(link!.shortCode, style: mono.copyWith(color: t.primary, fontWeight: FontWeight.w800))),
                  ]),
                ),
    );
  }
}
