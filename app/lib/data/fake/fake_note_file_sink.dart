import 'dart:ui' show Rect;

import '../export/note_export.dart';
import '../export/note_file_sink.dart';

/// Ghi lại các tệp "được chia sẻ" (debug/test).
class FakeNoteFileSink implements NoteFileSink {
  FakeNoteFileSink({this.succeed = true});
  bool succeed;
  final shared = <ExportedNote>[];
  final origins = <Rect?>[];

  @override
  Future<bool> share(ExportedNote file, {Rect? origin}) async {
    origins.add(origin);
    if (succeed) shared.add(file);
    return succeed;
  }
}
