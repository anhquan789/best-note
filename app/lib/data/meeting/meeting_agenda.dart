// Chương trình và tóm tắt buổi họp (SCR-EVN-MEETING). Logic thuần.
import '../models/note_document.dart';
import 'meeting_timer.dart';

const agendaHeading = 'Chương trình';
const summaryHeading = 'Tóm tắt buổi họp';
const defaultAgendaMinutes = 10;
const wholeMeetingMinutes = 60;

final _duration = RegExp(r"^(.+?)\s*(?:[—–\-·•,]\s*|\(\s*)?(\d{1,3})\s*(?:phút|p|')\s*\)?\s*$", unicode: true);

List<AgendaItem> parseAgenda(NoteDocument doc) {
  final h = doc.blocks.indexWhere((b) => b.kind == DocBlockKind.heading && b.text == agendaHeading);
  if (h < 0) return const [];
  final out = <AgendaItem>[];
  for (var i = h + 1; i < doc.blocks.length && doc.blocks[i].kind != DocBlockKind.heading; i++) {
    final b = doc.blocks[i];
    final text = b.text.trim();
    if (text.isEmpty) continue;
    var title = text;
    var minutes = defaultAgendaMinutes;
    final m = _duration.firstMatch(text);
    if (m != null) {
      final n = int.parse(m.group(2)!);
      if (n >= 1 && n <= 240) {
        title = m.group(1)!.trim();
        minutes = n;
      }
    }
    out.add(AgendaItem(id: b.id, title: title, planned: Duration(minutes: minutes)));
  }
  return out;
}

/// Không có mục nào thì dùng một mục "cả buổi" mang tên ghi chú.
List<AgendaItem> agendaOrDefault(NoteDocument doc) {
  final a = parseAgenda(doc);
  if (a.isNotEmpty) return a;
  final t = doc.title.trim();
  return [AgendaItem(id: 'whole', title: t.isEmpty ? 'Cuộc họp' : t, planned: const Duration(minutes: wholeMeetingMinutes))];
}

int _mins(Duration d) => (d.inSeconds / 60).round();

String summaryText(String title, List<AgendaItem> items, List<Duration> spent, {int decisions = 0, int tasks = 0}) {
  final total = spent.fold(Duration.zero, (a, b) => a + b);
  return [
    '$summaryHeading: $title',
    'Tổng thời gian: ${_mins(total)} phút',
    for (var i = 0; i < items.length; i++) _line(items[i], i < spent.length ? spent[i] : Duration.zero),
    'Quyết định: $decisions · Việc: $tasks',
  ].join('\n');
}

String _line(AgendaItem it, Duration spent) {
  final used = _mins(spent), plan = it.planned.inMinutes, over = used - plan;
  return '• ${it.title} — $used phút (kế hoạch $plan${over > 0 ? ', quá $over' : ''})';
}

/// Ghi phần tóm tắt vào cuối ghi chú; đã có thì thay bản cũ (không nhân đôi).
NoteDocument appendSummary(NoteDocument doc, String summary, {required String Function() newId}) {
  final bs = [...doc.blocks];
  final h = bs.indexWhere((b) => b.kind == DocBlockKind.heading && b.text == summaryHeading);
  if (h >= 0) {
    var end = h + 1;
    while (end < bs.length && bs[end].kind != DocBlockKind.heading) {
      end++;
    }
    bs.removeRange(h, end);
  }
  bs.add(DocBlock(id: newId(), kind: DocBlockKind.heading, text: summaryHeading));
  for (final line in summary.split('\n')) {
    bs.add(DocBlock(id: newId(), kind: DocBlockKind.paragraph, text: line));
  }
  return doc.copyWith(blocks: bs);
}
