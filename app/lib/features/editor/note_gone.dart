import '../../data/errors/err_code.dart';
import '../../data/repositories/note_documents_repository.dart';

/// Lỗi tải ghi chú là "không còn nữa" (đã xóa hoặc vào thùng rác ở nơi khác), không phải lỗi mạng/dữ liệu.
bool noteGone(Object error) => error is DocumentException && error.message == ErrCode.noteNotFoundDeleted.msg;
