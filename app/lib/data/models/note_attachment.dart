/// Trạng thái tệp đính kèm: [local] = đã lưu trên máy, chờ tải lên khi có mạng; [failed] = tải lên thất bại (giữ lại, có thể thử lại);
/// [uploaded] = đã lên máy chủ. TODO(chờ chủ dự án): chuyển trạng thái theo kết quả tải lên Storage thật; hiện chỉ có [local] và [failed].
enum AttachmentStatus { local, failed, uploaded }

/// Một tệp đính kèm của ghi chú (WP-02). [localPath] rỗng nếu chưa có tệp thật trên máy (bản giả/debug).
class NoteAttachment {
  const NoteAttachment({required this.id, required this.noteId, required this.name, required this.sizeBytes, required this.addedBy, required this.addedAt, this.status = AttachmentStatus.local, this.localPath = ''});
  final String id, noteId, name, addedBy, localPath;
  final int sizeBytes;
  final AttachmentStatus status;

  /// UTC.
  final DateTime addedAt;

  NoteAttachment copyWith({AttachmentStatus? status}) => NoteAttachment(id: id, noteId: noteId, name: name, sizeBytes: sizeBytes, addedBy: addedBy, addedAt: addedAt, status: status ?? this.status, localPath: localPath);
}
