import 'busy_lock.dart';
import 'route_guard.dart';
import 'sheet_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers/share_link_providers.dart' show inviteUsesCodeProvider;
import '../../data/workspace/cloud_invites.dart' show inviteCodeFrom;

import '../../l10n/role_l10n.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/providers/workspace_admin_providers.dart';
import '../../data/repositories/workspace_admin_repository.dart';
import '../../data/workspace/workspace_policy.dart';
import '../../l10n/l10n.dart';
import '../../l10n/admin_l10n.dart';

/// SCR-WS-SWITCHER — bảng chuyển nhanh không gian làm việc. Chuyển được cả khi ngoại tuyến (chỉ mở mục đã tải trước).
Future<void> showWorkspaceSwitcher(BuildContext context) => showEventSheet<void>(context, (_) => const WorkspaceSwitcherBody());

class WorkspaceSwitcherBody extends ConsumerWidget {
  const WorkspaceSwitcherBody({super.key});

  Future<void> _go(BuildContext context, WidgetRef ref, WorkspaceSummary w) async {
    final nav = Navigator.of(context), messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n; // lấy trước await: không dùng BuildContext sau khoảng trống bất đồng bộ
    try {
      await ref.read(workspacesProvider.notifier).switchTo(w.id);
      if (context.mounted && isOnTop(context)) nav.pop(); // người dùng đã tự đóng bảng thì không đóng nhầm màn phía dưới
    } on WorkspaceAdminException catch (e) {
      final text = l10n.wsAdminErrorText(e.error);
      if (context.mounted) return showSheetMessage(context, text);
      messenger // bảng đã đóng: báo ở trang phía dưới
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _paste(BuildContext context) async {
    final router = GoRouter.of(context);
    final nav = Navigator.of(context);
    final code = await showEventSheet<String>(context, (_) => const _PasteCodeSheet());
    if (code == null || code.isEmpty) return;
    if (nav.canPop()) nav.pop();
    router.push('/join/${Uri.encodeComponent(code)}');
  }

  /// Đóng bảng chuyển khi đã tạo xong (không gian mới đã được mở).
  Future<void> _create(BuildContext context) async {
    final nav = Navigator.of(context);
    final created = await showEventSheet<bool>(context, (_) => const _CreateSharedSheet());
    if (created == true && nav.canPop()) nav.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final currentId = ref.watch(currentWorkspaceIdProvider);
    final all = ref.watch(workspacesProvider);
    final canPaste = ref.watch(inviteUsesCodeProvider);
    final canCreate = ref.read(workspacesProvider.notifier).canCreate;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, child: Text(context.l10n.wsAdminSwitcherTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s3),
          if (offline) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.wsAdminSwitcherOffline)),
          if (all.hasError && !all.hasValue)
            NoteBox(tone: NoteTone.warn, icon: 'alert', text: all.error is WorkspaceAdminException ? context.l10n.wsAdminErrorText((all.error! as WorkspaceAdminException).error) : context.l10n.wsAdminLoadErrorTitle)
          else if (all.isLoading && !all.hasValue)
            const Padding(padding: EdgeInsets.all(AppTokens.s5), child: Center(child: CircularProgressIndicator()))
          else ...[
            for (final w in removedFrom(all.requireValue))
              Padding(padding: const EdgeInsets.only(bottom: AppTokens.s2), child: NoteBox(key: Key('removed-${w.id}'), tone: NoteTone.warn, icon: 'alert', text: context.l10n.wsAdminRemovedFrom(w.name))),
            for (final w in switchable(all.requireValue)) _WsRow(w: w, current: w.id == currentId, onTap: () => w.id == currentId ? Navigator.of(context).pop() : _go(context, ref, w)),
            if (switcherState(all.requireValue) == SwitcherState.single)
              Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s2), child: Text(context.l10n.wsAdminSingle, key: const Key('switcher-single'), style: ts(t.ink2, AppTokens.tSm, h: 1.45))),
          ],
          // Dán mã mời cần máy chủ thật; tạo không gian chung cần cổng tạo. Chưa có thì ẩn.
          if (canPaste || canCreate) ...[
            const SizedBox(height: AppTokens.s2),
            Row(children: [
              if (canPaste)
                Expanded(
                  child: PillButton(
                    key: const Key('switcher-invite'),
                    label: context.l10n.wsAdminHaveInvite,
                    kind: BtnKind.tonal,
                    leading: 'link',
                    onTap: () => _paste(context),
                  ),
                ),
              if (canPaste && canCreate) const SizedBox(width: AppTokens.s2),
              if (canCreate)
                Expanded(
                  child: PillButton(
                    key: const Key('switcher-create'),
                    label: context.l10n.wsAdminCreate,
                    leading: 'plus',
                    onTap: () => _create(context),
                  ),
                ),
            ]),
          ],
        ]),
      ),
    );
  }
}

/// Dán mã mời (chưa có tên miền để mở bằng liên kết).
class _PasteCodeSheet extends StatefulWidget {
  const _PasteCodeSheet();

  @override
  State<_PasteCodeSheet> createState() => _PasteCodeSheetState();
}

class _PasteCodeSheetState extends State<_PasteCodeSheet> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _open() {
    final code = inviteCodeFrom(_code.text);
    if (code.isNotEmpty) Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, child: Text(context.l10n.wsfPasteTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s3),
          Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touch),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line, width: AppTokens.stroke)),
            child: TextField(
              key: const Key('paste-code'),
              controller: _code,
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) => _open(),
              style: ts(t.ink, AppTokens.tBody),
              decoration: InputDecoration.collapsed(hintText: context.l10n.wsfPasteHint, hintStyle: ts(t.ink3, AppTokens.tBody)),
            ),
          ),
          const SizedBox(height: AppTokens.s3),
          PillButton(key: const Key('paste-open'), label: context.l10n.wsfPasteOpen, leading: 'link', onTap: _open),
        ]),
      ),
    );
  }
}

/// Đặt tên rồi tạo không gian chung. Lỗi (kể cả mất mạng) hiện ngay tại đây, hộp không đóng.
class _CreateSharedSheet extends ConsumerStatefulWidget {
  const _CreateSharedSheet();

  @override
  ConsumerState<_CreateSharedSheet> createState() => _CreateSharedSheetState();
}

class _CreateSharedSheetState extends ConsumerState<_CreateSharedSheet> with CloseWhenShown {
  final _name = TextEditingController();
  WorkspaceAdminError? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await ref.read(workspacesProvider.notifier).createShared(_name.text);
      closeWhenShown(true);
    } on WorkspaceAdminException catch (e) {
      if (!mounted || isClosed(context)) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.wsAdminErrorText(e.error))));
      } else {
        setState(() {
          _busy = false;
          _error = e.error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + MediaQuery.viewInsetsOf(context).bottom),
        child: BusyLock(busy: _busy, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, child: Text(context.l10n.wsAdminCreateTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s3),
          if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(tone: NoteTone.danger, icon: 'alert', text: context.l10n.wsAdminErrorText(_error!))),
          Semantics(
            label: context.l10n.wsAdminCreateName,
            textField: true,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line, width: AppTokens.stroke)),
              child: TextField(readOnly: _busy, 
                key: const Key('create-name'),
                controller: _name,
                autofocus: true,
                onSubmitted: (_) => _submit(),
                style: ts(t.ink, AppTokens.tBody),
                decoration: InputDecoration.collapsed(hintText: context.l10n.wsAdminCreateName, hintStyle: ts(t.ink3, AppTokens.tBody)),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.s3),
          PillButton(key: const Key('create-submit'), label: context.l10n.wsAdminCreate, leading: 'plus', onTap: _busy ? null : _submit),
        ])),
      ),
    );
  }
}

class _WsRow extends StatelessWidget {
  const _WsRow({required this.w, required this.current, required this.onTap});
  final WorkspaceSummary w;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return Semantics(
      button: true,
      selected: current,
      label: '${w.name}, ${context.l10n.roleName(w.role)}${w.unread > 0 ? ', ${context.l10n.wsAdminUnreadText(w.unread)}' : ''}${current ? ', ${context.l10n.wsAdminCurrent}' : ''}',
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        key: Key('ws-${w.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          alignment: Alignment.centerLeft,
          margin: const EdgeInsets.only(bottom: AppTokens.s2),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
          decoration: BoxDecoration(color: current ? t.primarySoft : t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: current ? t.primary : t.line, width: current ? AppTokens.strokeStrong : AppTokens.stroke)),
          child: Row(children: [
            Container(
              width: AppTokens.touchMin - AppTokens.s2,
              height: AppTokens.touchMin - AppTokens.s2,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: palette[w.colorIndex % palette.length], borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Text(w.initial, style: ts(t.onColor, AppTokens.tBody, w: FontWeight.w800, h: 1)),
            ),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(w.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
                Text(context.l10n.roleName(w.role), style: ts(t.ink3, AppTokens.tXs, h: 1.3)),
              ]),
            ),
            if (w.unread > 0 && !current)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
                decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                child: Text(context.l10n.wsAdminUnreadText(w.unread), style: ts(t.primaryInk, AppTokens.tXs, w: FontWeight.w700)),
              ),
            if (current) AppIcon('check', color: t.primary),
          ]),
        ),
      ),
    );
  }
}
