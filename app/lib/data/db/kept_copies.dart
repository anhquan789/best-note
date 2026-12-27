import 'dart:io';

/// Các bản tệp dữ liệu hỏng được giữ lại (Q336, thư mục `<name>.damaged-<giờ UTC>`): liệt kê và xóa theo yêu cầu người dùng (Q340).
/// App KHÔNG tự xóa bản nào.
class KeptCopy {
  const KeptCopy({required this.dir, required this.savedAt, required this.bytes, required this.moving, this.database});
  final Directory dir;

  /// Lúc chuyển sang chỗ giữ lại (UTC).
  final DateTime savedAt;
  final int bytes;

  /// Còn đuôi `.moving`: lần chuyển chưa xong, app làm nốt khi mở lại; không cho xóa.
  final bool moving;

  /// Tệp chính trong bản giữ lại; null khi chỉ còn tệp phụ (xóa dở).
  final File? database;
}

typedef DeleteFile = Future<void> Function(File file);

Future<void> defaultDeleteFile(File file) async => file.delete();

String _name(FileSystemEntity e) => e.uri.pathSegments.lastWhere((s) => s.isNotEmpty);

/// Tên tệp chính của tài khoản kết thúc bằng `.sqlite` nên tiền tố không dính sang tài khoản khác.
RegExp _pattern(String name) => RegExp('^${RegExp.escape(name)}\\.damaged-(\\d{8})-(\\d{6})(-\\d+)?(\\.moving)?\$');

/// Bản giữ lại của tệp [name] trong [dir], mới nhất trước.
Future<List<KeptCopy>> listKeptCopies(Directory dir, String name) async {
  if (!await dir.exists()) return const [];
  final pattern = _pattern(name);
  final out = <KeptCopy>[];
  await for (final e in dir.list()) {
    if (e is! Directory) continue;
    final m = pattern.firstMatch(_name(e));
    if (m == null) continue;
    var bytes = 0;
    File? database;
    await for (final f in e.list()) {
      if (f is! File) continue;
      bytes += await f.length();
      if (_name(f) == name) database = f;
    }
    out.add(KeptCopy(dir: e, savedAt: DateTime.parse('${m[1]}T${m[2]}Z'), bytes: bytes, moving: m[4] != null, database: database));
  }
  return out..sort((a, b) => b.dir.path.compareTo(a.dir.path));
}

/// Xóa hẳn một bản giữ lại. Chỉ đụng các tệp TRONG thư mục đó, nên không bao giờ chạm tệp đang mở. Tệp chính đi trước: chưa xóa được nó thì
/// bản còn nguyên. Lỗi giữa chừng thì thư mục vẫn còn trong danh sách để thử lại.
Future<void> deleteKeptCopy(KeptCopy copy, String name, {DeleteFile delete = defaultDeleteFile}) async {
  final m = _pattern(name).firstMatch(_name(copy.dir));
  if (m == null || m[4] != null) throw StateError('not a deletable kept copy');
  final files = [await for (final f in copy.dir.list()) if (f is File) f]..sort((a, b) => _name(a).compareTo(_name(b)));
  for (final f in files) {
    await delete(f);
  }
  await copy.dir.delete();
}
