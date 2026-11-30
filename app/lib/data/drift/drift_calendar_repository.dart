import '../db/app_database.dart';
import '../models/calendar_event.dart';
import '../repositories/calendar_repository.dart';

class DriftCalendarRepository implements CalendarRepository {
  DriftCalendarRepository(this.db, {required this.timeZone});
  final AppDatabase db;
  final String Function() timeZone;

  @override
  Future<CalendarData> load(DateTime around) => throw UnimplementedError();
  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) => throw UnimplementedError();
  @override
  Future<CalendarEvent> updateEvent(CalendarEvent event) => throw UnimplementedError();
  @override
  Future<void> deleteEvent(String id, {required int revision}) => throw UnimplementedError();
}
