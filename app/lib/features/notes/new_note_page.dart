import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/workspace_switcher_sheet.dart';
import '../../data/models/folder.dart';
import '../../data/models/note_template.dart';
import '../../data/providers/analytics_providers.dart';
import '../../data/providers/workspace_admin_providers.dart' show currentWorkspaceProvider;
import '../../data/providers/folders_providers.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/providers/templates_providers.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-NOTE-NEW — chọn nơi lưu và cách bắt đầu: ghi chú trống, checklist, ghi chú nhanh hoặc từ mẫu.
/// Trạng thái: default, không có quyền (chỉ xem), ngoại tuyến (lưu trên máy), mẫu đang tải / lỗi / rỗng.
class NewNotePage extends ConsumerStatefulWidget {
  const NewNotePage({super.key});

  @override
  ConsumerState<NewNotePage> createState() => _NewNotePageState();
}

class _NewNotePageState extends ConsumerState<NewNotePage> {
  /// Thư mục người dùng tự chọn trên màn này; null = dùng thư mục mặc định trong Cài đặt › Ghi chú.
  String? _picked;

  void _close() => context.canPop() ? context.pop() : context.go('/notes');

  /// Thư mục đang chọn: lựa chọn của người dùng, hoặc mặc định của cài đặt (đã bị xóa thì coi như không có).
  String _folder(List<Folder> folders) {
    final picked = _picked;
    if (picked != null) return picked;
    final def = ref.read(notesPrefsProvider).folderId;
    return folders.any((f) => f.id == def) ? def : '';
  }

  void _start({required String kind, String? template, required String folder}) {
    // Đo lường: chỉ mã nguồn cố định (blank/checklist/template), không có nội dung.
    ref.read(analyticsSinkProvider).log('note_created', {'source': kind});
    final q = {'start': kind, if (folder.isNotEmpty) 'folder': folder, 'tpl': ?template};
    context.pushReplacement(Uri(path: '/notes/editor', queryParameters: q).toString());
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final folders = ref.watch(foldersProvider).asData?.value ?? const <Folder>[];
    ref.watch(notesPrefsProvider); // đổi thư mục mặc định ở Cài đặt thì màn này cập nhật
    final folder = _folder(folders);
    final templates = ref.watch(templatesProvider);
    final palette = t.eventColors;

    Widget header() => Padding(
          padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s4, AppTokens.s1),
          child: Row(children: [
            Semantics(
              button: true,
              label: context.l10n.quickClose,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _close,
                child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('x', color: t.ink))),
              ),
            ),
            Expanded(child: Text(context.l10n.newNoteTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
          ]),
        );

    Widget body;
    if (!canEdit) {
      body = StateBlock(
        art: const ToneArt(icon: 'lock', tone: NoteTone.neutral),
        title: context.l10n.newNoteViewOnlyTitle,
        text: context.l10n.newNoteViewOnlyText(ref.watch(currentWorkspaceProvider)?.name ?? context.l10n.wsDefaultName),
        actions: [
          PillButton(label: context.l10n.notesSwitchWorkspace, kind: BtnKind.tonal, leading: 'users', expand: false, onTap: () => showWorkspaceSwitcher(context)),
          PillButton(label: context.l10n.quickBackToList, kind: BtnKind.text, expand: false, onTap: _close),
        ],
      );
    } else {
      body = Padding(
        padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Label(context.l10n.newNoteSaveIn),
          Wrap(spacing: 8, runSpacing: 0, children: [
            _Pick(label: context.l10n.noteActNoFolder, icon: 'notes', selected: folder.isEmpty, onTap: () => setState(() => _picked = '')),
            for (final f in folders) _Pick(label: f.name, icon: 'folder', iconColor: palette[f.colorIndex % palette.length], selected: folder == f.id, onTap: () => setState(() => _picked = f.id)),
          ]),
          _Label(context.l10n.newNoteStartFrom),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _StartCard(title: context.l10n.newNoteBlank, sub: context.l10n.newNoteBlankSub, icon: 'note', onTap: () => _start(kind: 'blank', folder: folder))),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: _StartCard(title: context.l10n.newNoteChecklist, sub: context.l10n.newNoteChecklistSub, icon: 'checklist', onTap: () => _start(kind: 'checklist', folder: folder))),
          ]),
          const SizedBox(height: AppTokens.s3),
          _WideCard(
            title: context.l10n.quickTitle,
            sub: context.l10n.newNoteQuickSub,
            icon: 'sparkle',
            onTap: () => context.push('/notes/quick'),
          ),
          const SizedBox(height: AppTokens.s5),
          Row(children: [
            Expanded(child: _Label(context.l10n.newNoteFromTemplate, top: 0)),
            Container(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf), decoration: BoxDecoration(color: t.infoSoft, borderRadius: BorderRadius.circular(AppTokens.rPill)), child: Text(context.l10n.newNoteTemplateBadge, style: ts(t.info, AppTokens.tXs, w: FontWeight.w700))),
          ]),
          const SizedBox(height: AppTokens.s2),
          templates.when(
            skipLoadingOnRefresh: false,
            loading: () => Semantics(label: context.l10n.newNoteTemplatesLoading, child: Wrap(spacing: 8, runSpacing: 8, children: [for (var i = 0; i < 4; i++) Container(width: AppTokens.d110, height: AppTokens.touch, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.rPill)))])),
            error: (e, _) => Row(children: [
              Expanded(child: Text(context.l10n.newNoteTemplatesError, style: ts(t.ink3, AppTokens.tSm))),
              PillButton(label: context.l10n.noteViewsRetry, kind: BtnKind.text, expand: false, small: true, height: AppTokens.touch, onTap: () => ref.invalidate(templatesProvider)),
            ]),
            data: (list) => Wrap(spacing: 8, runSpacing: 8, children: [
              for (final tp in list.where((x) => !x.custom).take(4)) _TplChip(template: tp, color: palette[tp.colorIndex % palette.length], onTap: () => _start(kind: 'template', template: tp.id, folder: folder)),
              _TplChip(label: context.l10n.newNoteSeeAll, icon: 'template', onTap: () => context.push('/notes/templates')),
            ]),
          ),
          const SizedBox(height: AppTokens.s5),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppIcon.sm('info', color: t.ink3),
            const SizedBox(width: AppTokens.s2),
            Expanded(child: Text(context.l10n.newNoteExitHint, style: ts(t.ink3, AppTokens.tXs, h: 1.5))),
          ]),
        ]),
      );
    }

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          header(),
          if (offline)
            Container(
              margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, 0),
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AppIcon.sm('cloud_off', color: t.warn),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: Text(offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.newNoteOffline), style: ts(t.warn, AppTokens.tSm, w: FontWeight.w600, h: 1.4))),
              ]),
            ),
          Expanded(child: SingleChildScrollView(child: body)),
        ]),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.top = 16});
  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(padding: EdgeInsets.only(top: top, bottom: AppTokens.s2), child: Text(text.toUpperCase(), style: ts(context.tokens.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .7)));
}

class _Pick extends StatelessWidget {
  const _Pick({required this.label, required this.icon, required this.selected, required this.onTap, this.iconColor});
  final String label, icon;
  final Color? iconColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          child: Center(
            widthFactor: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14, vertical: AppTokens.s2),
              decoration: BoxDecoration(color: selected ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: selected ? Border.all(color: t.primary, width: 1.5) : null),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AppIcon.sm(icon, color: selected ? t.primary : (iconColor ?? t.ink2)),
                const SizedBox(width: AppTokens.s1h),
                Flexible(child: Text(label, style: ts(selected ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w600))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard({required this.title, required this.sub, required this.icon, required this.onTap});
  final String title, sub, icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 140),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line), boxShadow: t.elev1),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: AppTokens.s10, height: AppTokens.s10, alignment: Alignment.center, decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: AppIcon(icon, color: t.primary)),
            const SizedBox(height: AppTokens.s3),
            Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.sHalf),
            Text(sub, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          ]),
        ),
      ),
    );
  }
}

class _WideCard extends StatelessWidget {
  const _WideCard({required this.title, required this.sub, required this.icon, required this.onTap});
  final String title, sub, icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: title,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line), boxShadow: t.elev1),
          child: Row(children: [
            Container(width: AppTokens.s10, height: AppTokens.s10, alignment: Alignment.center, decoration: BoxDecoration(color: t.accentSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: AppIcon(icon, color: t.warn)),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)), Text(sub, style: ts(t.ink3, AppTokens.tXs))])),
            AppIcon('chevron_r', color: t.ink3),
          ]),
        ),
      ),
    );
  }
}

class _TplChip extends StatelessWidget {
  const _TplChip({this.template, this.color, this.label, this.icon, required this.onTap});
  final NoteTemplate? template;
  final Color? color;
  final String? label, icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = template?.name ?? label ?? '';
    return Semantics(
      button: true,
      label: text,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          child: Center(
            widthFactor: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
              decoration: BoxDecoration(color: template == null ? t.primarySoft : t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill), border: Border.all(color: template == null ? t.primary : t.line)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (template != null)
                  Container(width: AppTokens.s6, height: AppTokens.s6, alignment: Alignment.center, decoration: BoxDecoration(color: color, shape: BoxShape.circle), child: AppIcon.sm(template!.icon, color: t.onColor))
                else
                  AppIcon.sm(icon ?? 'template', color: t.primary),
                const SizedBox(width: AppTokens.s2),
                Flexible(child: Text(text, style: ts(template == null ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w600))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
