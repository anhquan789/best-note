import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/env/app_env.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import 'widgets/auth_widgets.dart';
import '../../core/theme/app_motion.dart';

/// SCR-AUTH-LEGAL — Quyền riêng tư / Điều khoản / Hỗ trợ, có mục lục và thanh tiến độ đọc.
/// Nội dung là bản nháp minh họa (pháp lý chốt sau: T701/T702). Chưa làm trạng thái ngoại tuyến.
class LegalPage extends ConsumerStatefulWidget {
  const LegalPage({super.key, this.initialTab = 'privacy'});
  final String initialTab;

  @override
  ConsumerState<LegalPage> createState() => _LegalPageState();
}

class _Sec {
  const _Sec(this.id, this.title, this.body);
  final String id, title, body;
}

const _tabIds = ['privacy', 'terms', 'support'];

List<(String, String)> _tabs(AppLocalizations l) => [('privacy', l.authLegalTabPrivacy), ('terms', l.authLegalTabTerms), ('support', l.authLegalTabSupport)];

const _secIds = <String, List<String>>{'privacy': ['p1', 'p2', 'p3', 'p4'], 'terms': ['t1', 't2', 't3', 't4'], 'support': ['s1', 's2', 's3']};

Map<String, List<_Sec>> _secs(AppLocalizations l, {required bool hasEmail}) => {
  'privacy': [
    _Sec('p1', l.authLegalP1Title, l.authLegalP1Text),
    _Sec('p2', l.authLegalP2Title, l.authLegalP2Text),
    _Sec('p3', l.authLegalP3Title, l.authLegalP3Text),
    _Sec('p4', l.authLegalP4Title, l.authLegalP4Text),
  ],
  'terms': [
    _Sec('t1', l.authLegalT1Title, l.authLegalT1Text),
    _Sec('t2', l.authLegalT2Title, l.authLegalT2Text),
    _Sec('t3', l.authLegalT3Title, l.authLegalT3Text),
    _Sec('t4', l.authLegalT4Title, l.authLegalT4Text),
  ],
  'support': [
    _Sec('s1', l.authLegalS1Title, hasEmail ? l.authLegalS1Text : l.authLegalS1TextNoEmail),
    _Sec('s2', l.authLegalS2Title, l.authLegalS2Text),
    _Sec('s3', l.authDelInfoTitle, l.authLegalS3Text),
  ],
};

class _LegalPageState extends ConsumerState<LegalPage> {
  late String _tab = _tabIds.contains(widget.initialTab) ? widget.initialTab : 'privacy';
  final _scroll = ScrollController();
  final _tocScroll = ScrollController();
  final _keys = <String, GlobalKey>{for (final l in _secIds.values) for (final id in l) id: GlobalKey()};
  final _chipKeys = <String, GlobalKey>{for (final l in _secIds.values) for (final id in l) id: GlobalKey()};
  final _viewport = GlobalKey();
  double _progress = 0;
  String? _current;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_spy);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _tocScroll.dispose();
    super.dispose();
  }

  void _setTab(String k) {
    setState(() {
      _tab = k;
      _progress = 0;
      _current = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) => _spy());
  }

  void _spy() {
    if (!_scroll.hasClients) return;
    final list = _secs(context.l10n, hasEmail: ref.read(appEnvProvider).supportEmail != null)[_tab]!;
    final vp = _viewport.currentContext?.findRenderObject() as RenderBox?;
    if (vp == null) return;
    final top = vp.localToGlobal(Offset.zero).dy + 24;
    var cur = list.first.id;
    for (final s in list) {
      final box = _keys[s.id]!.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.localToGlobal(Offset.zero).dy <= top) cur = s.id;
    }
    final max = _scroll.position.maxScrollExtent;
    if (_scroll.offset >= max - 4) cur = list.last.id;
    final p = max > 0 ? (_scroll.offset / max).clamp(0.0, 1.0) : 0.0;
    if (cur != _current || p != _progress) {
      setState(() {
        _current = cur;
        _progress = p;
      });
      final chip = _chipKeys[cur]?.currentContext;
      if (chip != null && _tocScroll.hasClients) {
        final cb = chip.findRenderObject() as RenderBox;
        final tb = _tocScroll.position.context.storageContext.findRenderObject() as RenderBox?;
        if (tb != null) {
          final dx = cb.localToGlobal(Offset.zero, ancestor: tb).dx;
          final target = (_tocScroll.offset + dx - 16).clamp(0.0, _tocScroll.position.maxScrollExtent);
          _tocScroll.jumpTo(target);
        }
      }
    }
  }

  Future<void> _copy(String text, String done) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) _toast(done);
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m), duration: AppMotion.toastBrief));

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final list = _secs(context.l10n, hasEmail: ref.watch(appEnvProvider).supportEmail != null)[_tab]!;
    final cur = _current ?? list.first.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_current == null) _spy();
    });
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.authAuthBack,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/login'),
                  child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Text(context.l10n.authLegalTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800))),
              // Chưa có trang web nên không có nút mở web (Q371). Chỗ để lại cho nút khi có địa chỉ thật.
              const SizedBox(width: AppTokens.touchLg),
            ]),
          ),
          SizedBox(height: AppTokens.d3, child: Align(alignment: Alignment.centerLeft, child: Container(color: t.surface3, width: double.infinity, alignment: Alignment.centerLeft, child: FractionallySizedBox(widthFactor: _progress, child: Container(color: t.primary))))),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s2),
            child: Container(
              padding: const EdgeInsets.all(AppTokens.d3),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final (k, label) in _tabs(context.l10n)) ...[
                  if (k != _tabIds.first) const SizedBox(width: AppTokens.sHalf),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _setTab(k),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
                        padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: k == _tab ? t.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppTokens.rPill),
                          boxShadow: k == _tab ? t.elev1 : null,
                        ),
                        child: Text(label, textAlign: TextAlign.center, style: ts(k == _tab ? t.ink : t.ink2, AppTokens.tSm, w: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ])),
            ),
          ),
          Container(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.line))),
            height: AppTokens.d52,
            child: ListView(
              controller: _tocScroll,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
              children: [
                for (final s in list)
                  Padding(
                    padding: const EdgeInsets.only(right: AppTokens.s2),
                    child: GestureDetector(
                      key: _chipKeys[s.id],
                      onTap: () {
                        final c = _keys[s.id]!.currentContext;
                        if (c != null) Scrollable.ensureVisible(c, duration: context.motion.slow, curve: AppMotion.standard);
                      },
                      child: Container(
                        height: AppTokens.touchMin,
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: s.id == cur ? t.primarySoft : t.surface2,
                          borderRadius: BorderRadius.circular(AppTokens.rPill),
                          border: s.id == cur ? Border.all(color: t.primary) : null,
                        ),
                        child: Text(s.title, style: ts(s.id == cur ? t.primary : t.ink2, AppTokens.tSm, w: FontWeight.w700)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: _viewport,
              controller: _scroll,
              padding: const EdgeInsets.all(AppTokens.s4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                NoteBox(
                  tone: NoteTone.info,
                  text: context.l10n.authLegalDraftNote,
                ),
                for (final s in list)
                  Padding(
                    key: _keys[s.id],
                    padding: const EdgeInsets.only(top: AppTokens.s5),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.title, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.3)),
                      const SizedBox(height: AppTokens.s2),
                      Text(s.body, style: ts(t.ink2, AppTokens.tBody, h: 1.65)),
                      if (s.id == 's1') ...[const SizedBox(height: AppTokens.s3), _contact(t, ref.watch(appEnvProvider).supportEmail)],
                    ]),
                  ),
                const SizedBox(height: AppTokens.s6),
                Text(context.l10n.authLegalUpdated, style: ts(t.ink3, AppTokens.tXs)),
                SizedBox(height: MediaQuery.sizeOf(context).height * .4),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _contact(AppTokens t, String? email) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (email != null) ...[
          Row(children: [
            Container(
              width: AppTokens.s10,
              height: AppTokens.s10,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: AppIcon('mail', color: t.primary),
            ),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(email, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
                Text(context.l10n.authLegalAddressNote, style: ts(t.ink3, AppTokens.tXs)),
              ]),
            ),
          ]),
          const SizedBox(height: AppTokens.s4),
          ],
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (email != null) PillButton(label: context.l10n.authLegalCopyEmail, leading: 'copy', small: true, height: 44, expand: false, onTap: () => _copy(email, context.l10n.aboutCopiedMail)),
            PillButton(
              label: context.l10n.authLegalCopyVersion(ref.watch(appInfoProvider).label),
              kind: BtnKind.tonal,
              leading: 'copy',
              small: true,
              height: 44,
              expand: false,
              onTap: () => _copy(ref.read(appInfoProvider).label, context.l10n.authLegalCopiedVersion(ref.read(appInfoProvider).label)),
            ),
          ]),
        ]),
      );
}
