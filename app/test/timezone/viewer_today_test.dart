import 'dart:io';

import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/meeting/event_note_series.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q320: hồ sơ đặt múi giờ khác máy thì "đã qua / sắp tới" theo đúng thời điểm thật và "hôm nay" theo người xem.
class _Tokyo extends ProfileTzNotifier {
  @override
  String? build() => 'Asia/Tokyo';
}

class _Calendar implements CalendarRepository {
  _Calendar(this.events);
  final List<CalendarEvent> events;

  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: events, from: DateTime(2026, 8, 1), to: DateTime(2027, 3, 1));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

CalendarEvent _weekly(String id, DateTime startUtc) => CalendarEvent.timed(id: id, title: 'Họp $id', startUtc: startUtc, endUtc: startUtc.add(const Duration(hours: 1)), tz: 'Asia/Tokyo', rrule: 'FREQ=WEEKLY');

Future<ProviderContainer> _container(List<CalendarEvent> events, DateTime now) async {
  final c = ProviderContainer(overrides: [
    profileTzProvider.overrideWith(_Tokyo.new),
    clockProvider.overrideWithValue(() => now),
    calendarRepositoryProvider.overrideWithValue(_Calendar(events)),
  ]);
  addTearDown(c.dispose);
  c.listen(calendarProvider, (_, _) {});
  await c.read(calendarProvider.future);
  return c;
}

void main() {
  test('chuỗi họp: buổi đã kết thúc từ hai giờ trước là "đã qua"', () async {
    // Bây giờ 03:00 UTC (12:00 Tokyo); buổi hôm nay 00:00–01:00 UTC đã xong.
    final c = await _container([_weekly('e', DateTime.utc(2026, 10, 28))], DateTime.utc(2026, 10, 28, 3));
    final links = c.listen(eventNotesProvider, (_, _) {});
    await c.read(eventNotesProvider.future);
    final sessions = c.read(seriesSessionsProvider('e'))!;
    final today = sessions.firstWhere((s) => s.startUtc == DateTime.utc(2026, 10, 28));
    expect(today.state, SessionState.held, reason: 'buổi đã xong');
    links.close();
  });

  test('số ngày cách hôm nay (Tìm kiếm) tính từ ngày của người xem', () async {
    // 20:00 UTC ngày 28 = 05:00 ngày 29 ở Tokyo.
    final day29 = CalendarEvent.allDay(id: 'a', title: 'Nghỉ', startDate: DateTime.utc(2026, 10, 29));
    final c = await _container([day29], DateTime.utc(2026, 10, 28, 20));
    final sub = c.listen(eventDaysAwayProvider, (_, _) {});
    await c.read(searchableEventsProvider.future);
    expect(c.read(eventDaysAwayProvider)['a'], 0);
    sub.close();
  });

  test('app/lib không lấy "ngày hôm nay" hay "bây giờ theo múi giờ" thẳng từ đồng hồ máy', () {
    // Tệp → lý do được dùng ngày của máy.
    const allowed = <String, String>{
      'lib/core/state/today.dart': 'DayNotifier theo dõi cả ngày máy lẫn ngày người xem',
      'lib/data/providers/export_providers.dart': 'ngày trong tên tệp xuất trên máy',
      'lib/data/providers/trash_providers.dart': 'thời hạn thùng rác tính theo thời điểm thật (không đổi)',
      'lib/data/providers/privacy_center_providers.dart': 'gửi báo lỗi: thời điểm thật, không phải ngày của người xem',
    };
    final date = RegExp(r'dayOf\(ref\.(read|watch)\(clockProvider\)|DateTime\((n|now)\.year, (n|now)\.month, (n|now)\.day|utcFromWall\([^;]*clockProvider|ref\.(read|watch)\(clockProvider\)\(\)\.year|(today|day:)[^;]*ref\.(read|watch)\(clockProvider\)\(\)|final now = ref\.read\(clockProvider\)\(\);$');
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final text = f.readAsStringSync();
      if (!text.contains('clockProvider') && !text.contains('watchToday')) continue;
      if (allowed.containsKey(f.path)) continue;
      final lines = text.split('\n');
      for (var i = 0; i < lines.length; i++) {
        if (!date.hasMatch(lines[i])) continue;
        // Được nếu giờ đã đổi sang người xem ngay trước đó.
        final near = lines.sublist(i < 4 ? 0 : i - 4, i + 1).join('\n');
        if (!near.contains('viewerWall(') && !near.contains('viewerNowProvider')) bad.add('${f.path}:${i + 1} ${lines[i].trim()}');
      }
    }
    expect(bad, isEmpty, reason: 'dùng viewerWall / watchViewerToday; so thời điểm thật thì dùng clock().toUtc()');
  });
}
