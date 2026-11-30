import '../db/app_database.dart';
import '../models/day_task.dart';
import '../repositories/tasks_repository.dart';

class DriftTasksRepository implements TasksRepository {
  DriftTasksRepository(this.db, {required this.timeZone});
  final AppDatabase db;
  final String Function() timeZone;

  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) => throw UnimplementedError();
  @override
  Future<DayTask> create(DayTask task) => throw UnimplementedError();
  @override
  Future<DayTask> update(DayTask task) => throw UnimplementedError();
}
