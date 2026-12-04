// Bình luận neo đoạn (WP-07 lát 1). Logic thuần: mô hình, neo vào khối, bình luận mồ côi khi đoạn bị xóa, thao tác và quyền. (KHUNG — chưa cài đặt.)
import '../../core/models/workspace_role.dart';
import '../models/note_document.dart';

const commentBodyMax = 2000;
const quoteMax = 80;

class Comment {
  const Comment({required this.id, required this.authorId, required this.body, required this.createdAt, this.editedAt, this.deleted = false});
  final String id, authorId, body;
  final DateTime createdAt;
  final DateTime? editedAt;
  final bool deleted;
}

class CommentThread {
  const CommentThread({required this.id, required this.noteId, required this.blockId, required this.quote, required this.createdAt, required this.comments, this.resolved = false, this.resolvedBy, this.resolvedAt});
  final String id, noteId, blockId, quote;
  final DateTime createdAt;
  final List<Comment> comments;
  final bool resolved;
  final String? resolvedBy;
  final DateTime? resolvedAt;
}

String? normalizeCommentBody(String? raw) => raw;

String quoteOf(DocBlock b) => '';

enum AnchorState { attached, orphan }

AnchorState anchorOf(CommentThread t, List<DocBlock> blocks) => AnchorState.orphan;

class BlockThreads {
  const BlockThreads(this.block, this.threads);
  final DocBlock block;
  final List<CommentThread> threads;
}

class CommentGroups {
  const CommentGroups({required this.blocks, required this.orphans});
  final List<BlockThreads> blocks;
  final List<CommentThread> orphans;
}

CommentGroups groupThreads(List<CommentThread> threads, List<DocBlock> blocks, {bool? resolved}) => const CommentGroups(blocks: [], orphans: []);

CommentThread? newThread({required String noteId, required DocBlock block, required String threadId, required String commentId, required String authorId, required String body, required DateTime now}) => null;

CommentThread? addReply(CommentThread t, {required String commentId, required String authorId, required String body, required DateTime now}) => null;

CommentThread setResolved(CommentThread t, bool resolved, {required String by, required DateTime now}) => t;

CommentThread? editComment(CommentThread t, String commentId, String body, {required DateTime now}) => null;

CommentThread? deleteComment(CommentThread t, String commentId) => null;

CommentThread reattach(CommentThread t, DocBlock block) => t;

bool canAddComment(WorkspaceRole r) => false;
bool canEditComment(WorkspaceRole r, Comment c, String meId) => false;
bool canDeleteComment(WorkspaceRole r, Comment c, String meId) => false;
bool canResolveThread(WorkspaceRole r) => false;
