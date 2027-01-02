import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/share_link_providers.dart' show sharePortProvider;
import '../../l10n/l10n.dart';
import '../theme/tokens.dart';
import '../utils/share_origin.dart';
import 'app_widgets.dart';

/// Nút gửi chữ ra bảng chia sẻ của hệ điều hành. Truyền vị trí của chính nút (iPad cần để neo popover).
/// Lỗi nền tảng hiện ngay dưới nút: các nơi dùng đều có nút Sao chép bên cạnh.
class SendButton extends ConsumerStatefulWidget {
  const SendButton({super.key, required this.label, required this.text, this.leading = 'share', this.enabled = true});
  final String label, leading;
  final String Function() text;
  final bool enabled;

  @override
  ConsumerState<SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends ConsumerState<SendButton> {
  bool _failed = false;

  /// Bảng chia sẻ đang mở: bấm thêm lúc đó không mở bảng thứ hai (Q392).
  var _sending = false;

  Future<void> _send(BuildContext button) async {
    if (_sending) return;
    final port = ref.read(sharePortProvider);
    if (port == null) return;
    final text = widget.text(), origin = shareOriginOf(button);
    setState(() => _failed = false);
    _sending = true;
    try {
      await port.shareText(text, origin: origin);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      _sending = false;
    }
  }

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Builder(builder: (button) => PillButton(label: widget.label, leading: widget.leading, onTap: widget.enabled ? () => _send(button) : null)),
        if (_failed) ...[
          const SizedBox(height: AppTokens.s2),
          Semantics(liveRegion: true, child: NoteBox(key: const Key('send-error'), tone: NoteTone.warn, icon: 'alert', text: context.l10n.shareSendFailed)),
        ],
      ]);
}
