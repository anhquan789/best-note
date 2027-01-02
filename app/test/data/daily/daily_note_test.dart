import 'package:best_note/data/daily/daily_note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q168: ghi chú hằng ngày là một ghi chú thường có mã cố định theo ngày (một ghi chú cho mỗi ngày và mỗi không gian).
void main() {
  var n = 0;
  String bid() => 'b${n++}';
  setUp(() => n = 0);

  group('mã theo ngày', () {
    test('dailyNoteId theo ngày lịch, bỏ qua giờ', () {
      expect(dailyNoteId(DateTime(2026, 12, 21, 23, 59)), 'daily-2026-12-21');
      expect(dailyNoteId(DateTime(2026, 1, 5)), 'daily-2026-01-05');
    });

    test('nhận diện và đọc ngược mã', () {
      expect(isDailyNoteId('daily-2026-12-21'), isTrue);
      expect(isDailyNoteId('daily-xyz'), isFalse);
      expect(isDailyNoteId('n1'), isFalse);
      expect(dailyNoteDay('daily-2026-12-21'), DateTime(2026, 12, 21));
      expect(dailyNoteDay('n1'), isNull);
    });
  });

  group('văn bản ↔ khối', () {
    test('mỗi dòng một đoạn, dòng trống được giữ; đọc lại ra đúng văn bản', () {
      const text = 'Mục tiêu\n- chốt báo giá\n\nVướng mắc\n- ';
      final doc = dailyDocument(id: 'daily-2026-12-21', title: 'T', text: text, newBlockId: bid);
      expect(doc.id, 'daily-2026-12-21');
      expect(doc.title, 'T');
      expect(doc.blocks.length, 5);
      expect(doc.blocks.every((b) => b.kind == DocBlockKind.paragraph), isTrue);
      expect(dailyNoteText(doc), text);
    });

    test('văn bản rỗng → một đoạn rỗng (đọc lại vẫn rỗng)', () {
      final doc = dailyDocument(id: 'daily-2026-12-21', title: 'T', text: '', newBlockId: bid);
      expect(dailyNoteText(doc), '');
    });

    test('đọc ghi chú có khối công việc/tiêu đề: nối theo thứ tự, công việc có ô đánh dấu', () {
      const doc = NoteDocument(id: 'x', title: 't', blocks: [
        DocBlock(id: 'a', kind: DocBlockKind.heading, text: 'Tiêu đề'),
        DocBlock(id: 'b', kind: DocBlockKind.task, text: 'Gọi khách', done: true),
        DocBlock(id: 'c', kind: DocBlockKind.task, text: 'Gửi mail'),
      ]);
      expect(dailyNoteText(doc), 'Tiêu đề\n☑ Gọi khách\n☐ Gửi mail');
    });

    test('dòng đầu không rỗng làm đoạn xem trước, cắt ở 120 ký tự', () {
      expect(dailyPreview('\n\n  Dòng đầu  \nDòng hai'), 'Dòng đầu');
      expect(dailyPreview('   \n'), '');
      expect(dailyPreview('a' * 200).length, 120);
    });
  });

  group('mẫu theo ngày', () {
    test('ngày + bốn mục, mỗi mục có một gạch đầu dòng trống', () {
      final t = dailyTemplate('Thứ Hai, 21/12', goals: 'Mục tiêu hôm nay', done: 'Đã làm', blockers: 'Vướng mắc', tomorrow: 'Việc ngày mai');
      expect(t, 'Thứ Hai, 21/12\n\nMục tiêu hôm nay\n- \n\nĐã làm\n- \n\nVướng mắc\n- \n\nViệc ngày mai\n- ');
    });

    test('chèn mẫu vào ghi chú có sẵn: mẫu lên trên, nội dung cũ giữ nguyên bên dưới', () {
      expect(dailyInsertTemplate('Mẫu', 'Đã viết'), 'Mẫu\n\nĐã viết');
      expect(dailyInsertTemplate('Mẫu', ''), 'Mẫu');
      expect(dailyInsertTemplate('Mẫu', '  \n'), 'Mẫu');
    });
  });
}
