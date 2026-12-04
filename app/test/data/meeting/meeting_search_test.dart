import 'package:best_note/data/meeting/meeting_marks.dart';
import 'package:best_note/data/meeting/meeting_search.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:flutter_test/flutter_test.dart';

final today = DateTime(2026, 12, 4);

MeetingNote note(String id, String title, String body, {int daysAgo = 1, List<String> people = const [], List<String> tags = const [], bool recurring = false, int hour = 9}) {
  final day = DateTime(today.year, today.month, today.day - daysAgo);
  final start = DateTime.utc(day.year, day.month, day.day, hour);
  final e = CalendarEvent.timed(id: id, title: title, startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'UTC', attendees: people);
  return MeetingNote(entry: MeetingEntry(event: e, day: day, noteId: 'note-$id', mark: MeetingMark.hasNote), title: title, body: body, tagIds: tags, recurring: recurring);
}

List<String> ids(List<MeetingHit> h) => [for (final x in h) x.note.entry.event.id];

/// SCR-MEET-FIND: tìm toàn văn trong ghi chú họp kèm bộ lọc.
void main() {
  final budget = note('budget', 'Họp ngân sách quý 1', 'Chốt ngân sách marketing 120 triệu. Kuma gửi báo giá.', daysAgo: 2, people: ['u1', 'u2'], tags: ['tài chính'], recurring: true);
  final beta = note('beta', 'Review bản beta', 'Danh sách lỗi cần sửa trước 15/12. Phân công Lan.', daysAgo: 8, people: ['u1', 'u3'], tags: ['sản phẩm']);
  final jp = note('jp', '顧客インタビューまとめ', '田中さん：オフラインでも使えることが最重要。', daysAgo: 20, people: ['u2'], tags: ['sản phẩm', 'khách hàng']);
  final all = [beta, jp, budget];

  group('tìm theo từ khóa', () {
    test('truy vấn rỗng trả mọi ghi chú, mới nhất trước', () {
      expect(ids(findMeetingNotes(all, query: '', today: today)), ['budget', 'beta', 'jp']);
      expect(ids(findMeetingNotes(all, query: '   ', today: today)), ['budget', 'beta', 'jp']);
    });

    test('không dấu khớp có dấu, không phân biệt hoa/thường', () {
      expect(ids(findMeetingNotes(all, query: 'NGAN SACH', today: today)), ['budget']);
      expect(ids(findMeetingNotes(all, query: 'loi', today: today)), ['beta']);
    });

    test('tiếng Nhật khớp theo chuỗi ký tự; toàn chiều khớp bán chiều', () {
      expect(ids(findMeetingNotes(all, query: 'オフライン', today: today)), ['jp']);
      expect(ids(findMeetingNotes([note('w', 'IT', 'ＩＴ')], query: 'it', today: today)), ['w']);
    });

    test('mọi từ phải có (ở tên hoặc nội dung): "kuma ngan sach" khớp, "kuma beta" thì không', () {
      expect(ids(findMeetingNotes(all, query: 'kuma ngan sach', today: today)), ['budget']);
      expect(findMeetingNotes(all, query: 'kuma beta', today: today), isEmpty);
    });

    test('từ nằm ở tên cũng khớp', () {
      expect(ids(findMeetingNotes(all, query: 'review', today: today)), ['beta']);
    });

    test('không có kết quả khi không khớp gì', () {
      expect(findMeetingNotes(all, query: 'zzz', today: today), isEmpty);
      expect(findMeetingNotes(const [], query: 'a', today: today), isEmpty);
    });

    test('khoảng khớp ở tên và đoạn trích đúng vị trí (đã dịch theo đoạn trích)', () {
      final h = findMeetingNotes(all, query: 'ngan sach', today: today).single;
      // Mỗi từ khóa được tô riêng: "ngan" và "sach".
      expect([for (final r in h.titleRanges) h.note.title.substring(r.$1, r.$2)], ['ngân', 'sách']);
      expect(h.snippetRanges, isNotEmpty);
      for (final r in h.snippetRanges) {
        expect(['ngân', 'sách'], contains(h.snippet.substring(r.$1, r.$2).toLowerCase()));
      }
    });

    test('không từ khóa: đoạn trích là phần đầu nội dung, không có khoảng tô', () {
      final h = findMeetingNotes([budget], query: '', today: today).single;
      expect(h.snippet, startsWith('Chốt ngân sách'));
      expect(h.snippetRanges, isEmpty);
      expect(h.titleRanges, isEmpty);
    });

    test('cùng ngày thì cuộc họp muộn hơn đứng trước', () {
      final a = note('a', 'Họp A', 'x', daysAgo: 1, hour: 8), b = note('b', 'Họp B', 'x', daysAgo: 1, hour: 14);
      expect(ids(findMeetingNotes([a, b], query: 'x', today: today)), ['b', 'a']);
    });
  });

  group('bộ lọc', () {
    test('count đếm điều kiện đang bật', () {
      expect(const MeetingFindFilters().count, 0);
      expect(const MeetingFindFilters(date: MeetingDateRange.last7, attendeeIds: {'u1', 'u2'}, tagIds: {'x'}, recurringOnly: true).count, 5);
    });

    test('thời gian: 7 ngày, 30 ngày, tuần trước (không gồm hôm nay), mọi lúc', () {
      final td = note('today', 'Hôm nay', 'x', daysAgo: 0), d7 = note('d7', 'Bảy', 'x', daysAgo: 7), d8 = note('d8', 'Tám', 'x', daysAgo: 8), d30 = note('d30', 'Ba mươi', 'x', daysAgo: 30), d31 = note('d31', 'Ba mốt', 'x', daysAgo: 31);
      final list = [td, d7, d8, d30, d31];
      List<String> f(MeetingDateRange r) => ids(findMeetingNotes(list, query: '', filters: MeetingFindFilters(date: r), today: today));
      expect(f(MeetingDateRange.any), ['today', 'd7', 'd8', 'd30', 'd31']);
      expect(f(MeetingDateRange.last7), ['today', 'd7']);
      expect(f(MeetingDateRange.last30), ['today', 'd7', 'd8', 'd30']);
      expect(f(MeetingDateRange.lastWeek), ['d7']);
    });

    test('cuộc họp sắp tới (có ghi chú) chỉ hiện ở "mọi lúc"', () {
      final future = note('f', 'Mai', 'x', daysAgo: -2);
      expect(ids(findMeetingNotes([future], query: '', today: today)), ['f']);
      expect(findMeetingNotes([future], query: '', filters: const MeetingFindFilters(date: MeetingDateRange.last30), today: today), isEmpty);
    });

    test('người tham dự: phải có MẶT CẢ những người đã chọn', () {
      expect(ids(findMeetingNotes(all, query: '', filters: const MeetingFindFilters(attendeeIds: {'u1'}), today: today)), ['budget', 'beta']);
      expect(ids(findMeetingNotes(all, query: '', filters: const MeetingFindFilters(attendeeIds: {'u1', 'u2'}), today: today)), ['budget']);
      expect(findMeetingNotes(all, query: '', filters: const MeetingFindFilters(attendeeIds: {'u1', 'u9'}), today: today), isEmpty);
    });

    test('thẻ: chỉ cần MỘT trong các thẻ đã chọn', () {
      expect(ids(findMeetingNotes(all, query: '', filters: const MeetingFindFilters(tagIds: {'sản phẩm'}), today: today)), ['beta', 'jp']);
      expect(ids(findMeetingNotes(all, query: '', filters: const MeetingFindFilters(tagIds: {'tài chính', 'khách hàng'}), today: today)), ['budget', 'jp']);
    });

    test('chỉ họp lặp', () {
      expect(ids(findMeetingNotes(all, query: '', filters: const MeetingFindFilters(recurringOnly: true), today: today)), ['budget']);
    });

    test('kết hợp từ khóa và nhiều bộ lọc', () {
      final f = const MeetingFindFilters(date: MeetingDateRange.last30, attendeeIds: {'u1'}, tagIds: {'sản phẩm'});
      expect(ids(findMeetingNotes(all, query: 'loi', filters: f, today: today)), ['beta']);
      expect(findMeetingNotes(all, query: 'ngan sach', filters: f, today: today), isEmpty);
    });

    test('copyWith đổi đúng trường và giữ trường còn lại', () {
      const base = MeetingFindFilters(date: MeetingDateRange.last7, attendeeIds: {'u1'}, tagIds: {'t'}, recurringOnly: true);
      final c = base.copyWith(date: MeetingDateRange.any);
      expect((c.date, c.recurringOnly), (MeetingDateRange.any, true));
      expect(c.attendeeIds, {'u1'});
      expect(c.tagIds, {'t'});
      expect(base.copyWith(recurringOnly: false).recurringOnly, isFalse);
    });
  });
}
