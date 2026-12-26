import 'package:flutter/foundation.dart' show compute;
import '../../core/utils/text_fold.dart';

/// Toàn văn ghi chú (theo id) cho màn Tìm kiếm, kèm bản đã bỏ dấu nhớ lại giữa các lần gõ.
class NoteBodies {
  NoteBodies(this._text, [Map<String, String>? folded]) {
    if (folded != null) _folded.addAll(folded);
  }

  final Map<String, String> _text;
  final _folded = <String, String>{};

  String? of(String id) => _text[id];

  /// Bản đã bỏ dấu của [of]; chỉ gọi khi [of] khác null.
  String foldedOf(String id) => _folded[id] ??= foldPlain(_text[id]!);

  /// Đã có sẵn bản bỏ dấu.
  bool isFolded(String id) => _folded.containsKey(id);
}

/// Từ chừng này ghi chú trở lên thì bỏ dấu sẵn ngoài luồng giao diện; ít hơn thì bỏ dấu lúc tìm là đủ nhanh.
const prefoldThreshold = 500;

/// Toàn văn cho Tìm kiếm. Kho lớn: bỏ dấu ở isolate khác ([compute]; web chạy tại chỗ) để phím gõ đầu tiên không phải làm (Q309).
Future<NoteBodies> loadNoteBodies(Map<String, String> text) async =>
    NoteBodies(text, text.length < prefoldThreshold ? null : await compute(_foldAll, text));

Map<String, String> _foldAll(Map<String, String> text) => {for (final e in text.entries) e.key: foldPlain(e.value)};
