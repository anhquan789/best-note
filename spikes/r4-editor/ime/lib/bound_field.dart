import 'package:flutter/material.dart';
import 'package:r4_spike/ot.dart';

/// Một `TextField` nối với một khối. [holdWhileComposing]: khi bộ gõ đang soạn dở (`composing`) thì HOÃN áp chữ từ xa,
/// soạn xong mới biến đổi và áp. Tắt đi để thấy điều gì xảy ra nếu ghi đè giá trị giữa chừng.
class BoundField extends StatefulWidget {
  const BoundField({super.key, required this.client, required this.block, this.holdWhileComposing = true});
  final Client client;
  final String block;
  final bool holdWhileComposing;
  @override
  State<BoundField> createState() => BoundFieldState();
}

class BoundFieldState extends State<BoundField> {
  late final controller = TextEditingController(text: _docText);
  late String _known = _docText;

  String get _docText {
    for (final b in widget.client.doc.canon()) {
      final m = b! as Map;
      if (m['id'] == widget.block) return [for (final r in m['runs'] as List) (r as List)[0] as String].join();
    }
    return '';
  }

  bool get _composing => controller.value.composing.isValid && !controller.value.composing.isCollapsed;

  /// Khác biệt giữa chữ đã biết và chữ trong ô thành một lần xóa và một lần chèn.
  void _commitLocal() {
    final now = controller.text;
    if (now == _known) return;
    var head = 0;
    while (head < now.length && head < _known.length && now[head] == _known[head]) {
      head++;
    }
    var tail = 0;
    while (tail < now.length - head && tail < _known.length - head && now[now.length - 1 - tail] == _known[_known.length - 1 - tail]) {
      tail++;
    }
    final removed = _known.length - head - tail;
    final inserted = now.substring(head, now.length - tail);
    widget.client.local([
      if (removed > 0) Op(K.del, widget.block, pos: head, n: removed),
      if (inserted.isNotEmpty) Op(K.ins, widget.block, pos: head, s: inserted),
    ]);
    _known = now;
  }

  /// Gọi khi có dữ liệu từ máy chủ.
  void remoteArrived() {
    if (widget.holdWhileComposing && _composing) return;
    _commitLocal();
    final caret = controller.selection.baseOffset.clamp(0, controller.text.length);
    final before = controller.text.substring(0, caret);
    while (widget.client.pullOne()) {}
    final text = _docText;
    // Giữ con trỏ sau cùng đoạn chữ đứng trước nó (đủ cho mô phỏng).
    final at = text.indexOf(before);
    _known = text;
    controller.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: at < 0 ? text.length : at + before.length));
  }

  void _changed(String _) {
    if (_composing) return;
    _commitLocal();
    remoteArrived();
    widget.client.push();
  }

  @override
  Widget build(BuildContext context) => TextField(controller: controller, onChanged: _changed);
}
