import '../db/app_database.dart';
import '../db/outbox_op.dart';
import 'note_merge.dart';
import 'outbox_recorder.dart';

class NoteConflict {
  const NoteConflict(this.op, this.merge);
  final OutboxOp op;
  final MergeResult merge;
}

class ConflictResolver {
  ConflictResolver(this.db, {required this.recorder, required this.now});
  final AppDatabase db;
  final OutboxRecorder recorder;
  final DateTime Function() now;

  Future<NoteConflict?> load(String opId) => throw UnimplementedError();
  Future<void> resolve(String opId, {Map<String, MergeChoice> choices = const {}, MergeChoice title = MergeChoice.both}) => throw UnimplementedError();
  Future<void> keepMine(String opId) => throw UnimplementedError();
  Future<void> keepTheirs(String opId) => throw UnimplementedError();
}
