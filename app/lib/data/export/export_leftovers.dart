import 'dart:io';

import '../repositories/file_picker_service.dart';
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

/// Q334: xóa bản chép của tệp người dùng đã CHỌN còn sót (app bị tắt giữa chừng): `file_picker/` trong cache (Android),
/// `flutter_file_picker/` trong tmp (iOS) và `pick_*` do app tự ghi. Thư mục đang có tệp được đọc thì chừa. Lỗi được nuốt.
Future<void> cleanPickerLeftovers(TempDirProvider cacheDir, TempDirProvider spoolDir) async {
  Future<void> drop(Directory d) async {
    if (pickerCopiesInUse.any((path) => path.startsWith('${d.path}${Platform.pathSeparator}'))) return;
    try {
      await d.delete(recursive: true);
    } on FileSystemException {
      // lần sau dọn tiếp
    }
  }

  Future<List<Directory>> children(Directory d) async => await d.exists() ? [await for (final e in d.list(followLinks: false)) if (e is Directory) e] : const [];
  String name(Directory d) => d.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
  try {
    final cache = await cacheDir();
    for (final d in await children(Directory('${cache.path}${Platform.pathSeparator}file_picker'))) {
      await drop(d);
    }
    for (final d in await children(await spoolDir())) {
      if (name(d).startsWith('pick_')) await drop(d);
      if (name(d) == 'flutter_file_picker') {
        for (final one in await children(d)) {
          await drop(one);
        }
      }
    }
  } catch (_) {}
}
