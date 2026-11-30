import 'package:best_note/core/utils/quick_parse.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void check(String input, {String? title, int? day, int? weekday, int? start}) {
    final p = parseQuick(input);
    expect(p.title, title ?? p.title, reason: 'title của "$input"');
    expect(p.dayOffset, day, reason: 'dayOffset của "$input"');
    expect(p.weekday, weekday, reason: 'weekday của "$input"');
    expect(p.startMinutes, start, reason: 'start của "$input"');
  }

  group('tiếng Việt', () {
    test('ví dụ của prototype', () => check('Họp 3pm mai', title: 'Họp', day: 1, start: 15 * 60));
    test('giờ kiểu 14h30 và hôm nay', () => check('Review thiết kế 14h30 hôm nay', title: 'Review thiết kế', day: 0, start: 14 * 60 + 30));
    test('thứ trong tuần và 12h', () => check('Ăn trưa thứ Sáu 12h', title: 'Ăn trưa', weekday: 5, start: 12 * 60));
    test('buổi trong ngày: 3 giờ chiều = 15:00, 9 giờ sáng = 09:00', () {
      check('Họp 3 giờ chiều', title: 'Họp', start: 15 * 60);
      check('Họp 9h sáng', title: 'Họp', start: 9 * 60);
      check('Cơm 7h tối', title: 'Cơm', start: 19 * 60);
    });
    test('ngày kia / mốt', () {
      check('Nộp báo cáo ngày kia 10h', title: 'Nộp báo cáo', day: 2, start: 600);
      check('Đi chơi mốt', title: 'Đi chơi', day: 2);
    });
    test('"mai" chữ thường mới là ngày mai; tên riêng "Mai" giữ nguyên trong tên', () {
      check('Họp mai', title: 'Họp', day: 1);
      check('Gặp Mai Linh', title: 'Gặp Mai Linh');
    });
  });

  group('English', () {
    test('3:30pm tomorrow', () => check('Team sync 3:30pm tomorrow', title: 'Team sync', day: 1, start: 15 * 60 + 30));
    test('12am là 00:00, 12pm là 12:00', () {
      check('Reset 12am', title: 'Reset', start: 0);
      check('Lunch 12pm', title: 'Lunch', start: 12 * 60);
    });
    test('weekday', () => check('Lunch Friday 12:30', title: 'Lunch', weekday: 5, start: 12 * 60 + 30));
    test('am/pm không có khoảng trắng và có khoảng trắng', () {
      check('Call 9 am', title: 'Call', start: 9 * 60);
      check('Call 9am', title: 'Call', start: 9 * 60);
    });
  });

  group('日本語', () {
    test('明日15時 会議', () => check('明日15時 会議', title: '会議', day: 1, start: 15 * 60));
    test('15時30分と曜日', () => check('金曜日 15時30分 ランチ', title: 'ランチ', weekday: 5, start: 15 * 60 + 30));
    test('今日', () => check('今日 14:30 レビュー', title: 'レビュー', day: 0, start: 14 * 60 + 30));
  });

  group('không hiểu thì giữ nguyên làm tên', () {
    test('số không có dấu hiệu giờ', () {
      check('Sprint 12', title: 'Sprint 12');
      check('Họp 3', title: 'Họp 3');
      check('Phiên bản 2.5 ra mắt', title: 'Phiên bản 2.5 ra mắt');
    });
    test('giờ không hợp lệ không bị coi là giờ', () {
      check('Họp 25h', title: 'Họp 25h');
      check('Họp 10:75', title: 'Họp 10:75');
    });
    test('ngày tháng 12/10 không bị nhầm thành giờ', () => check('Hạn 12/10', title: 'Hạn 12/10'));
    test('rỗng và chỉ có ngày giờ cho tên rỗng', () {
      check('', title: '');
      check('mai 3pm', title: '', day: 1, start: 15 * 60);
    });
    test('khoảng trắng và dấu thừa được dọn', () => check('  Họp,  3pm  mai  ', title: 'Họp', day: 1, start: 15 * 60));
  });

  group('đơn vị giờ Latin phải đứng riêng (không là đầu một từ)', () {
    test('chữ bắt đầu bằng h/am/pm không bị coi là giờ', () {
      check('2 hours review', title: '2 hours review');
      check('Sprint 3 hotfix', title: 'Sprint 3 hotfix');
      check('Phase 2 high school', title: 'Phase 2 high school');
      check('Q4 amazing review', title: 'Q4 amazing review');
      check('3 pmo', title: '3 pmo');
      check('5 hrs', title: '5 hrs');
      check('Họp 2 họp nhóm', title: 'Họp 2 họp nhóm');
    });
    test('các ca hợp lệ vẫn hiểu đúng', () {
      check('Họp 2h', title: 'Họp', start: 120);
      check('Họp 2 h', title: 'Họp', start: 120);
      check('Họp 14h30', title: 'Họp', start: 14 * 60 + 30);
      check('Họp 3pm', title: 'Họp', start: 15 * 60);
      check('Họp 3 PM', title: 'Họp', start: 15 * 60);
      check('Họp 3:30 pm review', title: 'Họp review', start: 15 * 60 + 30);
      check('Họp 12 giờ', title: 'Họp', start: 12 * 60);
      check('会議 15時', title: '会議', start: 15 * 60);
      check('2h review', title: 'review', start: 120);
      check('Call 9am sharp', title: 'Call sharp', start: 9 * 60);
    });
    test('đơn vị đứng cuối câu hoặc trước dấu câu', () {
      check('Họp lúc 9h.', title: 'Họp lúc', start: 9 * 60);
      check('Họp (3pm)', start: 15 * 60);
    });
  });

  test('daysUntilWeekday: hôm nay tính nếu trùng thứ, sau đó tính tới tuần kế', () {
    final monday = DateTime(2026, 10, 26);
    expect(daysUntilWeekday(monday, 1), 0);
    expect(daysUntilWeekday(monday, 5), 4);
    expect(daysUntilWeekday(monday, 7), 6);
    expect(daysUntilWeekday(DateTime(2026, 10, 30), 1), 3);
  });
}
