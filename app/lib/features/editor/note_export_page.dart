import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/export/note_export.dart';
import '../../data/models/note_document.dart';
import '../../data/models/tag.dart';
import '../../data/providers/export_providers.dart';
import '../../data/providers/note_view_providers.dart';
import '../../data/providers/notes_providers.dart';
import '../../data/providers/tags_providers.dart';
import 'note_export_strings.dart';

/// SCR-NOTE-EXPORT (Gói WP-05, lát 1) — xuất một ghi chú ra tệp Markdown hoặc Văn bản ngay trên máy (dùng được khi ngoại tuyến); PDF cần bộ tạo PDF chưa có ở bản này nên báo "chưa khả dụng".
/// Sau khi tạo: tên tệp, dung lượng, xem trước vài dòng, nút Chia sẻ (chưa khả dụng ở bản release cho tới khi nối `share_plus`). Bình luận/tệp đính kèm chưa đưa vào tệp.
/// Trạng thái: chọn tùy chọn, đang tạo, đã tạo, đang tải, lỗi.
class NoteExportPage extends ConsumerStatefulWidget {
  const NoteExportPage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<NoteExportPage> createState() => _NoteExportPageState();
}

class _NoteExportPageState extends ConsumerState<NoteExportPage> {
  NoteExportFormat _format = NoteExportFormat.markdown;
  bool _busy = false;
  ExportedNote? _file;

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _create(NoteDocument doc, List<String> tags) async {
    setState(() => _busy = true);
    final f = await Future(() => exportNote(doc, tags: tags, format: _format));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _file = f;
    });
  }

  Future<void> _share() async {
    final f = _file, sink = ref.read(noteFileSinkProvider);
    if (f == null || sink == null) return;
    final ok = await sink.share(f);
    if (mounted) _toast(ok ? NoteExportStrings.shared : NoteExportStrings.shareFailed);
  }

  void _back() => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}');

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final async = ref.watch(noteViewDocProvider(widget.noteId));
    final tagNames = {for (final x in ref.watch(tagsProvider).asData?.value ?? const <Tag>[]) x.id: x.name};
    final item = ref.watch(notesProvider).asData?.value.notes.where((n) => n.id == widget.noteId).firstOrNull;
    final tags = [for (final id in item?.tagIds ?? const <String>[]) if (tagNames[id] != null) tagNames[id]!];
    final sink = ref.watch(noteFileSinkProvider);
    Widget segment(NoteExportFormat f, String label, {bool enabled = true}) {
      final on = _format == f;
      return Semantics(
        button: true,
        selected: on,
        enabled: enabled,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          key: Key('ex-fmt-${f.name}'),
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => setState(() => _format = f) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touch),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
            decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: on ? Border.all(color: t.primary) : null),
            child: Center(widthFactor: 1, child: Text(label, style: ts(!enabled ? t.ink3 : (on ? t.primary : t.ink), AppTokens.tSm, w: FontWeight.w700))),
          ),
        ),
      );
    }

    final Widget body = async.when(
      loading: () => const SingleChildScrollView(child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: NoteExportStrings.loadError,
        text: '',
        actions: [PillButton(label: NoteExportStrings.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(noteViewDocProvider(widget.noteId)))],
      ),
      data: (doc) {
        final f = _file;
        if (f != null) {
          final preview = utf8.decode(f.bytes);
          return ListView(padding: const EdgeInsets.all(AppTokens.s4), children: [
            Center(child: Container(key: const Key('ex-ok'), width: AppTokens.s10 * 2, height: AppTokens.s10 * 2, decoration: BoxDecoration(color: t.success, shape: BoxShape.circle), child: Center(child: AppIcon('check', size: AppTokens.s8, color: t.onColor)))),
            const SizedBox(height: AppTokens.s4),
            Text(NoteExportStrings.done, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s1),
            Text(NoteExportStrings.fileInfo(f.fileName, f.size), key: const Key('ex-file'), textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
            const SizedBox(height: AppTokens.s4),
            Text(NoteExportStrings.previewTitle, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.s1),
            Container(
              key: const Key('ex-preview'),
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Text(preview, maxLines: 8, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tSm, h: 1.5).copyWith(fontFamily: AppTokens.fontMono, fontFamilyFallback: AppTokens.fontMonoFallback)),
            ),
            const SizedBox(height: AppTokens.s4),
            if (sink == null) const NoteBox(key: Key('ex-share-unavailable'), icon: 'info', text: NoteExportStrings.shareUnavailable) else PillButton(key: const Key('ex-share'), label: NoteExportStrings.share, leading: 'share', onTap: _share),
            const SizedBox(height: AppTokens.s2),
            PillButton(key: const Key('ex-again'), label: NoteExportStrings.again, kind: BtnKind.text, onTap: () => setState(() => _file = null)),
          ]);
        }
        return ListView(padding: const EdgeInsets.all(AppTokens.s4), children: [
          Text(doc.title.trim().isEmpty ? NoteExportStrings.untitled : doc.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
          const SizedBox(height: AppTokens.s4),
          Text(NoteExportStrings.format, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            segment(NoteExportFormat.markdown, NoteExportStrings.markdown),
            segment(NoteExportFormat.text, NoteExportStrings.text),
            segment(NoteExportFormat.pdf, NoteExportStrings.pdf, enabled: false),
          ]),
          const SizedBox(height: AppTokens.s2),
          Text(NoteExportStrings.pdfUnavailable, key: const Key('ex-pdf-note'), style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s4),
          Text(NoteExportStrings.notIncluded, style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s2),
          Text(NoteExportStrings.offlineOk, style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s5),
          PillButton(key: const Key('ex-create'), label: _busy ? NoteExportStrings.creating : NoteExportStrings.create, leading: 'download', onTap: _busy ? null : () => _create(doc, tags)),
        ]);
      },
    );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: NoteExportStrings.title, backLabel: NoteExportStrings.back, onBack: _back),
          Expanded(child: body),
        ]),
      ),
    );
  }
}
