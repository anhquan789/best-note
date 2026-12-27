import '../../core/widgets/route_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/attachment_rules.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/note_attachment.dart';
import '../../data/providers/attachments_providers.dart';
import 'note_images_page.dart' show AttachmentImage;
import '../../l10n/l10n.dart';
import '../../l10n/collab_l10n.dart';

/// Các bậc phóng của nút +/− (chụm hai ngón vẫn dùng được).
const imageZoomSteps = [1.0, 1.5, 2.0, 3.0];

/// Xem ảnh toàn màn hình (SCR-NOTE-IMAGE): trước/sau, phóng theo bậc, xóa khỏi ghi chú (editor+).
class ImageViewerPage extends ConsumerStatefulWidget {
  const ImageViewerPage({super.key, required this.noteId, required this.initialId});
  final String noteId, initialId;

  @override
  ConsumerState<ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends ConsumerState<ImageViewerPage> {
  late String _id = widget.initialId;
  int _zoom = 0;
  final _ctl = TransformationController();
  final _viewer = GlobalKey();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  List<NoteAttachment> get _images => [for (final a in ref.read(attachmentsProvider(widget.noteId)).asData?.value ?? const <NoteAttachment>[]) if (isImageName(a.name)) a];

  void _setZoom(int z) {
    final i = z.clamp(0, imageZoomSteps.length - 1);
    setState(() => _zoom = i);
    final s = imageZoomSteps[i];
    _ctl.value = Matrix4.diagonal3Values(s, s, 1);
  }

  /// Dịch ảnh đã phóng to nửa khung theo hướng ([dx], [dy]), không vượt mép: thay cho kéo với trình đọc màn hình và công tắc (Q317).
  void _pan(double dx, double dy) {
    final size = _viewer.currentContext?.size;
    if (size == null) return;
    final s = imageZoomSteps[_zoom];
    final at = _ctl.value.getTranslation();
    final x = (at.x - dx * size.width / 2).clamp(size.width * (1 - s), 0.0);
    final y = (at.y - dy * size.height / 2).clamp(size.height * (1 - s), 0.0);
    _ctl.value = Matrix4.diagonal3Values(s, s, 1)..setTranslationRaw(x, y, 0);
  }

  Map<CustomSemanticsAction, VoidCallback>? _panActions() => _zoom == 0
      ? null
      : {
          CustomSemanticsAction(label: context.l10n.imagePanLeft): () => _pan(-1, 0),
          CustomSemanticsAction(label: context.l10n.imagePanRight): () => _pan(1, 0),
          CustomSemanticsAction(label: context.l10n.imagePanUp): () => _pan(0, -1),
          CustomSemanticsAction(label: context.l10n.imagePanDown): () => _pan(0, 1),
        };

  void _go(int to) {
    final list = _images;
    if (to < 0 || to >= list.length) return;
    setState(() => _id = list[to].id);
    _setZoom(0);
  }

  Future<void> _delete() async {
    final list = _images;
    final i = list.indexWhere((a) => a.id == _id);
    if (i < 0) return;
    final messenger = ScaffoldMessenger.of(context);
    final failedText = context.l10n.imageDeleteFailed;
    try {
      await ref.read(attachmentsProvider(widget.noteId).notifier).remove(_id);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failedText)));
      return;
    }
    if (!mounted) return;
    final rest = _images;
    if (rest.isEmpty) {
      if (isOnTop(context)) Navigator.of(context).pop();
    } else {
      setState(() => _id = rest[i.clamp(0, rest.length - 1)].id);
      _setZoom(0);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.imageDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    ref.watch(attachmentsProvider(widget.noteId));
    final list = _images;
    final i = list.indexWhere((a) => a.id == _id);
    if (i < 0) return const SizedBox.shrink();
    final a = list[i];
    Widget btn(String key, String icon, String label, VoidCallback? onTap) => Semantics(
          button: true,
          enabled: onTap != null,
          label: label,
          excludeSemantics: true, onTap: onTap,
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: onTap == null ? AppTokens.white.withValues(alpha: .35) : AppTokens.white))),
          ),
        );
    return Scaffold(
      key: const Key('iv'),
      backgroundColor: AppTokens.black,
      body: SafeArea(
        child: Column(children: [
          Row(children: [
            btn('iv-close', 'x', context.l10n.imageClose, () => Navigator.of(context).pop()),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(AppTokens.white, AppTokens.tBody, w: FontWeight.w700)),
                Text(imagePosition(i + 1, list.length), style: ts(AppTokens.white.withValues(alpha: .75), AppTokens.tXs)),
              ]),
            ),
            if (canEdit) btn('iv-del', 'trash', context.l10n.imageDelete, _delete),
          ]),
          Expanded(
            child: Semantics(
              key: _viewer,
              container: true,
              image: true,
              label: a.name,
              customSemanticsActions: _panActions(),
              child: InteractiveViewer(
                transformationController: _ctl,
                minScale: 1,
                maxScale: imageZoomSteps.last,
                child: Center(child: AspectRatio(aspectRatio: 4 / 3, child: AttachmentImage(a: a, color: t.eventColors[i % t.eventColors.length], fit: BoxFit.contain))),
              ),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            btn('iv-prev', 'chevron_l', context.l10n.imagePrev, i > 0 ? () => _go(i - 1) : null),
            btn('iv-zout', 'minus', context.l10n.imageZoomOut, _zoom > 0 ? () => _setZoom(_zoom - 1) : null),
            SizedBox(width: AppTokens.touchLg, child: Text(imageZoom(imageZoomSteps[_zoom]), key: const Key('iv-zoom'), textAlign: TextAlign.center, style: ts(AppTokens.white, AppTokens.tSm, w: FontWeight.w700))),
            btn('iv-zin', 'plus', context.l10n.imageZoomIn, _zoom < imageZoomSteps.length - 1 ? () => _setZoom(_zoom + 1) : null),
            btn('iv-next', 'chevron_r', context.l10n.imageNext, i < list.length - 1 ? () => _go(i + 1) : null),
          ]),
          const SizedBox(height: AppTokens.s2),
        ]),
      ),
    );
  }
}
