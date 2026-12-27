import 'dart:io';

/// Đổi chỗ tệp cơ sở dữ liệu hỏng để tạo tệp mới (Q336). KHÔNG BAO GIỜ xóa dữ liệu: tệp chính và tệp phụ được chuyển vào một thư mục
/// giữ lại cạnh đó. Thư mục mang đuôi [_moving] tới khi chuyển xong, để app bị tắt giữa chừng thì lần mở sau làm nốt ([finishSetAside]):
/// tệp mới mà nằm cạnh nhật ký dở của tệp cũ sẽ bị SQLite áp nhật ký đó lên.
typedef Rename = Future<void> Function(FileSystemEntity from, String to);

const _moving = '.moving';

/// Tệp phụ đi trước, tệp chính đi sau cùng: chưa chuyển được tệp chính thì người dùng vẫn thấy màn báo hỏng.
const _suffixes = ['-wal', '-shm', '-journal', ''];

Future<void> _defaultRename(FileSystemEntity from, String to) async => from.rename(to);

String _path(Directory dir, String name) => '${dir.path}${Platform.pathSeparator}$name';

/// Chuyển tệp [name] trong [dir] sang thư mục `<name>.damaged-<giờ UTC>`. Lỗi tệp thì trả mọi thứ về chỗ cũ rồi ném.
Future<void> setAsideDatabase(Directory dir, String name, {required DateTime now, Rename rename = _defaultRename}) async {
  final stamp = now.toUtc().toIso8601String().substring(0, 19).replaceAll(RegExp('[-:]'), '').replaceFirst('T', '-');
  final base = _path(dir, '$name.damaged-$stamp');
  var target = base;
  for (var n = 2; await Directory(target).exists() || await Directory('$target$_moving').exists(); n++) {
    target = '$base-$n';
  }
  final work = await Directory('$target$_moving').create();
  final moved = <String>[];
  try {
    for (final s in _suffixes) {
      final f = File(_path(dir, '$name$s'));
      if (!await f.exists()) continue;
      await rename(f, _path(work, '$name$s'));
      moved.add(s);
    }
  } on FileSystemException {
    for (final s in moved) {
      await File(_path(work, '$name$s')).rename(_path(dir, '$name$s'));
    }
    await work.delete(); // thư mục rỗng
    rethrow;
  }
  try {
    await rename(work, target);
  } on FileSystemException {
    // Mọi tệp đã nằm trong thư mục giữ lại: chỉ còn tên thư mục, lần mở sau đổi nốt.
  }
}

/// Làm nốt lần đổi chỗ bị tắt giữa chừng. Gọi TRƯỚC khi mở tệp [name].
Future<void> finishSetAside(Directory dir, String name, {Rename rename = _defaultRename}) async {
  if (!await dir.exists()) return;
  final prefix = '$name.damaged-';
  final pending = [
    await for (final e in dir.list())
      if (e is Directory && e.path.endsWith(_moving) && e.uri.pathSegments.lastWhere((s) => s.isNotEmpty).startsWith(prefix)) e,
  ];
  for (final work in pending) {
    if (await work.list().isEmpty) {
      await work.delete(); // tắt trước khi chuyển được gì: coi như chưa làm
      continue;
    }
    // Tệp chính đã ở trong thư mục thì tệp đang mang tên đó (nếu có) là tệp MỚI: không đụng.
    if (!await File(_path(work, name)).exists()) {
      for (final s in _suffixes) {
        final from = File(_path(dir, '$name$s')), to = _path(work, '$name$s');
        if (await from.exists() && !await File(to).exists()) await rename(from, to);
      }
    }
    try {
      await rename(work, work.path.substring(0, work.path.length - _moving.length));
    } on FileSystemException {
      // Tệp chính đã ở chỗ giữ lại thì chỉ còn cái tên: không chặn mở app, lần sau đổi tiếp. Chưa có nó mà để yên thì lần sau sẽ nuốt tệp MỚI.
      if (!await File(_path(work, name)).exists()) rethrow;
    }
  }
}
