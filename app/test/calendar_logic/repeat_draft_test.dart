import 'package:best_note/data/calendar/repeat_draft.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  final mon = d(2026, 11, 2); // thứ Hai
  RepeatDraft none([DateTime? s]) => RepeatDraft.none(s ?? mon);

  group('toRrule', () {
    test('không lặp → null', () => expect(none().toRrule(), isNull));
    test('hằng ngày, hằng tuần (đúng thứ của ngày bắt đầu), hằng tháng (đúng ngày trong tháng)', () {
      expect(none().withOption(RepeatOption.daily).toRrule(), 'FREQ=DAILY');
      expect(none().withOption(RepeatOption.weekly).toRrule(), 'FREQ=WEEKLY;BYDAY=MO');
      expect(none(d(2026, 11, 4)).withOption(RepeatOption.weekly).toRrule(), 'FREQ=WEEKLY;BYDAY=WE');
      expect(none().withOption(RepeatOption.monthly).toRrule(), 'FREQ=MONTHLY;BYMONTHDAY=2');
    });
    test('tùy chỉnh: mỗi 2 tuần thứ Hai và thứ Tư (chuẩn hóa thứ tự phần)', () {
      final x = none().withOption(RepeatOption.custom);
      expect((x.interval, x.unit), (2, RepeatUnit.weekly));
      expect(x.days, {1, 3});
      expect(x.toRrule(), 'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE');
    });
    test('chọn tùy chỉnh khi ngày bắt đầu không phải T2/T4: giữ đúng thứ của ngày bắt đầu', () {
      final x = none(d(2026, 11, 5)).withOption(RepeatOption.custom);
      expect(x.days, {4});
    });
    test('tùy chỉnh theo ngày/tháng, bỏ INTERVAL khi bằng 1', () {
      final c = none().withOption(RepeatOption.custom);
      expect(c.withUnit(RepeatUnit.daily).withInterval(3).toRrule(), 'FREQ=DAILY;INTERVAL=3');
      expect(c.withUnit(RepeatUnit.monthly).withInterval(1).toRrule(), 'FREQ=MONTHLY;BYMONTHDAY=2');
      expect(c.withUnit(RepeatUnit.monthly).withInterval(2).toRrule(), 'FREQ=MONTHLY;INTERVAL=2;BYMONTHDAY=2');
    });
    test('kết thúc: đến ngày (UNTIL kiểu ngày) và sau số lần (COUNT)', () {
      final w = none().withOption(RepeatOption.weekly);
      expect(w.withEnd(RepeatEnd.date).withEndDate(d(2026, 12, 31)).toRrule(), 'FREQ=WEEKLY;UNTIL=20261231;BYDAY=MO');
      expect(w.withEnd(RepeatEnd.count).withCount(5).toRrule(), 'FREQ=WEEKLY;COUNT=5;BYDAY=MO');
      expect(w.withEnd(RepeatEnd.never).toRrule(), 'FREQ=WEEKLY;BYDAY=MO');
    });
    test('không lặp thì bỏ qua phần kết thúc', () {
      expect(none().withEnd(RepeatEnd.count).toRrule(), isNull);
    });
  });

  group('kẹp giá trị', () {
    test('khoảng 1..30, số lần 2..99', () {
      final c = none().withOption(RepeatOption.custom);
      expect(c.withInterval(0).interval, 1);
      expect(c.withInterval(99).interval, 30);
      expect(none().withCount(1).count, 2);
      expect(none().withCount(500).count, 99);
    });
    test('không bỏ được ngày cuối cùng; bật/tắt các ngày khác', () {
      final c = none().withOption(RepeatOption.custom); // {1,3}
      expect(c.toggleDay(1).days, {3});
      expect(c.toggleDay(1).toggleDay(3).days, {3}, reason: 'giữ ít nhất một ngày');
      expect(c.toggleDay(5).days, {1, 3, 5});
    });
    test('ngày kết thúc không trước ngày bắt đầu', () {
      expect(none().withEndDate(d(2026, 10, 1)).endDate, mon);
    });
    test('ngày kết thúc mặc định là 31/12 của năm bắt đầu; số lần mặc định 10', () {
      expect(none().endDate, d(2026, 12, 31));
      expect(none().count, 10);
    });
    test('nhanh: +1 tháng, +3 tháng (kẹp cuối tháng, không tràn sang tháng sau), hết năm', () {
      expect(none(d(2026, 1, 31)).withEndQuick(EndQuick.month1).endDate, d(2026, 2, 28));
      expect(none(d(2026, 11, 30)).withEndQuick(EndQuick.month3).endDate, d(2027, 2, 28));
      expect(none(d(2026, 11, 2)).withEndQuick(EndQuick.month1).endDate, d(2026, 12, 2));
      expect(none(d(2026, 3, 5)).withEndQuick(EndQuick.yearEnd).endDate, d(2026, 12, 31));
    });
    test('đổi tùy chọn/đơn vị không làm hỏng giá trị khác', () {
      final x = none().withOption(RepeatOption.custom).withInterval(4).withEnd(RepeatEnd.count).withCount(7);
      final y = x.withUnit(RepeatUnit.daily);
      expect((y.interval, y.count, y.end), (4, 7, RepeatEnd.count));
    });
  });

  group('fromRule', () {
    test('null / rỗng → không lặp', () {
      expect(RepeatDraft.fromRule(null, mon).option, RepeatOption.none);
      expect(RepeatDraft.fromRule('  ', mon).option, RepeatOption.none);
    });
    test('suy ra tùy chọn nhanh và tùy chỉnh', () {
      expect(RepeatDraft.fromRule('FREQ=DAILY', mon).option, RepeatOption.daily);
      expect(RepeatDraft.fromRule('FREQ=DAILY;INTERVAL=3', mon).option, RepeatOption.custom);
      expect(RepeatDraft.fromRule('FREQ=WEEKLY;BYDAY=MO', mon).option, RepeatOption.weekly);
      expect(RepeatDraft.fromRule('FREQ=WEEKLY', mon).option, RepeatOption.weekly, reason: 'không BYDAY = thứ của ngày bắt đầu');
      expect(RepeatDraft.fromRule('FREQ=WEEKLY;BYDAY=TU', mon).option, RepeatOption.custom);
      expect(RepeatDraft.fromRule('FREQ=WEEKLY;BYDAY=MO,WE', mon).days, {1, 3});
      expect(RepeatDraft.fromRule('FREQ=MONTHLY;BYMONTHDAY=2', mon).option, RepeatOption.monthly);
      expect(RepeatDraft.fromRule('FREQ=MONTHLY', mon).option, RepeatOption.monthly);
    });
    test('hằng tuần mỗi 2 tuần cùng thứ của ngày bắt đầu vẫn là tùy chỉnh', () {
      final x = RepeatDraft.fromRule('FREQ=WEEKLY;INTERVAL=2;BYDAY=MO', mon);
      expect((x.option, x.interval), (RepeatOption.custom, 2));
    });
    test('đọc COUNT và UNTIL (ngày hoặc có giờ)', () {
      final c = RepeatDraft.fromRule('FREQ=DAILY;COUNT=7', mon);
      expect((c.end, c.count), (RepeatEnd.count, 7));
      final u = RepeatDraft.fromRule('FREQ=DAILY;UNTIL=20261231T165959Z', mon);
      expect((u.end, u.endDate), (RepeatEnd.date, d(2026, 12, 31)));
      expect(RepeatDraft.fromRule('FREQ=DAILY;UNTIL=20261231', mon).endDate, d(2026, 12, 31));
    });
    test('vòng đi-về: toRrule rồi fromRule giữ nguyên các lựa chọn', () {
      final cases = [
        none().withOption(RepeatOption.daily),
        none().withOption(RepeatOption.weekly).withEnd(RepeatEnd.count).withCount(12),
        none().withOption(RepeatOption.custom).withUnit(RepeatUnit.weekly).toggleDay(5).withInterval(3).withEnd(RepeatEnd.date).withEndDate(d(2027, 3, 1)),
        none().withOption(RepeatOption.monthly),
        none().withOption(RepeatOption.custom).withUnit(RepeatUnit.monthly).withInterval(2),
      ];
      for (final c in cases) {
        final back = RepeatDraft.fromRule(c.toRrule(), mon);
        expect(back.toRrule(), c.toRrule());
        expect((back.option, back.interval, back.end), (c.option, c.interval, c.end));
      }
    });
    test('luật không hỗ trợ (hằng năm, BYSETPOS, hỏng): giữ nguyên chuỗi gốc khi chưa chỉnh, chỉnh rồi thì dùng lựa chọn mới', () {
      for (final raw in ['FREQ=YEARLY', 'FREQ=MONTHLY;BYDAY=2TU', 'FREQ=MONTHLY;BYDAY=MO;BYSETPOS=-1', 'rác']) {
        final x = RepeatDraft.fromRule(raw, mon);
        expect(x.isRaw, isTrue, reason: raw);
        expect(x.toRrule(), raw);
        expect(x.withOption(RepeatOption.daily).toRrule(), 'FREQ=DAILY');
      }
    });
    test('hằng tháng theo ngày khác ngày bắt đầu → tùy chỉnh gốc (giữ nguyên)', () {
      expect(RepeatDraft.fromRule('FREQ=MONTHLY;BYMONTHDAY=15', mon).isRaw, isTrue);
    });
  });

  group('dirty (chỉ ghi lại luật khi người dùng thực sự đổi)', () {
    test('mới nạp từ luật (kể cả luật bị kẹp/chuẩn hóa) chưa dirty; none() chưa dirty', () {
      expect(RepeatDraft.none(mon).dirty, isFalse);
      expect(RepeatDraft.fromRule('FREQ=DAILY;COUNT=200', mon).dirty, isFalse);
      expect(RepeatDraft.fromRule('FREQ=DAILY;UNTIL=20261231T165959Z', mon).dirty, isFalse);
      expect(RepeatDraft.fromRule('FREQ=YEARLY', mon).dirty, isFalse);
      expect(RepeatDraft.fromRule(null, mon).dirty, isFalse);
    });
    test('mọi thao tác thay đổi đều làm dirty', () {
      final x = RepeatDraft.fromRule('FREQ=WEEKLY;BYDAY=MO,WE;INTERVAL=2', mon);
      expect(x.withOption(RepeatOption.daily).dirty, isTrue);
      expect(x.withUnit(RepeatUnit.daily).dirty, isTrue);
      expect(x.withInterval(3).dirty, isTrue);
      expect(x.toggleDay(5).dirty, isTrue);
      expect(x.withEnd(RepeatEnd.count).dirty, isTrue);
      expect(x.withEndDate(DateTime.utc(2027, 1, 1)).dirty, isTrue);
      expect(x.withEndQuick(EndQuick.month1).dirty, isTrue);
      expect(x.withCount(5).dirty, isTrue);
    });
    test('thao tác không có tác dụng (bỏ ngày cuối cùng) không làm dirty', () {
      final x = RepeatDraft.fromRule('FREQ=WEEKLY;BYDAY=MO', mon).withOption(RepeatOption.custom);
      expect(x.dirty, isTrue, reason: 'withOption đã đổi');
      final y = RepeatDraft.fromRule('FREQ=WEEKLY;INTERVAL=2;BYDAY=TU', mon);
      expect(y.toggleDay(2).dirty, isFalse, reason: 'giữ ít nhất một ngày → không đổi gì');
    });
  });

  group('nextOccurrences', () {
    test('hằng tuần: sáu thứ Hai liên tiếp', () {
      expect(none().withOption(RepeatOption.weekly).nextOccurrences(), [for (var i = 0; i < 6; i++) d(2026, 11, 2 + 7 * i)].toList());
    });
    test('tùy chỉnh 2 tuần T2+T4 bắt đầu thứ Hai', () {
      expect(none().withOption(RepeatOption.custom).nextOccurrences(limit: 4), [d(2026, 11, 2), d(2026, 11, 4), d(2026, 11, 16), d(2026, 11, 18)]);
    });
    test('COUNT giới hạn số lần; UNTIL cắt theo ngày (bao gồm ngày cuối)', () {
      expect(none().withOption(RepeatOption.daily).withEnd(RepeatEnd.count).withCount(3).nextOccurrences().length, 3);
      final u = none().withOption(RepeatOption.daily).withEnd(RepeatEnd.date).withEndDate(d(2026, 11, 4)).nextOccurrences();
      expect(u, [d(2026, 11, 2), d(2026, 11, 3), d(2026, 11, 4)]);
    });
    test('hằng tháng ngày 31 bỏ qua tháng không có ngày 31', () {
      expect(none(d(2026, 1, 31)).withOption(RepeatOption.monthly).nextOccurrences(limit: 4), [d(2026, 1, 31), d(2026, 3, 31), d(2026, 5, 31), d(2026, 7, 31)]);
    });
    test('không lặp: chỉ chính ngày bắt đầu', () => expect(none().nextOccurrences(), [mon]));
    test('luật gốc không hiểu được: danh sách rỗng, không sập', () {
      expect(RepeatDraft.fromRule('rác', mon).nextOccurrences(), isEmpty);
    });
  });
}
