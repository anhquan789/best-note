import '../models/note_document.dart';

class MarkdownNote {
  const MarkdownNote(this.doc, this.tags);
  final NoteDocument doc;
  final List<String> tags;
}

String noteToMarkdown(NoteDocument doc, {List<String> tags = const []}) => throw UnimplementedError();

MarkdownNote markdownToNote(String md, {String id = ''}) => throw UnimplementedError();
