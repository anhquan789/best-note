import '../../core/utils/calendar_dates.dart';
import '../models/note_document.dart';

/// Ghi chú hằng ngày (SCR-DAY-DAILY, Q168): một ghi chú thường (đi qua Drift, outbox và đồng bộ như `notes`) có **mã cố định theo ngày**,
/// nên mỗi không gian (mỗi DB) chỉ có đúng một ghi chú cho mỗi ngày; hai máy cùng tạo khi ngoại tuyến sẽ trùng mã và được gộp bằng cơ chế xung đột của ghi chú.
const dailyIdPrefix = 'daily-';

/// Số ký tự tối đa của đoạn xem trước ở ô trong lịch ngày.
const dailyPreviewMax = 120;

String dailyNoteId(DateTime day) => '$dailyIdPrefix${dateKey(day)}';

bool isDailyNoteId(String id) => dailyNoteDay(id) != null;

/// Ngày của mã ghi chú hằng ngày; null nếu không phải mã ghi chú hằng ngày.
DateTime? dailyNoteDay(String id) => id.startsWith(dailyIdPrefix) ? parseDateKey(id.substring(dailyIdPrefix.length)) : null;

/// Nội dung ghi chú dạng văn bản: mỗi khối một dòng; công việc có ô đánh dấu ☐/☑ (cùng quy ước với ghi nhanh).
String dailyNoteText(NoteDocument doc) => [
      for (final b in doc.blocks)
        switch (b.kind) {
          DocBlockKind.task => '${b.done ? '☑' : '☐'} ${b.text}',
          DocBlockKind.table => b.plainText,
          _ => b.text,
        },
    ].join('\n');

/// Văn bản → ghi chú: mỗi dòng một đoạn (giữ cả dòng trống để đọc lại ra đúng văn bản).
NoteDocument dailyDocument({required String id, required String title, required String text, required String Function() newBlockId, int revision = 0, String folderId = ''}) =>
    NoteDocument(id: id, title: title, folderId: folderId, revision: revision, blocks: [for (final line in text.split('\n')) DocBlock(id: newBlockId(), kind: DocBlockKind.paragraph, text: line)]);

/// Dòng đầu không rỗng, cắt ở [dailyPreviewMax] ký tự (theo ký tự Unicode, không chẻ cặp thay thế); rỗng nếu chưa viết gì.
String dailyPreview(String text) {
  final first = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).firstOrNull;
  if (first == null) return '';
  final runes = first.runes.toList();
  return runes.length <= dailyPreviewMax ? first : String.fromCharCodes(runes.take(dailyPreviewMax));
}

/// Mẫu theo ngày: nhãn ngày rồi bốn mục, mỗi mục một gạch đầu dòng trống.
String dailyTemplate(String dayLabel, {required String goals, required String done, required String blockers, required String tomorrow}) => '$dayLabel\n\n$goals\n- \n\n$done\n- \n\n$blockers\n- \n\n$tomorrow\n- ';

/// Chèn [template] lên đầu [current]; nội dung cũ giữ nguyên bên dưới.
String dailyInsertTemplate(String template, String current) => current.trim().isEmpty ? template : '$template\n\n$current';
