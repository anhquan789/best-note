// Vì sao không mở được ghi chú (SCR-EVN-OFFLINE, SCR-EVN-ACCESS). Logic thuần.
import '../repositories/note_documents_repository.dart';

enum EditorFailure { noAccess, notDownloaded, generic }

/// Phân loại lỗi mở ghi chú: không có quyền (máy chủ chặn) luôn là [EditorFailure.noAccess] dù đang ngoại tuyến; ngoại tuyến mà chưa có bản trên máy là
/// [EditorFailure.notDownloaded] (KHÔNG hiện ghi chú trống để tránh hiểu nhầm là chưa ai viết gì); còn lại là lỗi chung.
EditorFailure classifyEditorFailure(Object error, {required bool offline}) {
  if (isAccessDenied(error)) return EditorFailure.noAccess;
  return offline ? EditorFailure.notDownloaded : EditorFailure.generic;
}

/// Ghi chú của DocumentException dùng cho lỗi không phải quyền.
bool isAccessDenied(Object error) => error is DocumentException && error.noAccess;
