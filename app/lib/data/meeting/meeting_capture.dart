// Ghi nhanh quyết định và việc vào đúng khối của ghi chú họp (SCR-EVN-MEETING). Logic thuần, không sửa tài liệu gốc.
import '../models/note_document.dart';

const decisionHeading = 'Quyết định';
const tasksHeading = 'Việc cần làm';

NoteDocument addDecision(NoteDocument doc, String text, {required String Function() newId}) => throw UnimplementedError();

/// [assignee] tên người nhận (có thể rỗng), [due] ngày hạn (chỉ lấy ngày).
NoteDocument addMeetingTask(NoteDocument doc, String text, {String assignee = '', DateTime? due, required String Function() newId}) => throw UnimplementedError();
