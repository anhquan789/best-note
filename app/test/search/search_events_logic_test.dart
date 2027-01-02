import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/features/search/search_logic.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';
CalendarEvent ev(String id, String title, {String location = '', String noteId = '', int day = 1}) => CalendarEvent.timed(id: id, title: title, startUtc: DateTime.utc(2026, 12, day, 2), endUtc: DateTime.utc(2026, 12, day, 3), tz: vn, location: location, noteId: noteId);

List<String> ids(List<EventHit> h) => [for (final x in h) x.event.id];

/// Q118: tìm sự kiện ở tab Sự kiện của SCR-SRCH-HOME (tiêu đề, địa điểm, tiêu đề ghi chú liên kết), bỏ dấu, không phân biệt hoa thường.
void main() {
  final events = [
    ev('a', 'Họp kế hoạch quý 4', location: 'Phòng Sen · 3F', day: 3),
    ev('b', 'Ăn trưa cùng khách', location: 'Quán Hà Nội', day: 2),
    ev('c', 'Retro sprint 12', day: 1),
    CalendarEvent.allDay(id: 'd', title: 'Hội thảo sản phẩm', startDate: DateTime.utc(2026, 12, 5), location: 'Đà Nẵng'),
    ev('e', '顧客インタビュー', location: 'Zoom', day: 4),
  ];

  test('truy vấn rỗng hoặc chỉ khoảng trắng: không có kết quả (màn hiện trạng thái "gõ để tìm")', () {
    expect(searchEvents(events, ''), isEmpty);
    expect(searchEvents(events, '   '), isEmpty);
  });

  test('tìm theo tiêu đề có dấu và không dấu, không phân biệt hoa thường', () {
    expect(ids(searchEvents(events, 'họp')), ['a']);
    expect(ids(searchEvents(events, 'HOP KE HOACH')), ['a']);
    expect(ids(searchEvents(events, 'an trua')), ['b']);
    expect(ids(searchEvents(events, 'hoi thao')), ['d'], reason: 'sự kiện cả ngày cũng tìm được');
  });

  test('tìm theo địa điểm, kể cả đ → d', () {
    expect(ids(searchEvents(events, 'phong sen')), ['a']);
    expect(ids(searchEvents(events, 'da nang')), ['d']);
    expect(ids(searchEvents(events, 'quán hà nội')), ['b']);
  });

  test('tiếng Nhật khớp một phần chuỗi', () {
    expect(ids(searchEvents(events, 'インタビュー')), ['e']);
  });

  test('nhiều từ khóa: mọi từ phải khớp (ở tiêu đề hoặc địa điểm)', () {
    expect(ids(searchEvents(events, 'hop sen')), ['a']);
    expect(searchEvents(events, 'hop zoom'), isEmpty);
  });

  test('không khớp thì rỗng; ký tự đặc biệt hiểu nghĩa đen', () {
    expect(searchEvents(events, 'khong-co-tu-nay'), isEmpty);
    expect(searchEvents(events, '.*'), isEmpty);
    expect(ids(searchEvents([ev('x', 'a(b) [c]')], '(b)')), ['x']);
  });

  test('tìm theo tiêu đề ghi chú liên kết với sự kiện', () {
    final withNote = [ev('n1', 'Họp tuần', noteId: 'note-9'), ev('n2', 'Họp khác')];
    expect(ids(searchEvents(withNote, 'ngan sach', noteTitles: {'note-9': 'Ngân sách quý 4'})), ['n1']);
    expect(searchEvents(withNote, 'ngan sach'), isEmpty, reason: 'không có bảng tiêu đề ghi chú thì không khớp');
  });

  test('xếp theo điểm (tiêu đề nặng hơn địa điểm), cùng điểm thì sự kiện sớm hơn trước', () {
    final list = [ev('loc', 'Gặp khách', location: 'Phòng họp A', day: 1), ev('title', 'Họp nhóm', day: 5), ev('title2', 'Họp tuần', day: 2)];
    expect(ids(searchEvents(list, 'họp')), ['title2', 'title', 'loc']);
  });

  test('khoảng tô sáng trỏ đúng vào tiêu đề và địa điểm; báo "đã bỏ dấu" khi gõ không dấu', () {
    final h = searchEvents(events, 'hop').single;
    expect(h.event.title.substring(h.titleRanges.first.$1, h.titleRanges.first.$2), 'Họp');
    expect(h.foldedMatch, isTrue);
    final h2 = searchEvents(events, 'phòng').single;
    expect(h2.event.location.substring(h2.locationRanges.first.$1, h2.locationRanges.first.$2), 'Phòng');
    expect(h2.foldedMatch, isFalse);
  });
}
