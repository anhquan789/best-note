import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/workspace/danger_policy.dart';

/// Ghi chú thao tác hủy diệt (ngoại tuyến, không có quyền, lỗi).
class DangerNote extends StatelessWidget {
  const DangerNote({super.key, required this.noteKey, required this.text, this.tone = NoteTone.warn, this.icon = 'alert'});
  final String noteKey, text, icon;
  final NoteTone tone;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: KeyedSubtree(key: Key(noteKey), child: NoteBox(tone: tone, icon: icon, text: text)));
}

class DangerCard extends StatelessWidget {
  const DangerCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class DangerPoint extends StatelessWidget {
  const DangerPoint(this.title, {super.key, this.text, this.icon = 'check'});
  final String title, icon;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: AppIcon.sm(icon, color: t.ink2)),
        const SizedBox(width: AppTokens.s3),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.35)),
            if (text != null) Text(text!, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
          ]),
        ),
      ]),
    );
  }
}

/// Nút "giữ để xác nhận": giữ đủ [holdToConfirmDuration] (chạm/chuột hoặc giữ phím Enter/Space) mới gọi [onConfirmed]; thả sớm thì hủy.
class HoldToConfirmButton extends StatefulWidget {
  const HoldToConfirmButton({super.key, required this.label, required this.holdingLabel, required this.enabled, required this.onConfirmed});
  final String label, holdingLabel;
  final bool enabled;
  final VoidCallback onConfirmed;

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: holdToConfirmDuration)..addStatusListener(_status);
  bool _done = false;

  void _status(AnimationStatus s) {
    if (s == AnimationStatus.completed && !_done && widget.enabled) {
      _done = true;
      widget.onConfirmed();
    }
  }

  void _start() {
    if (!widget.enabled || _c.isAnimating) return;
    _done = false;
    _c.forward(from: 0);
  }

  void _cancel() {
    if (_c.status != AnimationStatus.completed) _c.reset();
    _done = false;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final on = widget.enabled;
    return Focus(
      autofocus: true,
      onKeyEvent: (_, e) {
        if (e.logicalKey != LogicalKeyboardKey.enter && e.logicalKey != LogicalKeyboardKey.space) return KeyEventResult.ignored;
        if (e is KeyDownEvent) _start();
        if (e is KeyUpEvent) _cancel();
        return KeyEventResult.handled;
      },
      child: Semantics(
        button: true,
        enabled: on,
        label: widget.label,
        hint: context.l10n.wsfDangerHoldHint,
        excludeSemantics: true,
        child: Listener(
          onPointerDown: (_) => _start(),
          onPointerUp: (_) => _cancel(),
          onPointerCancel: (_) => _cancel(),
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) => Opacity(
              opacity: on ? 1 : .5,
              child: Container(
                constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(color: t.dangerSoft, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.danger)),
                child: Stack(alignment: Alignment.center, children: [
                  Positioned.fill(child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(widthFactor: _c.value, child: ColoredBox(color: t.danger.withValues(alpha: .25), child: const SizedBox.expand())))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
                    child: Text(_c.isAnimating ? widget.holdingLabel : widget.label, textAlign: TextAlign.center, style: ts(t.danger, AppTokens.tBody, w: FontWeight.w800, h: 1.3)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
