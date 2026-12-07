import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/reach.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';

/// SCR-SET-REACH (Gói WP-15, lát 6): hiệu chỉnh vùng với tới của ngón cái. Chạm 3–5 điểm xa nhất trên khung điện thoại vẽ đúng tỉ lệ;
/// app tính tầm với, tô vùng xanh/vàng/đỏ quanh các điều khiển chính và gợi ý. Chỉ lưu trên máy này; dùng được ngoại tuyến.
class ReachPage extends ConsumerStatefulWidget {
  const ReachPage({super.key});

  @override
  ConsumerState<ReachPage> createState() => _ReachPageState();
}

class _ReachPageState extends ConsumerState<ReachPage> {
  var _taps = <Offset>[];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = ref.watch(personalizeProvider);
    final saved = ref.watch(reachProvider);
    final n = ref.read(scopedSettingsProvider.notifier);
    final hand = p.leftHand ? 'L' : 'R';
    final measured = measureThumb(hand, _taps);
    final thumb = measured ?? (saved.measured ? saved.thumbDp : null);
    final lo = reachLayout(hand: hand, touch: p.touch, oneHand: saved.oneHand);
    final anchor = reachAnchor(hand);
    ReachZone zone(List<Offset> pts) => zoneOf(pts.map((q) => (q - anchor).distance).reduce((a, b) => a + b) / pts.length, thumb!);
    final sugg = thumb == null ? const <ReachSuggestion>[] : reachSuggestions(thumbDp: thumb, hand: hand, touch: p.touch, oneHand: saved.oneHand);
    Color zoneColor(ReachZone z) => switch (z) { ReachZone.green => t.success, ReachZone.yellow => t.warn, ReachZone.red => t.danger };

    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: context.l10n.settingsReachTitle,
        children: [
          Text(context.l10n.settingsReachProposal, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          SmHead(context.l10n.settingsReachHandHead),
          Text(context.l10n.settingsReachHandLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s3),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            SmChoice(key: const Key('reach-hand-R'), label: context.l10n.settingsReachRight, selected: !p.leftHand, onTap: () {
              n.changeReachHand('R');
              setState(() => _taps = []);
            }),
            SmChoice(key: const Key('reach-hand-L'), label: context.l10n.settingsReachLeft, selected: p.leftHand, onTap: () {
              n.changeReachHand('L');
              setState(() => _taps = []);
            }),
          ]),
          SmHead(context.l10n.settingsReachTapHead),
          Semantics(
            label: context.l10n.settingsReachCanvasLabel,
            child: LayoutBuilder(builder: (context, c) {
              final w = c.maxWidth.clamp(0.0, refW * 1.0);
              final s = w / refW;
              return Center(
                child: SizedBox(
                  key: const Key('reach-canvas'),
                  width: w,
                  height: w * refH / refW,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) => setState(() => _taps = addTap(_taps, Offset(d.localPosition.dx / s, d.localPosition.dy / s))),
                    child: CustomPaint(
                      painter: _ReachPainter(
                        scale: s,
                        anchor: anchor,
                        thumb: thumb,
                        taps: _taps,
                        layout: lo,
                        zoneColors: thumb == null ? null : (toolbar: zoneColor(zone(lo.toolbar)), fab: zoneColor(zone([lo.fab])), nav: zoneColor(zone(lo.nav))),
                        frame: t.surface2,
                        line: t.line,
                        greenSoft: t.successSoft,
                        yellowSoft: t.warnSoft,
                        redSoft: t.dangerSoft,
                        tap: t.primary,
                        marker: t.ink3,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppTokens.s3),
          Row(children: [
            Semantics(liveRegion: true, child: Text(reachCount(_taps.length), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800))),
            const Spacer(),
          ]),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            PillButton(key: const Key('reach-undo'), label: context.l10n.settingsReachUndo, kind: BtnKind.tonal, expand: false, onTap: _taps.isEmpty ? null : () => setState(() => _taps = _taps.sublist(0, _taps.length - 1))),
            PillButton(key: const Key('reach-redo'), label: context.l10n.settingsReachRedo, kind: BtnKind.outline, expand: false, onTap: _taps.isEmpty ? null : () => setState(() => _taps = [])),
          ]),
          const SizedBox(height: AppTokens.s3),
          PillButton(key: const Key('reach-save'), label: context.l10n.settingsReachSave, onTap: measured == null ? null : () => n.saveReachResult(hand: hand, thumbDp: measured)),
          const SizedBox(height: AppTokens.s2),
          PillButton(key: const Key('reach-sample'), label: context.l10n.settingsReachSample, kind: BtnKind.text, onTap: () => setState(() => _taps = averageHandTaps(hand))),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.settingsReachPrivacy, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          if (thumb == null) ...[
            const SizedBox(height: AppTokens.s4),
            SmCard(key: const Key('reach-hint'), padding: const EdgeInsets.all(AppTokens.s4), children: [
              Text(context.l10n.settingsReachHintTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
              const SizedBox(height: AppTokens.s1),
              Text(context.l10n.settingsReachHintText, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
            ]),
          ] else ...[
            SmHead(context.l10n.settingsReachResultHead),
            SmCard(key: const Key('reach-result'), padding: const EdgeInsets.all(AppTokens.s4), children: [
              Semantics(liveRegion: true, child: Text(context.l10n.settingsReachText(thumb), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800))),
              if (measured == null) Text(context.l10n.settingsReachSavedHint, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
              const SizedBox(height: AppTokens.s3),
              Text(context.l10n.settingsReachZoneHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
              const SizedBox(height: AppTokens.s1),
              for (final (label, z) in [(context.l10n.settingsReachToolbar, zone(lo.toolbar)), (context.l10n.settingsReachFab, zone([lo.fab])), (context.l10n.settingsReachNav, zone(lo.nav))])
                Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.s1),
                  child: Row(children: [
                    Container(width: AppTokens.s3, height: AppTokens.s3, decoration: BoxDecoration(color: zoneColor(z), shape: BoxShape.circle)),
                    const SizedBox(width: AppTokens.s2),
                    Expanded(child: Text('$label: ${context.l10n.settingsReachZoneText(z)}', style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
                  ]),
                ),
              const SizedBox(height: AppTokens.s3),
              Text(context.l10n.settingsReachSuggestHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
              const SizedBox(height: AppTokens.s1),
              if (sugg.isEmpty) Text(context.l10n.settingsReachNoSuggest, key: const Key('reach-nosugg'), style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
              for (final sg in sugg) Text('• ${context.l10n.settingsReachSuggestOneHand}', key: Key('reach-sugg-${sg.name}'), style: ts(t.ink, AppTokens.tSm, h: 1.4)),
              if (sugg.isNotEmpty) ...[
                const SizedBox(height: AppTokens.s3),
                PillButton(key: const Key('reach-apply-all'), label: context.l10n.settingsReachApplyAll, onTap: () => n.applyReachSuggestions(sugg, hand: hand)),
              ],
              const SizedBox(height: AppTokens.s2),
              PillButton(key: const Key('reach-studio'), label: context.l10n.settingsReachStudio, kind: BtnKind.text, onTap: () => context.push('/settings/studio')),
            ]),
          ],
          const SizedBox(height: AppTokens.s5),
          PillButton(key: const Key('reach-reset'), label: context.l10n.settingsReachReset, kind: BtnKind.outline, onTap: () {
            n.resetReachAll();
            setState(() => _taps = []);
          }),
        ],
      ),
    );
  }
}

class _ReachPainter extends CustomPainter {
  _ReachPainter({required this.scale, required this.anchor, required this.thumb, required this.taps, required this.layout, required this.zoneColors, required this.frame, required this.line, required this.greenSoft, required this.yellowSoft, required this.redSoft, required this.tap, required this.marker});
  final double scale;
  final Offset anchor;
  final int? thumb;
  final List<Offset> taps;
  final ReachLayout layout;
  final ({Color toolbar, Color fab, Color nav})? zoneColors;
  final Color frame, line, greenSoft, yellowSoft, redSoft, tap, marker;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(AppTokens.rXl * scale));
    canvas.save();
    canvas.clipRRect(r);
    canvas.drawRRect(r, Paint()..color = frame);
    final a = anchor * scale;
    if (thumb != null) {
      // Ngoài vòng 1,12 = đỏ, trong 1,12 = vàng, trong 0,8 = xanh (vẽ từ ngoài vào).
      canvas.drawRect(Offset.zero & size, Paint()..color = redSoft);
      canvas.drawCircle(a, thumb! * 1.12 * scale, Paint()..color = yellowSoft);
      canvas.drawCircle(a, thumb! * 0.8 * scale, Paint()..color = greenSoft);
    }
    canvas.restore();
    canvas.drawRRect(r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppTokens.stroke
      ..color = line);
    Paint ring(Color c) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppTokens.strokeStrong
      ..color = c;
    final zc = zoneColors;
    for (final p in layout.toolbar) {
      canvas.drawCircle(p * scale, AppTokens.touchMin / 2 * scale, ring(zc?.toolbar ?? marker));
    }
    canvas.drawCircle(layout.fab * scale, layout.fabSize / 2 * scale, ring(zc?.fab ?? marker));
    for (final p in layout.nav) {
      canvas.drawCircle(p * scale, AppTokens.touchMin / 2 * scale, ring(zc?.nav ?? marker));
    }
    for (final p in taps) {
      canvas.drawCircle(p * scale, AppTokens.s2 * 1.0, Paint()..color = tap);
    }
  }

  @override
  bool shouldRepaint(_ReachPainter o) => true;
}
