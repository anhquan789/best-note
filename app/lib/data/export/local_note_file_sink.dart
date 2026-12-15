import 'dart:io';
import 'dart:typed_data';

import '../errors/err_code.dart';
import 'file_share_gateway.dart';
import 'note_export.dart';
import 'note_file_sink.dart';
import 'safe_file_name.dart';

typedef TempDirProvider = Future<Directory> Function();
typedef FileWriter = Future<void> Function(File file, Uint8List bytes);

Future<void> _defaultWriter(File f, Uint8List bytes) => f.writeAsBytes(bytes, flush: true);

/// Nơi chia sẻ tệp xuất cho bản release: ghi tệp vào một thư mục tạm RIÊNG của mỗi lần chia sẻ (tên an toàn, hai lần cùng tên không đè nhau),
/// mở bảng chia sẻ/lưu của hệ điều hành, rồi xóa thư mục tạm (không để nội dung ghi chú nằm lại trên máy).
/// Ghi theo kiểu `.part` rồi đổi tên nên không bao giờ chia sẻ tệp dở; lỗi ghi/chia sẻ → [ExportFileException] (mã `exportWriteFailed`).
class LocalNoteFileSink implements NoteFileSink {
  LocalNoteFileSink(this.gateway, {required this.tempDir, this.writer = _defaultWriter});
  final FileShareGateway gateway;
  final TempDirProvider tempDir;
  final FileWriter writer;

  @override
  Future<bool> share(ExportedNote file) async {
    Directory? work;
    try {
      final base = await tempDir();
      work = await base.createTemp('export_');
      final name = safeExportFileName(file.fileName);
      final part = File('${work.path}${Platform.pathSeparator}$name.part');
      final target = File('${work.path}${Platform.pathSeparator}$name');
      await writer(part, file.bytes);
      await part.rename(target.path);
      return await gateway.shareFile(path: target.path, name: name, mimeType: file.mimeType);
    } on ExportFileException {
      rethrow;
    } catch (_) {
      throw ExportFileException(ErrCode.exportWriteFailed.msg);
    } finally {
      try {
        await work?.delete(recursive: true);
      } catch (_) {}
    }
  }
}
