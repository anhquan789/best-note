import '../../core/widgets/late_toast.dart';
import '../../core/widgets/busy_lock.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/app_snack_bar.dart';
import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/ids.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/providers/analytics_providers.dart';
import '../../data/providers/editor_providers.dart';
import 'quick_note_logic.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

const _draftKey = 'quick.draft';

/// SCR-NOTE-QUICK (Gói WP-01) — ghi nhanh một ý: nháp tự lưu 600 ms và giữ lại khi đóng, chèn nhanh, Lưu tạo ghi chú mới.
/// Trạng thái: default, no-permission (chỉ xem), đã lưu; ngoại tuyến có biểu ngữ.
/// TODO(SCR-WS-SWITCHER): chọn không gian khác ngay tại đây khi bị khóa.
class QuickNotePage extends ConsumerStatefulWidget {
  const QuickNotePage({super.key});

  @override
  ConsumerState<QuickNotePage> createState() => _QuickNotePageState();
}

class _QuickNotePageState extends ConsumerState<QuickNotePage> with WidgetsBindingObserver {
  late final TextEditingController _ctl;
  late final _prefs = ref.read(sharedPreferencesProvider); // giữ sẵn: lưu xong sau khi rời màn vẫn phải xóa được nháp
  late final _docs = ref.read(noteDocumentsRepositoryProvider); // nút "Hoàn tác" còn hiện sau khi rời màn
  late LateToast _late;
  Timer? _debounce;
  bool _saved = true, _done = false, _busy = false, _closing = false;
  String _first = '', _lastText = '', _lastId = '', _kept = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _kept = _prefs?.getString(_draftKey) ?? '';
    _ctl = TextEditingController(text: _kept);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _ctl.dispose();
    super.dispose();
  }

  /// Xuống nền: giữ nháp ngay, không đợi hẹn giờ (Q293). Chỉ khi còn hẹn giờ đang chờ, nên nháp đã bỏ (đã Lưu) không sống lại.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.detached || !(_debounce?.isActive ?? false)) return;
    _debounce!.cancel();
    _keep();
  }

  /// false = không ghi được nháp (chữ vẫn còn trên màn nhưng chưa an toàn).
  Future<bool> _store(String? v) async {
    try {
      final p = _prefs;
      if (p == null) return true;
      // Màn đã đóng: người dùng có thể đã mở lại và gõ nháp khác, chỉ đụng tới nháp do chính lần mở này để lại (Q338).
      if (!mounted && (p.getString(_draftKey) ?? '') != _kept) return true;
      _kept = v ?? '';
      return v == null || v.trim().isEmpty ? await p.remove(_draftKey) : await p.setString(_draftKey, v);
    } catch (_) {
      return false;
    }
  }

  /// Giữ nháp; chỉ báo "đã giữ" khi ghi được thật.
  Future<bool> _keep() async {
    final ok = await _store(_ctl.text);
    if (!mounted) return ok;
    if (ok) {
      setState(() => _saved = true);
    } else {
      _toast(context.l10n.quickSaveFailed);
    }
    return ok;
  }

  void _changed() {
    setState(() => _saved = false);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _keep);
  }

  void _setText(String v) {
    _ctl.value = TextEditingValue(text: v, selection: TextSelection.collapsed(offset: v.length));
    _changed();
  }

  void _toast(String m, {SnackBarAction? action}) => showAppSnackBar(ScaffoldMessenger.of(context)..hideCurrentSnackBar(), m, action: action);

  void _leave() {
    final r = GoRouter.maybeOf(context);
    if (r == null) {
      Navigator.of(context).maybePop();
    } else {
      r.canPop() ? r.pop() : r.go('/notes');
    }
  }

  Future<void> _close() async {
    _debounce?.cancel();
    if (_done) return _leave(); // đã thành ghi chú: giữ nháp nữa là lần sau hiện lại chữ cũ
    if (_closing) return; // bấm đúp trong lúc đang ghi nháp: chỉ rời màn một lần
    _closing = true;
    // Không giữ được nháp thì ở lại: rời màn là mất chữ đang gõ.
    final kept = await _keep();
    _closing = false;
    if (!kept || !mounted) return;
    _toast(context.l10n.quickCloseKept);
    _leave();
  }

  Future<void> _save() async {
    final text = _ctl.text;
    if (text.trim().isEmpty || _busy) return;
    final gone = _late = LateToast(context);
    final analytics = ref.read(analyticsSinkProvider);
    setState(() => _busy = true);
    try {
      final doc = await _docs.create(quickDocument(text, newUuid));
      analytics.log('note_created', {'source': 'quick'});
      _debounce?.cancel();
      await _store(null);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _done = true;
        _first = quickTitle(text);
        _lastText = text;
        _lastId = doc.id;
      });
      _toast(context.l10n.quickDoneToast, action: SnackBarAction(label: context.l10n.noteActUndo, onPressed: _undoSave));
    } catch (_) {
      if (!mounted) return gone.show(gone.l10n.quickSaveFailed);
      setState(() => _busy = false);
      _toast(context.l10n.quickSaveFailed);
    }
  }

  Future<void> _undoSave() async {
    try {
      await _docs.discard(_lastId);
    } catch (_) {
      _late.show(_late.l10n.quickSaveFailed);
      return;
    }
    if (!mounted) {
      await _store(_lastText); // đã rời màn: chữ quay lại nháp để lần mở sau thấy
      return;
    }
    setState(() => _done = false);
    _setText(_lastText);
  }

  void _clear() {
    final old = _ctl.text;
    _setText('');
    _toast(context.l10n.quickCleared, action: SnackBarAction(label: context.l10n.noteActUndo, onPressed: () => mounted ? _setText(old) : _store(old))); // đã rời màn: chữ quay lại nháp
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(children: [
          _Bar(onClose: _close, onExpand: canEdit && !_done ? () {
            _debounce?.cancel();
            _store(_ctl.text);
            GoRouter.maybeOf(context)?.push('/notes/editor');
          } : null),
          if (offline) _OfflineBanner(),
          Expanded(
            child: !canEdit
                ? StateBlock(
                    art: const ToneArt(icon: 'lock', tone: NoteTone.neutral),
                    title: context.l10n.quickBlockedTitle,
                    text: context.l10n.quickBlockedText,
                    actions: [PillButton(label: context.l10n.quickBackToList, kind: BtnKind.tonal, expand: false, onTap: _leave)],
                  )
                : _done
                    ? _Done(
                        first: _first,
                        offline: offline,
                        onAgain: () {
                          setState(() => _done = false);
                          _setText('');
                        },
                        onOpen: () => GoRouter.maybeOf(context)?.push('/notes/edit/$_lastId'),
                        onFinish: _leave,
                      )
                    : _Editor(controller: _ctl, saved: _saved, busy: _busy, onChanged: _changed, onInsert: (k) => _setText(quickInsert(_ctl.text, k, DateTime.now(), lang: context.l10n.localeName)), onClear: _clear, onSave: _save),
          ),
        ]),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.onClose, required this.onExpand});
  final VoidCallback onClose;
  final VoidCallback? onExpand;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
      child: Row(children: [
        Semantics(
          button: true,
          label: context.l10n.quickClose,
          excludeSemantics: true, onTap: onClose,
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onClose, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('x', color: t.ink)))),
        ),
        Expanded(child: Semantics(header: true, child: Text(context.l10n.quickTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800)))),
        if (onExpand != null)
          Semantics(
            button: true,
            label: context.l10n.quickExpand,
            excludeSemantics: true, onTap: onExpand,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onExpand,
              child: ConstrainedBox(constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.touch), child: Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2), child: Text(context.l10n.quickExpand, style: ts(t.primary, AppTokens.tBody, w: FontWeight.w700))))),
            ),
          ),
      ]),
    );
  }
}

class _OfflineBanner extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s2),
      padding: const EdgeInsets.all(AppTokens.s3),
      decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(children: [
        AppIcon.sm('cloud_off', color: t.warn),
        const SizedBox(width: AppTokens.s2),
        Expanded(child: Text(offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.quickOffline), style: ts(t.warn, AppTokens.tSm, w: FontWeight.w600, h: 1.4))),
      ]),
    );
  }
}

class _Editor extends StatelessWidget {
  const _Editor({required this.controller, required this.saved, required this.busy, required this.onChanged, required this.onInsert, required this.onClear, required this.onSave});
  final TextEditingController controller;
  final bool saved, busy;
  final VoidCallback onChanged, onClear, onSave;
  final ValueChanged<QuickToken> onInsert;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final text = controller.text;
        final s = quickStats(text);
        final canSave = text.trim().isNotEmpty && !busy;
        return CustomScrollView(slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
              child: BusyLock(busy: busy, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.s3),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
                      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill), border: Border.all(color: t.line)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('folder', color: t.ink2), const SizedBox(width: AppTokens.s2), Text(context.l10n.quickFolderChip, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600))]),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 180),
                    padding: const EdgeInsets.all(AppTokens.s4),
                    decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rXl), border: Border.all(color: t.line), boxShadow: t.elev1),
                    child: Column(children: [
                      Expanded(
                        child: Semantics(
                          label: context.l10n.quickField,
                          textField: true,
                          child: TextField(readOnly: busy, 
                            key: const Key('quick-text'),
                            controller: controller,
                            autofocus: true,
                            expands: true,
                            maxLines: null,
                            minLines: null,
                            textAlignVertical: TextAlignVertical.top,
                            keyboardType: TextInputType.multiline,
                            cursorColor: t.primary,
                            style: ts(t.ink, AppTokens.tLg, h: 1.5),
                            decoration: InputDecoration.collapsed(hintText: context.l10n.quickHint, hintStyle: ts(t.ink3, AppTokens.tLg, h: 1.5)),
                            onChanged: (_) => onChanged(),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTokens.s2),
                      Row(children: [
                        Expanded(child: Text(context.l10n.quickStats(s.chars, s.words), style: ts(t.ink3, AppTokens.tXs))),
                        Container(width: AppTokens.s2, height: AppTokens.s2, decoration: BoxDecoration(color: saved ? t.success : t.info, shape: BoxShape.circle)),
                        const SizedBox(width: AppTokens.s2),
                        Text(saved ? context.l10n.quickSaved : context.l10n.quickSaving, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
                      ]),
                    ]),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(vertical: AppTokens.s3),
                  child: Row(children: [
                    _Chip(label: context.l10n.quickTask, onTap: () => onInsert(QuickToken.task)),
                    const SizedBox(width: AppTokens.s2),
                    _Chip(label: context.l10n.quickTime, icon: 'clock', onTap: () => onInsert(QuickToken.time)),
                    const SizedBox(width: AppTokens.s2),
                    _Chip(label: context.l10n.quickDate, icon: 'calendar', onTap: () => onInsert(QuickToken.date)),
                    const SizedBox(width: AppTokens.s2),
                    _Chip(label: context.l10n.quickBullet, onTap: () => onInsert(QuickToken.bullet)),
                  ]),
                ),
                Row(children: [
                  Semantics(
                    button: true,
                    label: context.l10n.quickClear,
                    excludeSemantics: true, onTap: text.isEmpty ? null : onClear,
                    enabled: text.isNotEmpty,
                    child: PillButton(label: '', kind: BtnKind.outline, leading: 'trash', expand: false, onTap: text.isEmpty ? null : onClear),
                  ),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(child: KeyedSubtree(key: const Key('quick-save'), child: PillButton(label: context.l10n.quickSave, leading: 'check', height: 56, onTap: canSave ? onSave : null))),
                ]),
              ])),
            ),
          ),
        ]);
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap, this.icon});
  final String label;
  final String? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill), border: Border.all(color: t.line)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[AppIcon.sm(icon!, color: t.ink2), const SizedBox(width: AppTokens.s2)],
          Text(label, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _Done extends ConsumerWidget {
  const _Done({required this.first, required this.offline, required this.onAgain, required this.onOpen, required this.onFinish});
  final String first;
  final bool offline;
  final VoidCallback onAgain, onOpen, onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.s4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: AppTokens.d96, height: AppTokens.d96, decoration: BoxDecoration(color: t.successSoft, shape: BoxShape.circle), child: Center(child: AppIcon('check', size: 48, color: t.success))),
          const SizedBox(height: AppTokens.s3),
          Semantics(header: true, child: Text(context.l10n.quickDoneTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800))),
          const SizedBox(height: AppTokens.s2),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text('${context.l10n.quickSavedIn(first)}${offline ? ' ${offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.quickSyncLater, saved: true)}' : ''}', textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          ),
          const SizedBox(height: AppTokens.s4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              PillButton(label: context.l10n.quickAgain, leading: 'plus', onTap: onAgain),
              const SizedBox(height: AppTokens.s3),
              PillButton(label: context.l10n.quickOpenNote, kind: BtnKind.tonal, leading: 'edit', onTap: onOpen),
              const SizedBox(height: AppTokens.s3),
              PillButton(label: context.l10n.quickFinish, kind: BtnKind.text, onTap: onFinish),
            ]),
          ),
        ]),
      ),
    );
  }
}
