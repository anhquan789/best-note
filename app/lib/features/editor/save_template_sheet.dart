import '../../core/widgets/busy_lock.dart';
import '../../core/widgets/route_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/app_snack_bar.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/errors/err_code.dart';
import '../../data/models/note_template.dart';
import '../../data/providers/editor_providers.dart';
import '../../data/providers/templates_providers.dart';
import '../../data/repositories/templates_repository.dart';
import '../../l10n/error_l10n.dart';
import '../../l10n/l10n.dart';

/// "Lưu thành mẫu" cho ghi chú đang mở (Q270). Lưu xong báo một câu kèm lối sang màn Mẫu.
Future<void> showSaveTemplateSheet(BuildContext context, {required String noteId}) async {
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.maybeOf(context);
  final l10n = context.l10n;
  final saved = await showEventSheet<bool>(context, (_) => _SaveTemplateBody(noteId: noteId));
  if (saved != true) return;
  showAppSnackBar(messenger..hideCurrentSnackBar(), l10n.tplSavedFromNote, action: router == null ? null : SnackBarAction(label: l10n.tplSavedView, onPressed: () => router.push('/notes/templates')));
}

class _SaveTemplateBody extends ConsumerStatefulWidget {
  const _SaveTemplateBody({required this.noteId});
  final String noteId;

  @override
  ConsumerState<_SaveTemplateBody> createState() => _SaveTemplateBodyState();
}

class _SaveTemplateBodyState extends ConsumerState<_SaveTemplateBody> with CloseWhenShown {
  final _name = TextEditingController();
  String? _error;
  var _busy = false;

  EditorArgs get _args => EditorArgs(noteId: widget.noteId);

  @override
  void initState() {
    super.initState();
    _name.text = ref.read(editorProvider(_args)).asData?.value.doc.title.trim() ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final doc = ref.read(editorProvider(_args)).asData?.value.doc;
    if (doc == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    void failed(String message) {
      if (mounted && !isClosed(context)) return _fail(message);
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }

    final container = ProviderScope.containerOf(context, listen: false);
    final hold = container.listen(templatesProvider, (_, _) {}); // đóng bảng giữa chừng vẫn lưu xong
    try {
      await container.read(templatesProvider.future); // để kiểm trùng tên với danh sách đã tải
      await container.read(templatesProvider.notifier).create(_name.text, templateBlocksOf(doc));
      closeWhenShown(true);
    } on TemplateException catch (e) {
      failed(l10n.errMsg(e.message));
    } catch (e) {
      failed(l10n.errMsg(failCode(e, ErrCode.actionFailed).msg));
    } finally {
      hold.close();
    }
  }

  void _fail(String message) {
    setState(() {
      _error = message;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    ref.watch(templatesProvider); // giữ danh sách sống trong lúc bảng mở
    ref.watch(editorProvider(_args));
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + MediaQuery.viewInsetsOf(context).bottom),
        child: BusyLock(busy: _busy, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, child: Text(context.l10n.tplSaveTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s3),
          if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: const Key('tpl-error'), tone: NoteTone.danger, icon: 'alert', text: _error!)),
          Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touch),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line, width: AppTokens.stroke)),
            child: TextField(readOnly: _busy, 
              key: const Key('tpl-name'),
              controller: _name,
              onSubmitted: (_) => _save(),
              style: ts(t.ink, AppTokens.tBody),
              decoration: InputDecoration.collapsed(hintText: context.l10n.tplSaveName, hintStyle: ts(t.ink3, AppTokens.tBody)),
            ),
          ),
          const SizedBox(height: AppTokens.s3),
          Text(context.l10n.tplSaveDropped, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
          const SizedBox(height: AppTokens.s3),
          PillButton(key: const Key('tpl-save'), label: context.l10n.tplSaveAction, leading: 'star', onTap: _busy ? null : _save),
        ])),
      ),
    );
  }
}
