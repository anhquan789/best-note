import '../../l10n/note_text_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/models/tag.dart';
import '../../data/notes/note_views.dart';
import '../../data/providers/note_views_providers.dart';
import '../../data/providers/notes_providers.dart';
import '../../data/providers/tags_providers.dart';
import '../../l10n/l10n.dart';
import 'notes_l10n.dart';

/// SCR-NOTE-SMART (Gói WP-05) — thư mục thông minh: tự gom ghi chú theo điều kiện (thẻ, ghim, có việc, ngày sửa), chỉ để xem.
/// Tạo/xóa cần quyền sửa. Ghi chú khóa ẩn nội dung không khớp điều kiện suy từ nội dung. TODO(chờ chủ dự án): điều kiện "có đính kèm" khi danh sách có số đính kèm.
class SmartFoldersPage extends ConsumerWidget {
  const SmartFoldersPage({super.key});

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, SmartFolder f) async {
    final ok = await showEventSheet<bool>(context, (ctx) {
      final t = ctx.tokens;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(header: true, child: Text(context.l10n.noteViewsDeleteTitle(context.l10n.smartFolderName(f)), style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.noteViewsDeleteText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
            const SizedBox(height: AppTokens.s4),
            KeyedSubtree(key: const Key('smart-del-confirm'), child: PillButton(label: context.l10n.noteViewsDelete, kind: BtnKind.danger, onTap: () => Navigator.of(ctx).pop(true))),
            const SizedBox(height: AppTokens.s2),
            KeyedSubtree(key: const Key('smart-del-cancel'), child: PillButton(label: context.l10n.noteViewsCancel, kind: BtnKind.text, onTap: () => Navigator.of(ctx).pop(false))),
          ]),
        ),
      );
    });
    if (ok == true) ref.read(smartFoldersProvider.notifier).remove(f.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final folders = ref.watch(smartFoldersProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final tags = ref.watch(tagsProvider).asData?.value ?? const <Tag>[];
    String tagName(SmartRule r) => r is TagRule ? (tags.where((x) => x.id == r.tagId).firstOrNull?.name ?? '') : '';
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(
        title: context.l10n.noteViewsSmartTitle,
        backLabel: context.l10n.noteViewsBack,
        fallbackRoute: '/notes',
        children: [
          Text(context.l10n.noteViewsSmartLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s3),
          if (canEdit) KeyedSubtree(key: const Key('smart-new'), child: PillButton(label: context.l10n.noteViewsSmartNew, leading: 'plus', kind: BtnKind.tonal, onTap: () => showSmartFolderSheet(context))),
          const SizedBox(height: AppTokens.s3),
          if (folders.isEmpty)
            KeyedSubtree(key: Key('smart-empty'), child: StateBlock(art: ToneArt(icon: 'filter', tone: NoteTone.neutral), title: context.l10n.noteViewsSmartEmptyTitle, text: context.l10n.noteViewsSmartEmptyText))
          else
            Container(
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
              child: Column(children: [
                for (var i = 0; i < folders.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: t.line),
                  _FolderRow(folder: folders[i], summary: [for (final r in folders[i].rules) context.l10n.smartRuleLabel(r, tagName: tagName(r))].join(folders[i].matchAll ? ' + ' : ' / '), canEdit: canEdit, onDelete: () => _confirmDelete(context, ref, folders[i])),
                ],
              ]),
            ),
        ],
      ),
    );
  }
}

class _FolderRow extends ConsumerWidget {
  const _FolderRow({required this.folder, required this.summary, required this.canEdit, required this.onDelete});
  final SmartFolder folder;
  final String summary;
  final bool canEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final count = ref.watch(smartFolderNotesProvider(folder.id)).asData?.value.length;
    return Row(children: [
      Expanded(
        child: InkWell(
          key: Key('smart-row-${folder.id}'),
          onTap: () => context.push('/notes/smart/${folder.id}'),
          child: Container(
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
            child: Row(children: [
              Container(width: AppTokens.touch, height: AppTokens.touch, decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: Center(child: AppIcon(folder.icon, color: t.primary))),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.l10n.smartFolderName(folder), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
                  Text(summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
                ]),
              ),
              const SizedBox(width: AppTokens.s2),
              if (count != null) Text('$count', key: Key('smart-count-${folder.id}'), style: ts(t.ink2, AppTokens.tBody, w: FontWeight.w700)),
              AppIcon('chevron_r', color: t.ink3),
            ]),
          ),
        ),
      ),
      if (canEdit)
        Semantics(
          button: true,
          label: context.l10n.noteViewsDeleteLabel(context.l10n.smartFolderName(folder)),
          child: GestureDetector(
            key: Key('smart-del-${folder.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: onDelete,
            child: SizedBox(width: AppTokens.touch, height: AppTokens.touchLg, child: Center(child: AppIcon.sm('trash', color: t.ink3))),
          ),
        ),
    ]);
  }
}

Future<void> showSmartFolderSheet(BuildContext context) => showEventSheet<void>(context, (_) => const _SmartFolderSheet());

class _SmartFolderSheet extends ConsumerStatefulWidget {
  const _SmartFolderSheet();

  @override
  ConsumerState<_SmartFolderSheet> createState() => _SmartFolderSheetState();
}

class _SmartFolderSheetState extends ConsumerState<_SmartFolderSheet> {
  final _name = TextEditingController();
  List<SmartRule> _rules = const [];
  bool _all = true, _failed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _toggle(SmartRule r) => setState(() {
        _rules = toggleRule(_rules, r);
        _failed = false;
      });

  void _create() {
    try {
      final f = ref.read(smartFoldersProvider.notifier).add(name: _name.text, rules: _rules, matchAll: _all);
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(context.l10n.noteViewsCreated(f.name))));
    } on SmartFolderException {
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final notes = ref.watch(notesProvider).asData?.value.notes ?? const [];
    final tags = ref.watch(tagsProvider).asData?.value ?? const <Tag>[];
    final preview = SmartFolder(id: 'draft', name: '', rules: _rules, matchAll: _all);
    final hits = runSmartFolder(notes, preview, nowUtc: ref.read(clockProvider)().toUtc(), tz: ref.watch(viewerTzProvider));
    final choices = <(String, SmartRule, String)>[
      ('pinned', const PinnedRule(), context.l10n.smartRuleLabel(const PinnedRule())),
      ('checklist', const ChecklistRule(), context.l10n.smartRuleLabel(const ChecklistRule())),
      ('within7', const EditedWithinRule(7), context.l10n.smartRuleLabel(const EditedWithinRule(7))),
      ('within30', const EditedWithinRule(30), context.l10n.smartRuleLabel(const EditedWithinRule(30))),
      for (final tag in tags.take(8)) ('tag-${tag.id}', TagRule(tag.id), context.l10n.smartRuleLabel(TagRule(tag.id), tagName: tag.name)),
    ];
    Widget seg(String id, String label, bool on, VoidCallback tap) => Expanded(
          child: GestureDetector(
            key: Key('smart-mode-$id'),
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
              decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
              child: Text(label, textAlign: TextAlign.center, style: ts(on ? t.primary : t.ink2, AppTokens.tSm, w: FontWeight.w700, h: 1.25)),
            ),
          ),
        );
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s4, AppTokens.s5, MediaQuery.viewInsetsOf(context).bottom + AppTokens.s4),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(header: true, child: Text(context.l10n.noteViewsSheetTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800))),
            const SizedBox(height: AppTokens.s3),
            TextField(key: const Key('smart-name'), controller: _name, decoration: InputDecoration(labelText: context.l10n.noteViewsNameLabel, hintText: context.l10n.noteViewsNameHint)),
            const SizedBox(height: AppTokens.s4),
            Text(context.l10n.noteViewsGatherHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s2),
            Row(children: [seg('all', context.l10n.noteViewsModeAll, _all, () => setState(() => _all = true)), const SizedBox(width: AppTokens.s2), seg('any', context.l10n.noteViewsModeAny, !_all, () => setState(() => _all = false))]),
            const SizedBox(height: AppTokens.s4),
            Text(context.l10n.noteViewsRulesHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s2),
            Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
              for (final (id, rule, label) in choices) _RuleChip(keyName: 'smart-rule-$id', label: label, on: _rules.contains(rule), onTap: () => _toggle(rule)),
            ]),
            const SizedBox(height: AppTokens.s3),
            Semantics(liveRegion: true, child: Text(_rules.isEmpty ? context.l10n.noteViewsPickRule : context.l10n.noteViewsMatches(hits.length), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700))),
            for (final h in hits.take(3)) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(h.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tSm))),
            if (_failed) Padding(padding: EdgeInsets.only(top: AppTokens.s3), child: NoteBox(tone: NoteTone.danger, icon: 'alert', text: context.l10n.noteViewsCreateFailed)),
            const SizedBox(height: AppTokens.s4),
            KeyedSubtree(key: const Key('smart-create'), child: PillButton(label: context.l10n.noteViewsCreate, onTap: _rules.isEmpty ? null : _create)),
            const SizedBox(height: AppTokens.s2),
            PillButton(label: context.l10n.noteViewsCancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop()),
          ]),
        ),
      ),
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({required this.keyName, required this.label, required this.on, required this.onTap});
  final String keyName, label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: on,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        key: Key(keyName),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
          decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: on ? t.primary : t.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (on) ...[AppIcon.sm('check', color: t.primary), const SizedBox(width: AppTokens.s1)],
            Flexible(child: Text(label, style: ts(on ? t.primary : t.ink2, AppTokens.tSm, w: FontWeight.w700, h: 1.25))),
          ]),
        ),
      ),
    );
  }
}
