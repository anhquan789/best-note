import 'dart:io';

import '../../core/widgets/late_toast.dart';
import '../../core/widgets/sync_text.dart';
import '../../core/env/app_env.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/attachment_rules.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/note_attachment.dart';
import '../../data/providers/attachments_providers.dart';
import '../../data/repositories/attachments_repository.dart';
import '../../data/repositories/file_picker_service.dart';
import 'image_viewer_page.dart';
import '../../l10n/collab_l10n.dart';
import '../../l10n/l10n.dart';

/// SCR-NOTE-IMAGE (Gói WP-02, lát 1) — Ảnh trong ghi chú: lưới ảnh đính kèm, thêm từ thư viện/máy ảnh (editor+), xem toàn màn hình.
/// Ảnh lưu cục bộ như tệp đính kèm (cùng luật cỡ/loại/tên). Trạng thái: default, rỗng, lỗi, từ chối quyền, ngoại tuyến, chỉ xem.
class NoteImagesPage extends ConsumerStatefulWidget {
  const NoteImagesPage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<NoteImagesPage> createState() => _NoteImagesPageState();
}

class _NoteImagesPageState extends ConsumerState<NoteImagesPage> {
  String? _problem;

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _permissionDialog() => showDialog<void>(
        context: context,
        builder: (ctx) {
          final t = ctx.tokens;
          return Dialog(
            backgroundColor: t.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
            child: SingleChildScrollView(child: Padding(
              padding: const EdgeInsets.all(AppTokens.s5),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Semantics(header: true, child: Text(context.l10n.imagePermTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
                const SizedBox(height: AppTokens.s2),
                Text(context.l10n.imagePermText(ref.watch(appEnvProvider).appName), style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
                const SizedBox(height: AppTokens.s5),
                Row(children: [
                  Expanded(child: PillButton(label: context.l10n.imageLater, kind: BtnKind.text, onTap: () => Navigator.of(ctx).pop())),
                  const SizedBox(width: AppTokens.s2),
                  Expanded(
                    child: PillButton(
                      label: context.l10n.imageHowToEnable,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _toast(context.l10n.imageSettingsHint);
                      },
                    ),
                  ),
                ]),
              ]),
            )),
          );
        },
      );

  Future<void> _addFrom(Future<List<PickedFile>> Function(FilePickerService p) pick) async {
    final picker = ref.read(filePickerProvider);
    final remover = ref.read(localFileRemoverProvider);
    if (picker == null) {
      _toast(context.l10n.imagePickerUnavailable);
      return;
    }
    final List<PickedFile> files;
    try {
      files = await pick(picker);
    } on PickerDeniedException {
      if (mounted) await _permissionDialog();
      return;
    } on PickerUnsupportedException {
      if (mounted) _toast(context.l10n.imageCameraUnsupported);
      return;
    }
    if (!mounted) return remover?.call([for (final f in files) f.path]); // rời trang lúc đang chọn: không thêm, dọn bản chép trong kho
    if (files.isEmpty) return;
    final gone = LateToast(context); // lấy trước các await bên dưới
    final l10n = gone.l10n;
    final list = attachmentsProvider(widget.noteId);
    final container = ProviderScope.containerOf(context, listen: false);
    final hold = container.listen(list, (_, _) {}); // rời màn giữa chừng vẫn thêm đủ các ảnh đã chọn
    String? problem;
    try {
      for (var i = 0; i < files.length; i++) {
        final f = files[i];
        if (!isImageName(cleanAttachmentName(f.name))) {
          problem = l10n.imageNotImage(f.name);
          await container.read(list.notifier).discard(f.path);
          continue;
        }
        try {
          await container.read(list.notifier).add(name: f.name, sizeBytes: f.sizeBytes, localPath: f.path);
        } on AttachmentException catch (e) {
          problem = l10n.attachmentProblemText(e.problem, f.name);
        } on AttachmentDeniedException catch (e) {
          // Không đủ quyền: các ảnh còn lại cũng không thêm được, dọn bản chép của chúng.
          for (final rest in files.skip(i + 1)) {
            await container.read(list.notifier).discard(rest.path);
          }
          mounted ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
          return;
        } catch (_) {
          problem = l10n.attachmentActionFailed; // một ảnh hỏng không làm mất các ảnh khác
        }
      }
    } finally {
      hold.close();
    }
    if (mounted) {
      setState(() => _problem = problem);
    } else if (problem != null) {
      gone.show(problem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final uploads = ref.watch(fileUploadAvailableProvider);
    final att = ref.watch(attachmentsProvider(widget.noteId));
    final images = [for (final a in att.asData?.value ?? const <NoteAttachment>[]) if (isImageName(a.name)) a];

    final addButtons = Row(children: [
      Expanded(child: KeyedSubtree(key: const Key('img-lib'), child: PillButton(label: context.l10n.imageLibrary, kind: BtnKind.tonal, leading: 'image', onTap: () => _addFrom((p) => p.pickImages())))),
      const SizedBox(width: AppTokens.s3),
      Expanded(
        child: KeyedSubtree(
          key: const Key('img-cam'),
          child: PillButton(
            label: context.l10n.imageCamera,
            kind: BtnKind.tonal,
            leading: 'camera',
            onTap: () => _addFrom((p) async {
              final f = await p.takePhoto();
              return f == null ? const [] : [f];
            }),
          ),
        ),
      ),
    ]);

    final Widget body = att.when(
      skipLoadingOnRefresh: false,
      loading: () => const NotesSkeleton(),
      error: (e, _) => StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: context.l10n.imageErrorTitle,
        text: '',
        actions: [PillButton(label: context.l10n.attachmentRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(attachmentsProvider(widget.noteId)))],
      ),
      data: (_) => images.isEmpty
          ? StateBlock(
              art: const ToneArt(icon: 'image', tone: NoteTone.neutral),
              title: context.l10n.imageEmptyTitle,
              text: canEdit ? teamCopy(ref, context.l10n.imageEmptyText, solo: context.l10n.imageEmptyTextSolo) : context.l10n.imageEmptyViewOnly,
              actions: const [],
            )
          : LayoutBuilder(builder: (context, c) {
              final w = (c.maxWidth - AppTokens.s3) / 2;
              return Wrap(spacing: AppTokens.s3, runSpacing: AppTokens.s3, children: [
                for (var i = 0; i < images.length; i++)
                  SizedBox(
                    width: w,
                    child: _Tile(
                      a: images[i],
                      index: i,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => ImageViewerPage(noteId: widget.noteId, initialId: images[i].id))),
                    ),
                  ),
              ]);
            }),
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.attachmentBack,
                excludeSemantics: true, onTap: () => context.canPop() ? context.pop() : context.go('/notes'),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/notes'),
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Semantics(header: true, child: Text(context.l10n.imageTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800)))),
            ]),
          ),
          if (offline)
            Container(
              margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s2),
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Row(children: [AppIcon.sm('cloud_off', color: t.warn), const SizedBox(width: AppTokens.s2), Expanded(child: Text(uploads ? context.l10n.imageOffline : context.l10n.offlineLocalOnly, style: ts(t.warn, AppTokens.tSm, w: FontWeight.w600, h: 1.4)))]),
            ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s8), children: [
              if (att.hasValue) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: Text(context.l10n.imageCount(images.length), style: ts(t.ink3, AppTokens.tSm, w: FontWeight.w700))),
              if (_problem != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(tone: NoteTone.warn, icon: 'alert', text: _problem!)),
              body,
              if (canEdit) ...[const SizedBox(height: AppTokens.s4), addButtons],
              if (images.isNotEmpty) Padding(padding: const EdgeInsets.only(top: AppTokens.s4), child: Text(context.l10n.imageHint, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tXs, h: 1.45))),
              if (!canEdit) Padding(padding: const EdgeInsets.only(top: AppTokens.s3), child: Text(context.l10n.imageViewOnly, style: ts(t.ink3, AppTokens.tXs, h: 1.45))),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.a, required this.index, required this.onTap});
  final NoteAttachment a;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: context.l10n.imageOpen(a.name),
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        key: Key('img-${a.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(borderRadius: BorderRadius.circular(AppTokens.rLg), child: AspectRatio(aspectRatio: 4 / 3, child: AttachmentImage(a: a, color: t.eventColors[index % t.eventColors.length]))),
          const SizedBox(height: AppTokens.s1),
          Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink2, AppTokens.tXs, w: FontWeight.w600)),
        ]),
      ),
    );
  }
}

/// Hình của một ảnh đính kèm: ảnh thật nếu có tệp cục bộ, không thì ô màu kèm biểu tượng (bản giả/debug).
class AttachmentImage extends ConsumerWidget {
  const AttachmentImage({super.key, required this.a, required this.color, this.fit = BoxFit.cover});
  final NoteAttachment a;
  final Color color;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    if (a.localPath.isEmpty) return _placeholder(t);
    // Thư mục app có thể đã đổi chỗ sau khi cập nhật: tìm tệp theo tên trong kho hiện tại (Q346).
    // Đường dẫn còn đúng thì hiện ngay, không chờ dò để khỏi nháy ô trống.
    final path = File(a.localPath).existsSync() ? a.localPath : ref.watch(attachmentFilePathProvider(a.localPath)).asData?.value;
    if (path != null && File(path).existsSync()) return Image.file(File(path), fit: fit, errorBuilder: (_, _, _) => _placeholder(t));
    return _placeholder(t);
  }

  Widget _placeholder(AppTokens t) => ColoredBox(color: color, child: Center(child: AppIcon('image', size: 32, color: t.onColor)));
}
