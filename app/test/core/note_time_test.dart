import 'dart:ui' show Locale;

import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/note_text_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));
  // Nhãn tiếng Việt của [noteTimeOf] (giữ nguyên bảng kỳ vọng cũ).
  String fmt(DateTime at, DateTime now, String tz) => vi.noteTimeText(noteTimeOf(at, now, tz));
  const tz = 'Asia/Ho_Chi_Minh'; // UTC+7, không có giờ mùa hè
  // "Bây giờ" = Thứ Sáu 20/11/2026 15:00 giờ Việt Nam (08:00Z).
  final now = DateTime.utc(2026, 11, 20, 8);

  // (mô tả, thời điểm UTC, múi giờ, kỳ vọng)
  final cases = <(String, DateTime, String, String)>[
    ('cùng ngày, sáng', DateTime.utc(2026, 11, 20, 1, 5), tz, '08:05'),
    ('cùng ngày, ngay lúc này', now, tz, '15:00'),
    ('đầu ngày (00:00 giờ địa phương = 17:00Z hôm trước)', DateTime.utc(2026, 11, 19, 17), tz, '00:00'),
    ('hôm qua, cuối ngày (23:59 giờ địa phương)', DateTime.utc(2026, 11, 19, 16, 59), tz, 'Hôm qua'),
    ('hôm qua', DateTime.utc(2026, 11, 19, 3), tz, 'Hôm qua'),
    ('2 ngày trước = Thứ Tư', DateTime.utc(2026, 11, 18, 3), tz, 'T4'),
    ('3 ngày trước = Thứ Ba', DateTime.utc(2026, 11, 17, 3), tz, 'T3'),
    ('4 ngày trước = Thứ Hai', DateTime.utc(2026, 11, 16, 3), tz, 'T2'),
    ('5 ngày trước = Chủ nhật', DateTime.utc(2026, 11, 15, 3), tz, 'CN'),
    ('6 ngày trước = Thứ Bảy', DateTime.utc(2026, 11, 14, 3), tz, 'T7'),
    ('7 ngày trước: hiện ngày/tháng (tránh nhầm với cùng thứ tuần này)', DateTime.utc(2026, 11, 13, 3), tz, '13/11'),
    ('tháng trước', DateTime.utc(2026, 10, 20, 3), tz, '20/10'),
    ('năm trước: có cả năm', DateTime.utc(2025, 12, 31, 3), tz, '31/12/2025'),
    ('ngày/tháng một chữ số được đệm 0', DateTime.utc(2026, 3, 5, 3), tz, '05/03'),
    ('giờ một chữ số được đệm 0', DateTime.utc(2026, 11, 19, 20, 7), tz, '03:07'),
    ('qua nửa đêm theo múi giờ: 17:30Z ngày 19 đã là 00:30 ngày 20 ở Việt Nam (cùng ngày với "bây giờ")', DateTime.utc(2026, 11, 19, 17, 30), tz, '00:30'),
    ('cùng thời điểm nhưng múi giờ khác thì ngày khác (New York còn là sáng 20/11)', DateTime.utc(2026, 11, 20, 8), 'America/New_York', '03:00'),
    ('tương lai (đồng hồ lệch) cùng ngày vẫn hiện giờ', DateTime.utc(2026, 11, 20, 9), tz, '16:00'),
    ('tương lai ngày khác hiện ngày/tháng, không sập', DateTime.utc(2026, 11, 25, 9), tz, '25/11'),
  ];
  for (final (name, at, zone, want) in cases) {
    test(name, () => expect(fmt(at, now, zone), want));
  }

  test('"bây giờ" tính theo múi giờ của người xem, không theo múi giờ máy', () {
    // 00:30 ngày 21/11 ở Việt Nam; ghi chú sửa 23:00 ngày 20/11 ở Việt Nam → hôm qua.
    final late = DateTime.utc(2026, 11, 20, 17, 30);
    expect(fmt(DateTime.utc(2026, 11, 20, 16), late, 'Asia/Ho_Chi_Minh'), 'Hôm qua');
  });

  test('qua giờ mùa hè: ranh giới ngày vẫn theo giờ tường (New York 8/3/2026)', () {
    final n = DateTime.utc(2026, 3, 8, 16); // 12:00 EDT ngày 8/3
    expect(fmt(DateTime.utc(2026, 3, 7, 12), n, 'America/New_York'), 'Hôm qua');
    expect(fmt(DateTime.utc(2026, 3, 8, 5), n, 'America/New_York'), '00:00'); // 05:00Z = 00:00 EST
  });

  test('kết quả có kiểu: loại, chữ trung tính và thứ (không chứa chữ Việt)', () {
    NoteTime of(DateTime a) => noteTimeOf(a, now, tz);
    expect(of(DateTime.utc(2026, 11, 20, 1, 5)), const NoteTime(NoteTimeKind.clock, text: '08:05'));
    expect(of(DateTime.utc(2026, 11, 19, 3)), const NoteTime(NoteTimeKind.yesterday));
    expect(of(DateTime.utc(2026, 11, 18, 3)), const NoteTime(NoteTimeKind.weekday, weekday: DateTime.wednesday));
    expect(of(DateTime.utc(2026, 11, 15, 3)), const NoteTime(NoteTimeKind.weekday, weekday: DateTime.sunday));
    expect(of(DateTime.utc(2026, 11, 13, 3)), const NoteTime(NoteTimeKind.date, text: '13/11'));
    expect(of(DateTime.utc(2025, 12, 31, 3)), const NoteTime(NoteTimeKind.date, text: '31/12/2025'));
    expect(NoteTime.none.kind, NoteTimeKind.none);
    expect(const NoteTime(NoteTimeKind.clock, text: '08:05').hashCode, const NoteTime(NoteTimeKind.clock, text: '08:05').hashCode);
  });

  test('so sánh theo giá trị và có mô tả để gỡ lỗi', () {
    const a = NoteTime(NoteTimeKind.clock, text: '08:05');
    expect(a == const NoteTime(NoteTimeKind.clock, text: '08:06'), isFalse);
    expect(a == const NoteTime(NoteTimeKind.date, text: '08:05'), isFalse);
    expect(a == Object(), isFalse);
    expect(a.toString(), contains('08:05'));
  });
}
