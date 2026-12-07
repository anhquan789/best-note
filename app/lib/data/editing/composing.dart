/// SCR-EDIT-IME: bảo vệ vùng đang soạn của bộ gõ (Telex/VNI, ローマ字…). Logic thuần, không phụ thuộc Flutter.
///
/// Vùng đang soạn (composing) là đoạn có gạch chân mà bộ gõ còn sửa tiếp. Quy tắc: lúc đang soạn thì KHÔNG tự định dạng, KHÔNG lưu tự động,
/// KHÔNG tách bước hoàn tác, và sửa từ xa chỉ được áp dụng khi không đụng vào vùng đó.
class Composing {
  const Composing(this.start, this.end);
  static const none = Composing(-1, -1);
  final int start, end;
  bool get isActive => start >= 0 && end > start;

  @override
  String toString() => 'Composing($start, $end)';
}

/// Một thay đổi từ nơi khác (đồng đội): tại [at] bỏ [removed] ký tự rồi chèn [inserted].
class TextEdit {
  const TextEdit({required this.at, this.removed = 0, this.inserted = ''});
  final int at, removed;
  final String inserted;

  @override
  String toString() => 'TextEdit(at: $at, removed: $removed, inserted: "$inserted")';
}

class RemoteApply {
  const RemoteApply({required this.text, required this.composing, required this.applied});
  final String text;
  final Composing composing;

  /// false = sửa bị hoãn vì đụng vào vùng đang soạn (văn bản và vùng soạn giữ nguyên; áp dụng lại sau khi soạn xong).
  final bool applied;
}

/// Tự định dạng (ví dụ `[]` → việc, thay thế thông minh) chỉ khi không đang soạn.
bool allowAutoFormat(Composing c) => !c.isActive;

/// Lưu tự động chỉ khi không đang soạn.
bool allowAutosave(Composing c) => !c.isActive;

/// Áp dụng sửa từ xa [e] lên [text] mà không làm hỏng vùng soạn [c]: sửa nằm TRƯỚC vùng thì áp dụng và dời vùng, SAU vùng thì áp dụng và giữ vùng,
/// còn cắt ngang hoặc nằm trong vùng thì hoãn. Vị trí ngoài biên được chặn lại.
RemoteApply applyRemoteEdit(String text, Composing c, TextEdit e) {
  final at = e.at.clamp(0, text.length);
  final removed = e.removed.clamp(0, text.length - at);
  final end = at + removed;
  String apply() => text.replaceRange(at, end, e.inserted);
  if (!c.isActive) return RemoteApply(text: apply(), composing: Composing.none, applied: true);
  if (end <= c.start) {
    final d = e.inserted.length - removed;
    return RemoteApply(text: apply(), composing: Composing(c.start + d, c.end + d), applied: true);
  }
  if (at >= c.end) return RemoteApply(text: apply(), composing: c, applied: true);
  return RemoteApply(text: text, composing: c, applied: false);
}

/// Lịch sử hoàn tác nhận biết vùng soạn: cả một lần soạn (nhiều lần bộ gõ đổi chữ) chỉ là MỘT bước, chốt khi soạn xong.
class UndoHistory {
  UndoHistory(String initial) : _stack = [initial], _live = initial;
  final List<String> _stack;
  String _live;

  String get current => _live;

  /// Có bước đã chốt để hoàn tác (phần đang soạn dở chưa tính).
  bool get canUndo => _stack.length > 1;

  void record(String text, Composing c) {
    _live = text;
    if (c.isActive) return;
    if (text != _stack.last) _stack.add(text);
  }

  /// Hoàn tác: đang soạn dở thì bỏ phần soạn, về bản đã chốt gần nhất; ngược lại lùi một bước. null khi hết.
  String? undo() {
    if (_live != _stack.last) {
      _live = _stack.last;
      return _live;
    }
    if (_stack.length <= 1) return null;
    _stack.removeLast();
    _live = _stack.last;
    return _live;
  }
}
