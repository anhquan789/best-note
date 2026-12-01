import '../../core/models/workspace_role.dart';
import '../db/note_record.dart';

enum NoteAction { pin, moveToFolder, editTags, duplicate, trash, share, export, restore, purge }

NoteRecord duplicateNote(NoteRecord src, {required String Function() newId, required DateTime now, required String actorId}) => throw UnimplementedError();
Set<NoteAction> availableNoteActions(WorkspaceRole role, {required bool trashed}) => throw UnimplementedError();
