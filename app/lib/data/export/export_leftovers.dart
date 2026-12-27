import 'dart:io';

import 'local_note_file_sink.dart';

/// Q331: xóa nội dung ghi chú còn sót trong thư mục tạm của app: thư mục `export_` của lần xuất bị ngắt (app bị tắt lúc bảng chia sẻ còn mở)
/// và bản chép mà `share_plus` trên Android để lại ở `share_plus/` (nó chỉ tự xóa ở lần chia sẻ KẾ TIẾP). Chỉ đụng đúng hai thứ đó.
/// Đang chia sẻ thì chừa thư mục đó và bản chép. [keepCopiesFor] chừa cả bản chép mới hơn chừng ấy: app nhận (thư, Drive) có thể còn đang đọc.
/// Lỗi được nuốt: dọn không được thì app vẫn chạy.
Future<void> cleanExportLeftovers(TempDirProvider tempDir, {Duration keepCopiesFor = Duration.zero}) async {
  try {
    final base = await tempDir();
    await for (final e in base.list(followLinks: false)) {
      if (e is! Directory) continue;
      final name = e.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      final leftover = name.startsWith(exportDirPrefix) ? !LocalNoteFileSink.sharing.contains(e.path) : name == 'share_plus' && LocalNoteFileSink.sharing.isEmpty;
      if (!leftover) continue;
      try {
        if (name == 'share_plus' && await _hasFileWithin(e, keepCopiesFor)) continue;
        await e.delete(recursive: true);
      } on FileSystemException {
        // tệp đang bị giữ: lần sau dọn tiếp
      }
    }
  } catch (_) {}
}

Future<bool> _hasFileWithin(Directory dir, Duration age) async {
  if (age == Duration.zero) return false;
  final limit = DateTime.now().subtract(age);
  await for (final f in dir.list(recursive: true, followLinks: false)) {
    if (f is File && (await f.lastModified()).isAfter(limit)) return true;
  }
  return false;
}
