import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import '../errors/err_code.dart';
import 'note_export.dart';
import 'note_file_sink.dart';
import 'safe_file_name.dart';

/// Cổng mỏng tới bảng chia sẻ/lưu tệp của hệ điều hành (bản thật: `share_plus`), để phần còn lại test được không cần plugin.
abstract class FileShareGateway {
  /// Mở bảng chia sẻ cho tệp ở [path]; true nếu người dùng đã chọn nơi gửi/lưu (hoặc nền tảng không cho biết), false nếu đóng bảng.
  Future<bool> shareFile({required String path, required String name, required String mimeType, Rect? origin});
}

typedef TempDirProvider = Future<Directory> Function();
typedef FileWriter = Future<void> Function(File file, Uint8List bytes);

Future<void> _defaultWriter(File f, Uint8List bytes) => f.writeAsBytes(bytes, flush: true);

/// Đầu tên thư mục tạm của mỗi lần chia sẻ (xem `cleanExportLeftovers`).
const exportDirPrefix = 'export_';

/// Nơi chia sẻ tệp xuất cho bản release: ghi tệp vào một thư mục tạm RIÊNG của mỗi lần chia sẻ (tên an toàn, hai lần cùng tên không đè nhau),
/// mở bảng chia sẻ/lưu của hệ điều hành, rồi xóa thư mục tạm (không để nội dung ghi chú nằm lại trên máy).
/// Ghi theo kiểu `.part` rồi đổi tên nên không bao giờ chia sẻ tệp dở; lỗi ghi/chia sẻ → [ExportFileException] (mã `exportWriteFailed`).
class LocalNoteFileSink implements NoteFileSink {
  LocalNoteFileSink(this.gateway, {required this.tempDir, this.writer = _defaultWriter});
  final FileShareGateway gateway;
  final TempDirProvider tempDir;
  final FileWriter writer;

  /// Thư mục của các lần đang chia sẻ: việc dọn phải chừa ra.
  static final sharing = <String>{};

  @override
  Future<bool> share(ExportedNote file, {Rect? origin}) async {
    Directory? work;
    try {
      final base = await tempDir();
      work = await base.createTemp(exportDirPrefix);
      sharing.add(work.path);
      final name = safeExportFileName(file.fileName);
      final part = File('${work.path}${Platform.pathSeparator}$name.part');
      final target = File('${work.path}${Platform.pathSeparator}$name');
      await writer(part, file.bytes);
      await part.rename(target.path);
      return await gateway.shareFile(path: target.path, name: name, mimeType: file.mimeType, origin: origin);
    } on ExportFileException {
      rethrow;
    } catch (_) {
      throw ExportFileException(ErrCode.exportWriteFailed.msg);
    } finally {
      try {
        await work?.delete(recursive: true);
      } catch (_) {}
      sharing.remove(work?.path);
    }
  }
}
