import 'dart:typed_data';

import '../models/note_document.dart';

enum DiffOp { equal, insert, delete }

class DiffSpan {
  const DiffSpan(this.op, this.text);
  final DiffOp op;
  final String text;
}

final _wordRune = RegExp(r'[\p{L}\p{N}\p{M}_]', unicode: true);

bool _isCjk(int r) => (r >= 0x3040 && r <= 0x30FF) || (r >= 0x3400 && r <= 0x4DBF) || (r >= 0x4E00 && r <= 0x9FFF) || (r >= 0xF900 && r <= 0xFAFF);
bool _isSpace(int r) => r == 0x20 || r == 0x09 || r == 0x0A || r == 0x0D || r == 0xA0;

/// Chia văn bản thành "từ": dãy khoảng trắng, dãy chữ/số có dấu (tiếng Việt: dấu là một phần của từ), từng ký tự CJK, từng ký tự khác (dấu câu, emoji; cặp thay thế không bị cắt đôi).
List<String> _tokens(String s) {
  final out = <String>[];
  final cur = StringBuffer();
  var mode = 0; // 0 không có, 1 khoảng trắng, 2 từ
  void flush() {
    if (cur.isNotEmpty) out.add(cur.toString());
    cur.clear();
    mode = 0;
  }

  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    if (_isSpace(r)) {
      if (mode != 1) flush();
      mode = 1;
      cur.write(ch);
    } else if (!_isCjk(r) && _wordRune.hasMatch(ch)) {
      if (mode != 2) flush();
      mode = 2;
      cur.write(ch);
    } else {
      flush();
      out.add(ch);
    }
  }
  flush();
  return out;
}

const _maxCells = 4000000;

List<DiffSpan> _merge(List<DiffSpan> spans) {
  final out = <DiffSpan>[];
  for (final s in spans) {
    if (s.text.isEmpty) continue;
    if (out.isNotEmpty && out.last.op == s.op) {
      out[out.length - 1] = DiffSpan(s.op, out.last.text + s.text);
    } else {
      out.add(s);
    }
  }
  return out;
}

/// Khác biệt theo từ giữa [a] và [b]: nối các đoạn "equal"+"delete" ra [a], "equal"+"insert" ra [b]. Cắt phần đầu/cuối giống nhau trước;
/// phần giữa dùng LCS, nếu quá lớn (> 4 triệu ô) thì coi là "xóa hết rồi chèn hết" để không tốn bộ nhớ/thời gian.
List<DiffSpan> textDiff(String a, String b) {
  if (a == b) return a.isEmpty ? const [] : [DiffSpan(DiffOp.equal, a)];
  final x = _tokens(a), y = _tokens(b);
  var pre = 0;
  while (pre < x.length && pre < y.length && x[pre] == y[pre]) {
    pre++;
  }
  var suf = 0;
  while (suf < x.length - pre && suf < y.length - pre && x[x.length - 1 - suf] == y[y.length - 1 - suf]) {
    suf++;
  }
  final mx = x.sublist(pre, x.length - suf), my = y.sublist(pre, y.length - suf);
  final spans = <DiffSpan>[DiffSpan(DiffOp.equal, x.sublist(0, pre).join())];
  final n = mx.length, m = my.length;
  if (n == 0 || m == 0 || (n + 1) * (m + 1) > _maxCells) {
    spans..add(DiffSpan(DiffOp.delete, mx.join()))..add(DiffSpan(DiffOp.insert, my.join()));
  } else {
    final w = m + 1;
    final t = Uint32List((n + 1) * w);
    for (var i = n - 1; i >= 0; i--) {
      for (var j = m - 1; j >= 0; j--) {
        t[i * w + j] = mx[i] == my[j] ? t[(i + 1) * w + j + 1] + 1 : (t[(i + 1) * w + j] >= t[i * w + j + 1] ? t[(i + 1) * w + j] : t[i * w + j + 1]);
      }
    }
    var i = 0, j = 0;
    while (i < n && j < m) {
      if (mx[i] == my[j]) {
        spans.add(DiffSpan(DiffOp.equal, mx[i]));
        i++;
        j++;
      } else if (t[(i + 1) * w + j] >= t[i * w + j + 1]) {
        spans.add(DiffSpan(DiffOp.delete, mx[i++]));
      } else {
        spans.add(DiffSpan(DiffOp.insert, my[j++]));
      }
    }
    while (i < n) {
      spans.add(DiffSpan(DiffOp.delete, mx[i++]));
    }
    while (j < m) {
      spans.add(DiffSpan(DiffOp.insert, my[j++]));
    }
  }
  spans.add(DiffSpan(DiffOp.equal, x.sublist(x.length - suf).join()));
  return _merge(spans);
}

enum BlockChange { unchanged, added, removed, changed }

class BlockDiff {
  const BlockDiff({required this.change, required this.blockId, this.before, this.after, this.spans = const [], this.kindChanged = false, this.doneChanged = false});
  final BlockChange change;
  final String blockId;
  final DocBlock? before, after;

  /// Khác biệt theo từ của nội dung khối (khối thêm = một đoạn chèn, khối xóa = một đoạn xóa, khối không đổi = một đoạn giữ nguyên).
  final List<DiffSpan> spans;
  final bool kindChanged, doneChanged;
}

class DocDiff {
  const DocDiff({required this.titleSpans, required this.titleChanged, required this.blocks, required this.reordered});
  final List<DiffSpan> titleSpans;
  final bool titleChanged, reordered;
  final List<BlockDiff> blocks;

  int _count(BlockChange c) => blocks.where((b) => b.change == c).length;
  int get added => _count(BlockChange.added);
  int get removed => _count(BlockChange.removed);
  int get changed => _count(BlockChange.changed);

  /// Không có thay đổi nào (kể cả tiêu đề và thứ tự khối).
  bool get isEmpty => !titleChanged && !reordered && added + removed + changed == 0;
}

/// So hai bản của cùng một ghi chú theo khối (id khối). Thứ tự kết quả theo bản [b]; khối bị xóa nằm ngay sau khối đứng trước nó ở bản [a] (còn có mặt ở [b]).
DocDiff diffDocuments(NoteDocument a, NoteDocument b) {
  final oldById = {for (final k in a.blocks) k.id: k}, newById = {for (final k in b.blocks) k.id: k};
  final removedAfter = <String?, List<DocBlock>>{};
  String? anchor;
  for (final k in a.blocks) {
    if (newById.containsKey(k.id)) {
      anchor = k.id;
    } else {
      (removedAfter[anchor] ??= []).add(k);
    }
  }
  BlockDiff removedDiff(DocBlock k) => BlockDiff(change: BlockChange.removed, blockId: k.id, before: k, spans: k.text.isEmpty ? const [] : [DiffSpan(DiffOp.delete, k.text)]);

  final out = <BlockDiff>[for (final k in removedAfter[null] ?? const <DocBlock>[]) removedDiff(k)];
  for (final k in b.blocks) {
    final old = oldById[k.id];
    if (old == null) {
      out.add(BlockDiff(change: BlockChange.added, blockId: k.id, after: k, spans: k.text.isEmpty ? const [] : [DiffSpan(DiffOp.insert, k.text)]));
    } else {
      final same = old.text == k.text && old.kind == k.kind && old.done == k.done;
      out.add(BlockDiff(
        change: same ? BlockChange.unchanged : BlockChange.changed,
        blockId: k.id,
        before: old,
        after: k,
        spans: textDiff(old.text, k.text),
        kindChanged: old.kind != k.kind,
        doneChanged: old.done != k.done,
      ));
    }
    for (final r in removedAfter[k.id] ?? const <DocBlock>[]) {
      out.add(removedDiff(r));
    }
  }
  final oldOrder = [for (final k in a.blocks) if (newById.containsKey(k.id)) k.id];
  final newOrder = [for (final k in b.blocks) if (oldById.containsKey(k.id)) k.id];
  var reordered = false;
  for (var i = 0; i < oldOrder.length; i++) {
    if (oldOrder[i] != newOrder[i]) {
      reordered = true;
      break;
    }
  }
  return DocDiff(titleSpans: textDiff(a.title, b.title), titleChanged: a.title != b.title, blocks: out, reordered: reordered);
}
