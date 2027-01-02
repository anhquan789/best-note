import '../../l10n/formats.dart';
import '../../data/models/note_document.dart';

/// Logic thuần của Ghi chú nhanh (SCR-NOTE-QUICK, Gói WP-01).
class QuickStats {
  const QuickStats(this.chars, this.words);
  final int chars, words;
}

enum QuickToken { task, time, date, bullet }

const quickDefaultTitle = 'Ghi chú nhanh';
const quickTitleMax = 40;

QuickStats quickStats(String text) {
  final t = text.trim();
  return QuickStats(text.runes.length, t.isEmpty ? 0 : t.split(RegExp(r'\s+')).length);
}

/// Dòng đầu không rỗng, tối đa [quickTitleMax] ký tự; rỗng → [quickDefaultTitle].
String quickTitle(String text) {
  final first = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).firstOrNull;
  if (first == null) return quickDefaultTitle;
  final runes = first.runes.toList();
  return runes.length <= quickTitleMax ? first : String.fromCharCodes(runes.take(quickTitleMax));
}

NoteDocument quickDocument(String text, String Function() newBlockId) {
  final blocks = <DocBlock>[];
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final m = RegExp(r'^([☐☑])\s*(.*)$').firstMatch(line);
    if (m == null) {
      blocks.add(DocBlock(id: newBlockId(), kind: DocBlockKind.paragraph, text: line));
    } else if (m[2]!.isNotEmpty) {
      blocks.add(DocBlock(id: newBlockId(), kind: DocBlockKind.task, text: m[2]!, done: m[1] == '☑'));
    }
  }
  return NoteDocument(id: '', title: quickTitle(text), blocks: blocks);
}

/// Văn bản sau khi chèn [token] ở cuối: công việc/gạch đầu dòng xuống dòng nếu dòng cuối chưa rỗng.
String quickInsert(String text, QuickToken token, DateTime now, {String lang = 'vi'}) {
  final piece = switch (token) {
    QuickToken.task => '☐ ',
    QuickToken.bullet => '• ',
    QuickToken.time => '${formatClock(lang, now.hour, now.minute)} ',
    QuickToken.date => '${formatMonthDay(lang, now)} ',
  };
  final lineBreak = text.isNotEmpty && !text.endsWith('\n') && (token == QuickToken.task || token == QuickToken.bullet);
  return '$text${lineBreak ? '\n' : ''}$piece';
}
