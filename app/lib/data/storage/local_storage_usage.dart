import '../db/app_database.dart';

/// Số liệu dung lượng và số bản ghi trong DB trên máy này. Khung tạm cho test đỏ.
class LocalStorageUsage {
  const LocalStorageUsage({required this.dbBytes, required this.notes, required this.trashedNotes, required this.events, required this.tasks, required this.pendingChanges});
  final int dbBytes, notes, trashedNotes, events, tasks, pendingChanges;
}

Future<LocalStorageUsage> readLocalStorageUsage(AppDatabase db) async =>
    const LocalStorageUsage(dbBytes: 0, notes: 0, trashedNotes: 0, events: 0, tasks: 0, pendingChanges: 0);
