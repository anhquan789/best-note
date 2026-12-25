import '../../core/utils/text_fold.dart';

/// Toàn văn ghi chú (theo id) cho màn Tìm kiếm, kèm bản đã bỏ dấu nhớ lại giữa các lần gõ.
class NoteBodies {
  NoteBodies(this._text);

  final Map<String, String> _text;
  final _folded = <String, String>{};

  String? of(String id) => _text[id];

  /// Bản đã bỏ dấu của [of]; chỉ gọi khi [of] khác null.
  String foldedOf(String id) => _folded[id] ??= foldPlain(_text[id]!);
}
