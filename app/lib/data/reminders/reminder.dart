import '../models/calendar_event.dart';

class Reminder {
  const Reminder({required this.eventId, required this.title, required this.occurrenceStartUtc, required this.fireAtUtc, required this.minutesBefore, this.idOverride});
  final String eventId, title;
  final DateTime occurrenceStartUtc, fireAtUtc;
  final int minutesBefore;
  final String? idOverride;
  String get id => throw UnimplementedError();
}

List<Reminder> computeReminders(CalendarEvent e, {required int minutesBefore, required DateTime after, required String viewerTz, int max = 64, int horizonDays = 60}) => throw UnimplementedError();

List<Reminder> planReminders(List<CalendarEvent> events, {required int minutesBefore, required DateTime now, required String viewerTz, int limit = 60, int horizonDays = 60}) => throw UnimplementedError();
