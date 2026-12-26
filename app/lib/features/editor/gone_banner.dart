import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../l10n/l10n.dart';

/// Ghi chú vừa vào thùng rác hay bị xóa hẳn ở nơi khác: nói rõ chữ chưa được lưu và cho cách cứu (Q287).
class GoneBanner extends StatefulWidget {
  const GoneBanner({super.key, required this.purged, required this.unsaved, required this.canEdit, required this.onRestore, required this.onKeep, required this.onClose, this.inset = true});
  final bool purged, unsaved, canEdit;
  final Future<void> Function() onRestore, onKeep;
  final VoidCallback onClose;
  /// false khi nơi đặt đã có lề ngang riêng (ghi chú ngày).
  final bool inset;

  @override
  State<GoneBanner> createState() => _GoneBannerState();
}

class _GoneBannerState extends State<GoneBanner> {
  bool _busy = false, _failed = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await action();
    } catch (_) {
      _failed = true;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = widget.purged ? (widget.canEdit ? l.edGonePurged : l.edGonePurgedView) : (widget.canEdit ? (widget.unsaved ? l.edGoneTrashed : l.edGoneTrashedClean) : l.edGoneTrashedView);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        EditorBanner(icon: 'trash', text: _failed ? l.edGoneFailed : text, warn: true, inset: widget.inset),
        Padding(
          padding: EdgeInsets.fromLTRB(widget.inset ? AppTokens.s4 : 0, AppTokens.s1, widget.inset ? AppTokens.s4 : 0, 0),
          child: Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s1, children: [
            if (widget.canEdit && !widget.purged) PillButton(key: const Key('gone-restore'), label: l.edGoneRestore, leading: 'undo', expand: false, onTap: _busy ? null : () => _run(widget.onRestore)),
            if (widget.canEdit && widget.purged) PillButton(key: const Key('gone-keep'), label: l.edGoneKeep, leading: 'note', expand: false, onTap: _busy ? null : () => _run(widget.onKeep)),
            PillButton(key: const Key('gone-close'), label: l.edGoneClose, kind: BtnKind.text, expand: false, onTap: widget.onClose),
          ]),
        ),
      ]),
    );
  }
}

class EditorBanner extends StatelessWidget {
  const EditorBanner({super.key, required this.icon, required this.text, this.warn = false, this.inset = true});
  final String icon, text;
  final bool warn, inset;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final bg = warn ? t.warnSoft : t.surface2, fg = warn ? t.warn : t.ink2;
    return Container(
      margin: EdgeInsets.fromLTRB(inset ? AppTokens.s4 : 0, AppTokens.s1, inset ? AppTokens.s4 : 0, 0),
      padding: const EdgeInsets.all(AppTokens.s3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppIcon.sm(icon, color: fg),
        const SizedBox(width: AppTokens.s2),
        Expanded(child: Text(text, style: ts(fg, AppTokens.tSm, w: FontWeight.w600, h: 1.4))),
      ]),
    );
  }
}
