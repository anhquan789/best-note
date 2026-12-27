import '../../core/widgets/busy_lock.dart';
import '../../core/widgets/route_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/providers/versions_providers.dart';
import '../../data/repositories/versions_repository.dart';
import '../../data/versions/version_history.dart';
import 'note_versions_strings.dart';

/// SCR-VER-NAME (Gói WP-06, lát 2) — đặt/sửa/xóa tên một phiên bản. Chỉ người chỉnh sửa trở lên đặt được (Security Rules thực thi thật); người khác chỉ thấy tên.
/// Đặt tên cần mạng, không đổi nội dung phiên bản.
Future<void> showVersionNameSheet(BuildContext context, {required String noteId, required DocVersion version}) => showEventSheet<void>(context, (_) => _NameSheet(noteId: noteId, version: version));

class _NameSheet extends ConsumerStatefulWidget {
  const _NameSheet({required this.noteId, required this.version});
  final String noteId;
  final DocVersion version;

  @override
  ConsumerState<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends ConsumerState<_NameSheet> with CloseWhenShown {
  late final TextEditingController _c = TextEditingController(text: widget.version.name ?? '');
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _save(String? name) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final strings = context.edVer;
    String reason(VersionError e) => switch (e) {
          VersionError.needsNetwork => strings.nameNeedsNetwork,
          VersionError.forbidden => strings.nameForbidden,
          _ => strings.nameFailed,
        };
    try {
      await ref.read(versionRenameProvider)(widget.noteId, widget.version.id, name);
      closeWhenShown();
    } on VersionException catch (e) {
      if (!mounted || isClosed(context)) {
        messenger.showSnackBar(SnackBar(content: Text(reason(e.error))));
      } else {
        setState(() {
          _busy = false;
          _error = reason(e.error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final had = widget.version.name != null;
    final len = _c.text.runes.length;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s4, AppTokens.s4, AppTokens.s4 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: BusyLock(busy: _busy, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(header: true, child: Text(!canEdit ? context.edVer.nameTitleView : (had ? context.edVer.nameTitleEdit : context.edVer.nameTitleNew), style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800))),
            const SizedBox(height: AppTokens.s3),
            if (!canEdit) ...[
              Row(children: [AppIcon.sm('star', color: t.warn), const SizedBox(width: AppTokens.s2), Expanded(child: Text(widget.version.name ?? context.edVer.notNamed, key: const Key('vname-current'), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)))]),
              const SizedBox(height: AppTokens.s3),
              NoteBox(key: Key('vname-viewer-note'), icon: 'lock', text: context.edVer.nameViewerNote),
              const SizedBox(height: AppTokens.s3),
              KeyedSubtree(key: const Key('vname-close'), child: PillButton(label: context.edVer.back, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop())),
            ] else ...[
              SheetField(fieldKey: const Key('vname-field'), readOnly: _busy, controller: _c, hint: context.edVer.nameHint, icon: 'star', label: context.edVer.nameHint, enabled: !_busy, onChanged: (_) => setState(() {})),
              Padding(
                padding: const EdgeInsets.only(top: AppTokens.s1),
                child: Align(alignment: Alignment.centerRight, child: Text(context.edVer.counter(len > versionNameMax ? versionNameMax : len), key: const Key('vname-counter'), style: ts(t.ink3, AppTokens.tXs))),
              ),
              const SizedBox(height: AppTokens.s2),
              Text(context.edVer.nameSuggest, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
              const SizedBox(height: AppTokens.s1),
              Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
                for (var i = 0; i < context.edVer.nameSuggestions.length; i++)
                  Semantics(
                    button: true,
                    label: context.edVer.nameSuggestions[i],
                    excludeSemantics: true, enabled: !_busy, onTap: _busy ? null : () => setState(() => _c.text = context.edVer.nameSuggestions[i]),
                    child: GestureDetector(
                      key: Key('vname-suggest-$i'),
                      behavior: HitTestBehavior.opaque,
                      onTap: _busy ? null : () => setState(() => _c.text = context.edVer.nameSuggestions[i]),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
                        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                        child: Center(widthFactor: 1, child: Text(context.edVer.nameSuggestions[i], style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600))),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: AppTokens.s3),
              Text(context.edVer.nameHelp, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
              if (_error != null) ...[const SizedBox(height: AppTokens.s3), NoteBox(key: const Key('vname-error'), icon: 'alert', tone: NoteTone.warn, text: _error!)],
              const SizedBox(height: AppTokens.s3),
              KeyedSubtree(key: const Key('vname-save'), child: PillButton(label: _busy ? context.edVer.nameBusy : context.edVer.nameSave, leading: 'check', onTap: _busy ? null : () => _save(_c.text))),
              if (had) ...[const SizedBox(height: AppTokens.s2), KeyedSubtree(key: const Key('vname-remove'), child: PillButton(label: context.edVer.nameRemove, kind: BtnKind.dangerSoft, onTap: _busy ? null : () => _save(null)))],
            ],
          ])),
        ),
      ),
    );
  }
}
