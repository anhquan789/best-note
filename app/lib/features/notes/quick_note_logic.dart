import '../../data/models/note_document.dart';

/// Logic thuần của Ghi chú nhanh (SCR-NOTE-QUICK, Gói WP-01).
class QuickStats {
  const QuickStats(this.chars, this.words);
  final int chars, words;
}

enum QuickToken { task, time, date, bullet }

const quickDefaultTitle = 'Ghi chú nhanh';
const quickTitleMax = 40;

QuickStats quickStats(String text) => throw UnimplementedError();

/// Dòng đầu không rỗng, tối đa [quickTitleMax] ký tự; rỗng → [quickDefaultTitle].
String quickTitle(String text) => throw UnimplementedError();

NoteDocument quickDocument(String text, String Function() newBlockId) => throw UnimplementedError();

/// Văn bản sau khi chèn [token] ở cuối: công việc/gạch đầu dòng xuống dòng nếu dòng cuối chưa rỗng.
String quickInsert(String text, QuickToken token, DateTime now) => throw UnimplementedError();
