// Bình luận neo đoạn (WP-07 lát 1). Logic thuần: mô hình, neo vào khối, bình luận mồ côi khi đoạn bị xóa, thao tác và quyền.
import '../../core/models/workspace_role.dart';
import '../models/note_document.dart';

const commentBodyMax = 2000;
const quoteMax = 80;

/// Một bình luận (hoặc trả lời). Xóa là xóa MỀM: giữ chỗ trong luồng, nội dung rỗng.
class Comment {
  const Comment({required this.id, required this.authorId, required this.body, required this.createdAt, this.editedAt, this.deleted = false});
  final String id, authorId, body;
  final DateTime createdAt;
  final DateTime? editedAt;
  final bool deleted;

  Comment copyWith({String? body, DateTime? editedAt, bool? deleted}) => Comment(id: id, authorId: authorId, body: body ?? this.body, createdAt: createdAt, editedAt: editedAt ?? this.editedAt, deleted: deleted ?? this.deleted);
}

/// Luồng bình luận neo vào MỘT khối (theo id khối, không theo nội dung) kèm trích dẫn chụp lúc tạo.
class CommentThread {
  const CommentThread({required this.id, required this.noteId, required this.blockId, required this.quote, required this.createdAt, required this.comments, this.resolved = false, this.resolvedBy, this.resolvedAt});
  final String id, noteId, blockId, quote;
  final DateTime createdAt;
  final List<Comment> comments;
  final bool resolved;
  final String? resolvedBy;
  final DateTime? resolvedAt;

  /// Mọi bình luận đã bị xóa: luồng không còn gì để hiện.
  bool get isEmpty => comments.every((c) => c.deleted);

  CommentThread copyWith({String? blockId, String? quote, List<Comment>? comments}) => CommentThread(id: id, noteId: noteId, blockId: blockId ?? this.blockId, quote: quote ?? this.quote, createdAt: createdAt, comments: comments ?? this.comments, resolved: resolved, resolvedBy: resolvedBy, resolvedAt: resolvedAt);
}

/// Chuẩn hóa nội dung bình luận: cắt khoảng trắng hai đầu, tối đa [commentBodyMax] ký tự (không cắt đôi cặp thay thế); rỗng → null.
String? normalizeCommentBody(String? raw) {
  final t = raw?.trim() ?? '';
  if (t.isEmpty) return null;
  final runes = t.runes.toList();
  return runes.length <= commentBodyMax ? t : String.fromCharCodes(runes.take(commentBodyMax)).trim();
}

/// Trích dẫn của khối để hiện ở luồng: chữ của khối (bảng: chữ các ô), gộp khoảng trắng, cắt còn [quoteMax] ký tự kèm "…".
String quoteOf(DocBlock b) {
  final t = b.plainText.replaceAll(RegExp(r'\s+'), ' ').trim();
  final runes = t.runes.toList();
  return runes.length <= quoteMax ? t : '${String.fromCharCodes(runes.take(quoteMax)).trimRight()}…';
}

enum AnchorState { attached, orphan }

/// Luồng còn gắn với khối nào đó của ghi chú ([attached]) hay đoạn gốc đã bị xóa ([orphan]). Neo theo id khối nên đi theo khối khi sửa chữ/đổi chỗ,
/// và tự gắn lại khi khối quay về (khôi phục bản cũ).
AnchorState anchorOf(CommentThread t, List<DocBlock> blocks) => blocks.any((b) => b.id == t.blockId) ? AnchorState.attached : AnchorState.orphan;

class BlockThreads {
  const BlockThreads(this.block, this.threads);
  final DocBlock block;
  final List<CommentThread> threads;
}

class CommentGroups {
  const CommentGroups({required this.blocks, required this.orphans});
  final List<BlockThreads> blocks;
  final List<CommentThread> orphans;

  int get total => blocks.fold(0, (n, b) => n + b.threads.length) + orphans.length;
}

int _order(CommentThread a, CommentThread b) {
  if (a.resolved != b.resolved) return a.resolved ? 1 : -1;
  final c = a.createdAt.compareTo(b.createdAt);
  return c != 0 ? c : a.id.compareTo(b.id);
}

/// Gom luồng theo khối (đúng thứ tự khối trong ghi chú; chỉ khối có luồng) và gom riêng luồng mồ côi. Trong khối: đang mở trước, đã xử lý sau, rồi theo thời gian.
/// Bỏ luồng mà mọi bình luận đã xóa. [resolved] lọc: false = đang mở, true = đã xử lý, null = tất cả.
CommentGroups groupThreads(List<CommentThread> threads, List<DocBlock> blocks, {bool? resolved}) {
  final shown = [for (final t in threads) if (!t.isEmpty && (resolved == null || t.resolved == resolved)) t];
  final byBlock = <String, List<CommentThread>>{};
  final orphans = <CommentThread>[];
  final ids = {for (final b in blocks) b.id};
  for (final t in shown) {
    if (ids.contains(t.blockId)) {
      (byBlock[t.blockId] ??= []).add(t);
    } else {
      orphans.add(t);
    }
  }
  return CommentGroups(
    blocks: [for (final b in blocks) if (byBlock[b.id] != null) BlockThreads(b, byBlock[b.id]!..sort(_order))],
    orphans: orphans..sort((a, b) {
      final c = a.createdAt.compareTo(b.createdAt);
      return c != 0 ? c : a.id.compareTo(b.id);
    }),
  );
}

CommentThread? newThread({required String noteId, required DocBlock block, required String threadId, required String commentId, required String authorId, required String body, required DateTime now}) {
  final text = normalizeCommentBody(body);
  if (text == null) return null;
  return CommentThread(id: threadId, noteId: noteId, blockId: block.id, quote: quoteOf(block), createdAt: now.toUtc(), comments: [Comment(id: commentId, authorId: authorId, body: text, createdAt: now.toUtc())]);
}

/// Thêm một trả lời vào cuối luồng; null nếu nội dung trống. Không sửa [t].
CommentThread? addReply(CommentThread t, {required String commentId, required String authorId, required String body, required DateTime now}) {
  final text = normalizeCommentBody(body);
  if (text == null) return null;
  return t.copyWith(comments: [...t.comments, Comment(id: commentId, authorId: authorId, body: text, createdAt: now.toUtc())]);
}

/// Đánh dấu đã xử lý (ghi người và thời điểm) hoặc mở lại (xóa dấu).
CommentThread setResolved(CommentThread t, bool resolved, {required String by, required DateTime now}) => CommentThread(
      id: t.id,
      noteId: t.noteId,
      blockId: t.blockId,
      quote: t.quote,
      createdAt: t.createdAt,
      comments: t.comments,
      resolved: resolved,
      resolvedBy: resolved ? by : null,
      resolvedAt: resolved ? now.toUtc() : null,
    );

/// Sửa nội dung một bình luận (ghi giờ sửa). Null nếu không có bình luận đó, đã xóa, hoặc nội dung trống.
CommentThread? editComment(CommentThread t, String commentId, String body, {required DateTime now}) {
  final text = normalizeCommentBody(body);
  final i = t.comments.indexWhere((c) => c.id == commentId);
  if (text == null || i < 0 || t.comments[i].deleted) return null;
  final list = [...t.comments];
  list[i] = list[i].copyWith(body: text, editedAt: now.toUtc());
  return t.copyWith(comments: list);
}

/// Xóa mềm một bình luận: giữ chỗ trong luồng, xóa nội dung. Null nếu không có bình luận đó.
CommentThread? deleteComment(CommentThread t, String commentId) {
  final i = t.comments.indexWhere((c) => c.id == commentId);
  if (i < 0) return null;
  final list = [...t.comments];
  list[i] = Comment(id: list[i].id, authorId: list[i].authorId, body: '', createdAt: list[i].createdAt, editedAt: list[i].editedAt, deleted: true);
  return t.copyWith(comments: list);
}

/// Gắn lại luồng vào [block] (cập nhật trích dẫn), giữ nguyên các bình luận.
CommentThread reattach(CommentThread t, DocBlock block) => t.copyWith(blockId: block.id, quote: quoteOf(block));

bool canAddComment(WorkspaceRole r) => r != WorkspaceRole.viewer;
bool canResolveThread(WorkspaceRole r) => r != WorkspaceRole.viewer;
bool canEditComment(WorkspaceRole r, Comment c, String meId) => canAddComment(r) && !c.deleted && c.authorId == meId;
bool canDeleteComment(WorkspaceRole r, Comment c, String meId) => canEditComment(r, c, meId);
