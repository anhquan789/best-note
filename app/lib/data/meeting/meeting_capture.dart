// Ghi nhanh quyết định và việc vào đúng khối của ghi chú họp (SCR-EVN-MEETING). Logic thuần, không sửa tài liệu gốc.
import '../models/note_document.dart';

const decisionHeading = 'Quyết định';
const tasksHeading = 'Việc cần làm';

int _heading(List<DocBlock> bs, String text) => bs.indexWhere((b) => b.kind == DocBlockKind.heading && b.text == text);

/// Hết phần của đề mục ở [at]: vị trí đề mục kế tiếp hoặc cuối tài liệu.
int _sectionEnd(List<DocBlock> bs, int at) {
  for (var i = at + 1; i < bs.length; i++) {
    if (bs[i].kind == DocBlockKind.heading) return i;
  }
  return bs.length;
}

NoteDocument addDecision(NoteDocument doc, String text, {required String Function() newId}) {
  final t = text.trim();
  if (t.isEmpty) return doc;
  final bs = [...doc.blocks];
  final para = DocBlock(id: newId(), kind: DocBlockKind.paragraph, text: t);
  final h = _heading(bs, decisionHeading);
  if (h >= 0) {
    bs.insert(_sectionEnd(bs, h), para);
  } else {
    final tasks = _heading(bs, tasksHeading);
    bs.insertAll(tasks >= 0 ? tasks : bs.length, [DocBlock(id: newId(), kind: DocBlockKind.heading, text: decisionHeading), para]);
  }
  return doc.copyWith(blocks: bs);
}

String _two(int n) => n.toString().padLeft(2, '0');

/// [assignee] tên người nhận (có thể rỗng), [due] ngày hạn (chỉ lấy ngày).
NoteDocument addMeetingTask(NoteDocument doc, String text, {String assignee = '', DateTime? due, required String Function() newId}) {
  final t = text.trim();
  if (t.isEmpty) return doc;
  final extra = [if (assignee.trim().isNotEmpty) '@${assignee.trim()}', if (due != null) 'hạn ${_two(due.day)}/${_two(due.month)}/${due.year}'];
  final line = extra.isEmpty ? t : '$t — ${extra.join(' · ')}';
  final bs = [...doc.blocks];
  final h = _heading(bs, tasksHeading);
  if (h < 0) {
    bs.addAll([DocBlock(id: newId(), kind: DocBlockKind.heading, text: tasksHeading), DocBlock(id: newId(), kind: DocBlockKind.task, text: line)]);
    return doc.copyWith(blocks: bs);
  }
  final end = _sectionEnd(bs, h);
  final last = end - 1;
  if (last > h && bs[last].kind == DocBlockKind.task && bs[last].text.trim().isEmpty) {
    bs[last] = bs[last].copyWith(text: line);
  } else {
    bs.insert(end, DocBlock(id: newId(), kind: DocBlockKind.task, text: line));
  }
  return doc.copyWith(blocks: bs);
}
