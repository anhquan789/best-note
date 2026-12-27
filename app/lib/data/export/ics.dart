import 'dart:convert';

import '../../core/utils/zoned_time.dart';
import '../models/calendar_event.dart';

const _uidSuffix = '@best-note';
const _tzProp = 'X-BEST-NOTE-TZ';

String _two(int n) => n.toString().padLeft(2, '0');
String _date(DateTime d) => '${d.year.toString().padLeft(4, '0')}${_two(d.month)}${_two(d.day)}';
String _local(DateTime d) => '${_date(d)}T${_two(d.hour)}${_two(d.minute)}${_two(d.second)}';
String _utc(DateTime d) => '${_local(d.toUtc())}Z';

String _escape(String s) => s.replaceAll('\\', r'\\').replaceAll(';', r'\;').replaceAll(',', r'\,').replaceAll(RegExp(r'\r\n|\r|\n'), r'\n');

String _unescape(String s) {
  final sb = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (c == r'\' && i + 1 < s.length) {
      final n = s[++i];
      sb.write(n == 'n' || n == 'N' ? '\n' : n);
    } else {
      sb.write(c);
    }
  }
  return sb.toString();
}

/// Gập dòng theo RFC 5545: tối đa 75 byte UTF-8 mỗi dòng (dòng nối tiếp bắt đầu bằng một khoảng trắng), không cắt giữa ký tự.
List<String> _fold(String line) {
  final out = <String>[];
  var cur = StringBuffer();
  var bytes = 0;
  var limit = 75;
  for (final r in line.runes) {
    final ch = String.fromCharCode(r);
    final n = utf8.encode(ch).length;
    if (bytes + n > limit) {
      out.add(cur.toString());
      cur = StringBuffer(' ');
      bytes = 1;
      limit = 75;
    }
    cur.write(ch);
    bytes += n;
  }
  out.add(cur.toString());
  return out;
}

/// (tham số, giá trị) của một thời điểm có giờ: theo TZID nếu giờ tường khứ hồi đúng, ngược lại UTC (giờ mơ hồ khi lùi giờ, múi giờ lạ).
(String, String) _timed(DateTime utc, String tz) {
  try {
    final wall = wallTime(utc, tz);
    if (isKnownZone(tz) && utcFromWall(wall, tz).isAtSameMomentAs(utc)) return (';TZID=$tz', _local(wall));
  } catch (_) {}
  return ('', _utc(utc));
}

/// Xuất sự kiện sang iCalendar (.ics). Sự kiện có giờ dùng `TZID` (giờ tường theo múi giờ sự kiện nên chuỗi lặp giữ đúng giờ qua giờ mùa hè; không kèm VTIMEZONE,
/// các ứng dụng lịch hiện đại hiểu tên múi giờ IANA); giờ mơ hồ/múi giờ lạ chuyển sang UTC kèm `X-BEST-NOTE-TZ` để đọc lại không mất múi giờ.
/// Cả ngày dùng `VALUE=DATE` và `DTEND` là ngày SAU ngày cuối.
String eventsToIcs(List<CalendarEvent> events, {required DateTime now, String prodId = '-//best-note//vi//EN'}) {
  final lines = <String>['BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:$prodId', 'CALSCALE:GREGORIAN'];
  for (final e in events) {
    lines
      ..add('BEGIN:VEVENT')
      ..add('UID:${e.id}$_uidSuffix')
      ..add('DTSTAMP:${_utc(now)}');
    if (e.allDay) {
      lines
        ..add('DTSTART;VALUE=DATE:${_date(e.startDate!)}')
        ..add('DTEND;VALUE=DATE:${_date(e.endDate!.add(const Duration(days: 1)))}');
    } else {
      final s = _timed(e.startUtc!, e.tz!), en = _timed(e.endUtc!, e.tz!);
      lines
        ..add('DTSTART${s.$1}:${s.$2}')
        ..add('DTEND${en.$1}:${en.$2}');
      if (s.$1.isEmpty || en.$1.isEmpty) lines.add('$_tzProp:${e.tz}');
    }
    lines.add('SUMMARY:${_escape(e.title)}');
    if (e.isRecurring) lines.add('RRULE:${e.rrule}');
    if (e.exdates.isNotEmpty) {
      if (e.allDay) {
        lines.add('EXDATE;VALUE=DATE:${e.exdates.map(_date).join(',')}');
      } else {
        final withTz = <String>[], inUtc = <String>[];
        for (final x in e.exdates) {
          final (p, v) = _timed(x, e.tz!);
          (p.isEmpty ? inUtc : withTz).add(v);
        }
        if (withTz.isNotEmpty) lines.add('EXDATE;TZID=${e.tz}:${withTz.join(',')}');
        if (inUtc.isNotEmpty) lines.add('EXDATE:${inUtc.join(',')}');
      }
    }
    lines.add('END:VEVENT');
  }
  lines.add('END:VCALENDAR');
  return '${[for (final l in lines) ..._fold(l)].join('\r\n')}\r\n';
}

class _Prop {
  _Prop(this.params, this.value);
  final Map<String, String> params;
  final String value;
}

int _fnv(String s) {
  var h = 0x811c9dc5;
  for (final b in utf8.encode(s)) {
    h = ((h ^ b) * 0x01000193) & 0xffffffff;
  }
  return h;
}

_Prop? _parseLine(String line) {
  var inQuote = false;
  int? colon;
  for (var i = 0; i < line.length; i++) {
    final c = line[i];
    if (c == '"') inQuote = !inQuote;
    if (c == ':' && !inQuote) {
      colon = i;
      break;
    }
  }
  if (colon == null) return null;
  final head = line.substring(0, colon), value = line.substring(colon + 1);
  final parts = <String>[];
  var start = 0;
  inQuote = false;
  for (var i = 0; i < head.length; i++) {
    if (head[i] == '"') inQuote = !inQuote;
    if (head[i] == ';' && !inQuote) {
      parts.add(head.substring(start, i));
      start = i + 1;
    }
  }
  parts.add(head.substring(start));
  final params = <String, String>{};
  for (final p in parts.skip(1)) {
    final eq = p.indexOf('=');
    if (eq > 0) params[p.substring(0, eq).toUpperCase()] = p.substring(eq + 1).replaceAll('"', '');
  }
  return _Prop(params, value)..params['\$name'] = parts.first.toUpperCase();
}

DateTime _parseDate(String v) => DateTime.utc(int.parse(v.substring(0, 4)), int.parse(v.substring(4, 6)), int.parse(v.substring(6, 8)));

/// (thời điểm UTC, múi giờ suy ra) từ một giá trị thời gian có giờ.
(DateTime, String?) _parseDateTime(_Prop p, String v) {
  if (v.length < 15 || v[8] != 'T') throw const FormatException('không phải ngày giờ');
  final wall = DateTime(int.parse(v.substring(0, 4)), int.parse(v.substring(4, 6)), int.parse(v.substring(6, 8)), int.parse(v.substring(9, 11)), int.parse(v.substring(11, 13)), int.parse(v.substring(13, 15)));
  if (v.endsWith('Z')) return (DateTime.utc(wall.year, wall.month, wall.day, wall.hour, wall.minute, wall.second), null);
  final tz = p.params['TZID'];
  if (tz == null) return (DateTime.utc(wall.year, wall.month, wall.day, wall.hour, wall.minute, wall.second), null); // giờ trôi nổi: coi là UTC
  try {
    return (utcFromWall(wall, tz), tz);
  } catch (_) {
    return (DateTime.utc(wall.year, wall.month, wall.day, wall.hour, wall.minute, wall.second), null);
  }
}

bool _isDateValue(_Prop p) => p.params['VALUE'] == 'DATE' || (p.value.length == 8 && !p.value.contains('T'));

/// Đọc iCalendar (do [eventsToIcs] sinh ra hoặc từ ứng dụng khác). Khoan dung: LF hay CRLF, dòng nối tiếp, thuộc tính lạ bị bỏ qua,
/// VEVENT thiếu/hỏng DTSTART bị bỏ qua (các sự kiện khác vẫn đọc được), không có UID thì sinh id ổn định.
List<CalendarEvent> icsToEvents(String ics) {
  final unfolded = <String>[];
  for (final raw in ics.split(RegExp(r'\r\n|\r|\n'))) {
    if ((raw.startsWith(' ') || raw.startsWith('\t')) && unfolded.isNotEmpty) {
      unfolded[unfolded.length - 1] += raw.substring(1);
    } else {
      unfolded.add(raw);
    }
  }
  final out = <CalendarEvent>[];
  List<_Prop>? cur;
  for (final line in unfolded) {
    final up = line.trim().toUpperCase();
    if (up == 'BEGIN:VEVENT') {
      cur = [];
    } else if (up == 'END:VEVENT') {
      if (cur != null) {
        final e = _toEvent(cur, out.length);
        if (e != null) out.add(e);
      }
      cur = null;
    } else if (cur != null) {
      final p = _parseLine(line);
      if (p != null) cur.add(p);
    }
  }
  return out;
}

CalendarEvent? _toEvent(List<_Prop> props, int index) {
  _Prop? first(String name) => props.where((p) => p.params['\$name'] == name).firstOrNull;
  final start = first('DTSTART');
  if (start == null) return null;
  final summary = _unescape(first('SUMMARY')?.value ?? '');
  var id = first('UID')?.value.trim() ?? '';
  if (id.endsWith(_uidSuffix)) id = id.substring(0, id.length - _uidSuffix.length);
  if (id.isEmpty) id = 'ics-${_fnv('${start.value}|$summary').toRadixString(16)}';
  final rrule = first('RRULE')?.value;
  try {
    if (_isDateValue(start)) {
      final s = _parseDate(start.value);
      final endProp = first('DTEND');
      var end = endProp == null ? s : _parseDate(endProp.value).subtract(const Duration(days: 1));
      if (end.isBefore(s)) end = s;
      final ex = [for (final p in props.where((p) => p.params['\$name'] == 'EXDATE')) for (final v in p.value.split(',')) if (v.trim().length >= 8) _parseDate(v.trim())];
      return CalendarEvent.allDay(id: id, title: summary, startDate: s, endDate: end, rrule: rrule, exdates: ex);
    }
    final (s, tzFromStart) = _parseDateTime(start, start.value.trim());
    final endProp = first('DTEND');
    var e = endProp == null ? s : _parseDateTime(endProp, endProp.value.trim()).$1;
    if (e.isBefore(s)) e = s;
    final tz = tzFromStart ?? first(_tzProp)?.value.trim() ?? 'UTC';
    final ex = <DateTime>[];
    for (final p in props.where((p) => p.params['\$name'] == 'EXDATE')) {
      for (final v in p.value.split(',')) {
        if (v.trim().isNotEmpty) ex.add(_parseDateTime(p, v.trim()).$1);
      }
    }
    return CalendarEvent.timed(id: id, title: summary, startUtc: s, endUtc: e, tz: tz, rrule: rrule, exdates: ex);
  } on FormatException {
    return null;
  } on RangeError {
    return null;
  }
}
