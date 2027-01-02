import '../../core/widgets/late_toast.dart';
import '../../core/widgets/busy_lock.dart';
import '../../core/widgets/min_height.dart';
import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../../l10n/app_localizations.dart';
import '../../core/router/guards.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/workspace_admin_providers.dart' show workspacesProvider;
import 'providers.dart';
import 'widgets.dart';
import '../../core/theme/app_motion.dart';
import '../../core/state/haptics.dart';
import '../../data/providers/entry_providers.dart';

/// SCR-WS-CREATE — tạo không gian làm việc: xem trước, tên, màu, biểu tượng; xong thì mời người đầu tiên.
/// Trạng thái: mặc định, lỗi tên (rỗng / quá 40 ký tự), `limit` (đủ số lượng của gói), ngoại tuyến, đang tạo, lỗi mạng, hoàn tất.
class CreatePage extends ConsumerStatefulWidget {
  const CreatePage({super.key, this.limit = false});

  /// Gói hiện tại đã đủ số không gian (prototype `?state=limit`).
  final bool limit;

  @override
  ConsumerState<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends ConsumerState<CreatePage> {
  static const maxName = 40;
  static const _icons = ['', 'users', 'notes', 'calendar', 'star', 'folder', 'globe', 'sparkle', 'flag'];
  AppLocalizations get l => context.l10n;
  List<String> get _colorNames => [l.wsfColorTeal, l.wsfColorBlue, l.wsfColorPurple, l.wsfColorPink, l.wsfColorOrange, l.wsfColorYellow, l.wsfColorGreen, l.wsfColorGray];
  List<String> get _iconNames => [l.wsfIconInitial, l.wsfIconGroup, l.wsfIconNotes, l.wsfIconCalendar, l.wsfIconStar, l.wsfIconFolder, l.wsfIconGlobe, l.wsfIconSparkle, l.wsfIconFlag];

  final _ctrl = TextEditingController();
  int _color = 0;
  String _icon = '';
  bool _busy = false, _done = false, _submitted = false;
  String? _failure;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  int get _len => _ctrl.text.trim().runes.length;

  String? get _error {
    if (_len > maxName) return context.l10n.wsfNameTooLong(maxName, _len - maxName);
    if (_submitted && _len == 0) return context.l10n.wsfNameRequired;
    return null;
  }

  Future<void> _create() async {
    if (_busy) return;
    if (ref.read(offlineProvider)) {
      _toast(context.l10n.wsfNeedNetAction);
      return;
    }
    if (widget.limit) {
      _toast(context.l10n.wsfPlanLimitReached);
      return;
    }
    setState(() {
      _submitted = true;
      _failure = null;
    });
    if (_len == 0 || _len > maxName) return;
    final gone = LateToast(context);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _busy = true);
    try {
      await ref.read(workspaceRepositoryProvider).createWorkspace(name: _ctrl.text.trim(), colorIndex: _color, icon: _icon);
      container.invalidate(workspacesProvider); // danh sách không gian đọc lại để đầu danh sách ghi đúng tên
      if (!mounted) return;
      ref.read(hapticsProvider).success();
      setState(() {
        _busy = false;
        _done = true;
      });
    } on WorkspaceException catch (e) {
      if (!mounted) return gone.show(gone.l10n.errMsg(e.message));
      setState(() {
        _busy = false;
        _failure = context.l10n.errMsg(e.message);
      });
    }
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  /// Vào app rồi mở màn mời đè lên: "Quay lại" về Ghi chú.
  void _invite() {
    final router = GoRouter.of(context);
    _enterApp();
    router.push('/settings/members/invite');
  }

  /// Chỉ ghi nhận "đã có không gian" khi rời màn hoàn tất: đổi trạng thái sớm sẽ làm guard đẩy người dùng đi ngay, bỏ lỡ màn mời người đầu tiên.
  void _enterApp() {
    ref.read(sessionProvider.notifier).chooseWorkspace();
    context.go('/notes');
  }

  void _back() => context.canPop() ? context.pop() : context.go('/choose');

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final name = _ctrl.text.trim();
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: MinHeightPage(child: Column(children: [
          WsAppBar(title: context.l10n.wsfCreateTitle, icon: 'arrow_left', onBack: _back),
          if (offline) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.wsfCreateNeedNet)),
          if (widget.limit)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0),
              child: NoteBox(tone: NoteTone.danger, icon: 'alert', text: context.l10n.wsfCreateLimitText),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s4, AppTokens.s4, AppTokens.s6),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: _done ? _doneView(t, name) : _form(t, name),
                ),
              ),
            ),
          ),
          if (!_done)
            BottomBar(
              child: SafeArea(
                top: false,
                child: PillButton(
                  label: _busy ? context.l10n.wsfCreating : context.l10n.wsfCreateTitle,
                  leading: _busy ? null : 'plus',
                  onTap: _busy || offline ? null : _create,
                ),
              ),
            ),
        ])),
      ),
    );
  }

  Widget _form(AppTokens t, String name) {
    final err = _error;
    final palette = t.eventColors;
    return BusyLock(busy: _busy, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTokens.s5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTokens.rXl),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [t.primarySoft, t.accentSoft]),
        ),
        child: Column(children: [
          Text(context.l10n.wsfPreview, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
          const SizedBox(height: AppTokens.s3),
          WorkspaceTile(name: name, colorIndex: _color, icon: _icon, size: 80),
          const SizedBox(height: AppTokens.s3),
          Text(
            name.isEmpty ? context.l10n.wsfPreviewDefaultName : name,
            textAlign: TextAlign.center,
            style: ts(name.isEmpty ? t.ink3 : t.ink, AppTokens.tTitle, w: name.isEmpty ? FontWeight.w600 : FontWeight.w800, h: 1.3),
          ),
          const SizedBox(height: AppTokens.s3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill), boxShadow: t.elev1),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              WorkspaceTile(name: name, colorIndex: _color, icon: _icon, size: 32),
              const SizedBox(width: AppTokens.s2),
              Flexible(child: Text(name.isEmpty ? '…' : name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
              const SizedBox(width: AppTokens.s2),
              AppIcon.sm('chevron_d', color: t.ink2),
            ]),
          ),
          const SizedBox(height: AppTokens.s3),
          Text(context.l10n.wsfPreviewHint, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tXs)),
        ]),
      ),
      const SizedBox(height: AppTokens.s4),
      Text(context.l10n.wsfNameLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
      const SizedBox(height: AppTokens.s2),
      Container(
        constraints: const BoxConstraints(minHeight: AppTokens.touch),
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(AppTokens.rLg),
          border: Border.all(color: err == null ? t.line : t.danger, width: 1.5),
        ),
        alignment: Alignment.centerLeft,
        child: TextField(readOnly: _busy, 
          controller: _ctrl,
          style: ts(t.ink, AppTokens.tBody),
          decoration: InputDecoration.collapsed(hintText: context.l10n.wsfNameHint, hintStyle: ts(t.ink3, AppTokens.tBody)),
        ),
      ),
      const SizedBox(height: AppTokens.s1),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: err == null ? const SizedBox.shrink() : Text(err, style: ts(t.danger, AppTokens.tXs))),
        Text('$_len/$maxName', style: ts(_len > maxName ? t.danger : t.ink3, AppTokens.tXs)),
      ]),
      if (_failure != null) ...[
        const SizedBox(height: AppTokens.s3),
        NoteBox(tone: NoteTone.danger, icon: 'alert', text: _failure!),
        const SizedBox(height: AppTokens.s2),
        PillButton(label: context.l10n.wsfRetry, kind: BtnKind.tonal, onTap: _create),
      ],
      const SizedBox(height: AppTokens.s5),
      _section(context.l10n.wsfColorLabel),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < palette.length; i++)
          _Swatch(color: palette[i], label: _colorNames[i], selected: i == _color, onTap: () => setState(() => _color = i)),
      ]),
      const SizedBox(height: AppTokens.s5),
      _section(context.l10n.wsfIconLabel),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < _icons.length; i++)
          _IconChoice(icon: _icons[i], label: _iconNames[i], selected: _icons[i] == _icon, onTap: () => setState(() => _icon = _icons[i])),
      ]),
      const SizedBox(height: AppTokens.s4),
      Text(context.l10n.wsfOwnerNote, style: ts(t.ink3, AppTokens.tXs, h: 1.5)),
    ]));
  }

  Widget _section(String s) {
    final t = context.tokens;
    return Padding(padding: const EdgeInsets.only(bottom: AppTokens.s2), child: Text(s.toUpperCase(), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .7)));
  }

  Widget _doneView(AppTokens t, String name) => Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: AppTokens.s8, horizontal: AppTokens.s5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.rXl),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [t.primarySoft, t.accentSoft]),
          ),
          child: Column(children: [
            WorkspaceTile(name: name, colorIndex: _color, icon: _icon, size: 96),
            const SizedBox(height: AppTokens.s3),
            Text(name, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.3)),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.wsfReadyText, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          ]),
        ),
        // Chưa mời được (không gian cục bộ, chưa có máy chủ) thì không rủ mời (Q266).
        if (ref.watch(entryAvailableProvider(Entry.inviteLink))) ...[
          const SizedBox(height: AppTokens.s4),
          Container(
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
            child: Row(children: [
              AppIcon('user_plus', color: t.primary),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.l10n.wsfInviteFirst, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                  Text(context.l10n.wsfInviteFirstText, style: ts(t.ink2, AppTokens.tSm)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: AppTokens.s4),
          PillButton(label: context.l10n.wsfInviteMembers, leading: 'user_plus', onTap: _invite),
          const SizedBox(height: AppTokens.s2),
          PillButton(label: context.l10n.wsfSkipToNotes, kind: BtnKind.text, onTap: _enterApp),
        ] else ...[
          const SizedBox(height: AppTokens.s4),
          PillButton(label: context.l10n.wsfOpenNotes, onTap: _enterApp),
        ],
      ]);
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.label, required this.selected, required this.onTap});
  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.06 : 1,
          duration: context.motion.base,
          child: Container(
            width: AppTokens.d52,
            height: AppTokens.d52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppTokens.rLg),
              boxShadow: selected ? [BoxShadow(color: t.bg, spreadRadius: 3), BoxShadow(color: t.ink, spreadRadius: 5)] : null,
            ),
            child: selected ? AppIcon('check', color: t.onColor) : null,
          ),
        ),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({required this.icon, required this.label, required this.selected, required this.onTap});
  final String icon, label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = selected ? t.primary : t.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.06 : 1,
          duration: context.motion.base,
          child: Container(
            width: AppTokens.d52,
            height: AppTokens.d52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? t.primarySoft : t.surface2,
              borderRadius: BorderRadius.circular(AppTokens.rLg),
              border: selected ? Border.all(color: t.primary, width: 2) : null,
            ),
            child: icon.isEmpty ? Text('Aa', style: ts(fg, AppTokens.tH, w: FontWeight.w800)) : AppIcon(icon, color: fg),
          ),
        ),
      ),
    );
  }
}
