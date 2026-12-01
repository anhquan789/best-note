import '../db/app_database.dart';
import '../db/note_record.dart';
import '../models/calendar_event.dart';
import '../models/day_task.dart';
import '../models/folder.dart';
import '../models/note_template.dart';
import '../models/tag.dart';

class ExportFormatException implements Exception {
  const ExportFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

class WorkspaceExport {
  WorkspaceExport({
    required this.workspaceName,
    required this.exportedAt,
    this.folders = const [],
    this.tags = const [],
    this.notes = const [],
    this.events = const [],
    this.tasks = const [],
    this.templates = const [],
  });
  final String workspaceName;
  final DateTime exportedAt;
  final List<Folder> folders;
  final List<Tag> tags;
  final List<NoteRecord> notes;
  final List<CalendarEvent> events;
  final List<DayTask> tasks;
  final List<NoteTemplate> templates;
}

String exportJson(WorkspaceExport e) => throw UnimplementedError();

WorkspaceExport importJson(String json) => throw UnimplementedError();

Future<WorkspaceExport> exportWorkspace(AppDatabase db, {required String workspaceName, required DateTime now}) => throw UnimplementedError();
