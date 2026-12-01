import '../db/app_database.dart';
import 'outbox_recorder.dart';

class RejectedChange {
  const RejectedChange({required this.opId, required this.title, required this.reason, required this.lines, required this.canKeepAsNote});
  final String opId, title, reason;
  final List<String> lines;
  final bool canKeepAsNote;
}

class RejectedResolver {
  RejectedResolver(this.db, {required this.recorder, required this.now, required this.newId});
  final AppDatabase db;
  final OutboxRecorder recorder;
  final DateTime Function() now;
  final String Function() newId;

  Future<RejectedChange?> load(String opId) => throw UnimplementedError();
  Future<String?> copyText(String opId) => throw UnimplementedError();
  Future<String?> keepAsNewNote(String opId) => throw UnimplementedError();
  Future<void> discard(String opId) => throw UnimplementedError();
}
