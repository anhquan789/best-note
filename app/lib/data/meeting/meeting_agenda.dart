// Chương trình và tóm tắt buổi họp (SCR-EVN-MEETING). Logic thuần.
import '../models/note_document.dart';
import 'meeting_timer.dart';

const agendaHeading = 'Chương trình';
const summaryHeading = 'Tóm tắt buổi họp';
const defaultAgendaMinutes = 10;
const wholeMeetingMinutes = 60;

List<AgendaItem> parseAgenda(NoteDocument doc) => throw UnimplementedError();

/// Không có mục nào thì dùng một mục "cả buổi" mang tên ghi chú.
List<AgendaItem> agendaOrDefault(NoteDocument doc) => throw UnimplementedError();

String summaryText(String title, List<AgendaItem> items, List<Duration> spent, {int decisions = 0, int tasks = 0}) => throw UnimplementedError();

/// Ghi phần tóm tắt vào cuối ghi chú; đã có thì thay bản cũ (không nhân đôi).
NoteDocument appendSummary(NoteDocument doc, String summary, {required String Function() newId}) => throw UnimplementedError();
