import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' show OpenMode, sqlite3;

import 'attachment_files.dart';
import 'local_files.dart';

/// Tên tệp đính kèm (có mã duy nhất) mà MỌI cơ sở dữ liệu trên máy (mọi tài khoản và bản trước khi đăng nhập) trong [docsDir] còn trỏ tới.
/// So theo tên, không theo đường dẫn tuyệt đối, vì thư mục app có thể đổi chỗ sau khi cập nhật. Đọc lỗi một tệp thì ném: người gọi không được xóa gì.
Future<Set<String>> referencedAttachmentNames(Directory docsDir) async {
  final out = <String>{};
  await for (final e in docsDir.list()) {
    final name = p.basename(e.path);
    if (e is File && name.startsWith('best_note') && name.endsWith('.sqlite')) out.addAll(await _namesIn(e));
  }
  return out;
}

/// Mở CHỈ ĐỌC bằng SQLite trực tiếp, không qua drift: drift tự ghi lại `user_version` lúc mở, làm lần mở app sau chạy lại mọi bước nâng cấp.
/// Chạy ở isolate khác để không khựng giao diện.
Future<Set<String>> _namesIn(File dbFile) {
  final path = dbFile.path;
  return Isolate.run(() {
    final db = sqlite3.open(path, mode: OpenMode.readOnly);
    try {
      // Bản cũ chưa có bảng đính kèm thì không trỏ tới tệp nào.
      if (db.select("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'note_attachments'").isEmpty) return const <String>{};
      return {for (final r in db.select("SELECT local_path FROM note_attachments WHERE local_path <> ''")) p.basename('${r['local_path']}')};
    } finally {
      db.close();
    }
  });
}

/// Xóa [paths] trừ tệp mà một cơ sở dữ liệu nào đó trên máy còn dùng: đưa dữ liệu trên máy vào tài khoản sao bản ghi CÙNG đường dẫn, nên
/// hai tài khoản có thể chung một tệp (Q341). Không chắc (đọc lỗi) thì giữ. Không bao giờ ném lỗi.
Future<void> deleteUnreferencedFiles(Future<Directory> Function() docsDir, List<String> paths) async {
  if (paths.every((e) => e.isEmpty)) return;
  try {
    final used = await referencedAttachmentNames(await docsDir());
    final store = Directory(p.join((await docsDir()).path, 'attachments'));
    await deleteLocalFiles([for (final e in paths) if (!used.contains(p.basename(e))) resolveAttachmentPath(e, store)]);
  } catch (_) {}
}
