import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart' show PlatformException;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart' show getTemporaryDirectory;

import '../repositories/file_picker_service.dart';
import 'local_file_picker.dart';

/// Một tệp do plugin trả về, đã gỡ khỏi kiểu của plugin: [path] null khi tệp không nằm trên đĩa cục bộ (chỉ còn luồng byte [bytes]).
typedef NativePick = ({String name, String? path, Stream<List<int>> Function() bytes});

typedef NativePicker = Future<List<NativePick>> Function({required bool images, required bool multiple});

/// Gói chọn tệp/ảnh duy nhất của app: `file_picker` (cửa sổ chọn gốc của hệ điều hành: tệp bất kỳ và thư viện ảnh, nhiều ảnh một lần).
/// Chỉ [_pickNative] gọi plugin; phần còn lại (đổi lỗi quyền thành [PickerDeniedException], ghi tệp không có đường dẫn ra tệp tạm,
/// chọn một tệp) nằm ở đây và test được bằng [native] giả.
class FilePickerPlugin implements RawFilePicker, RawPickRelease {
  FilePickerPlugin({NativePicker? native, Future<Directory> Function()? cacheDir, Future<Directory> Function()? spoolDir})
      : _native = native ?? _pickNative,
        _cacheDir = cacheDir ?? getTemporaryDirectory,
        _spoolDir = spoolDir ?? _systemTemp;
  final NativePicker _native;
  final Future<Directory> Function() _cacheDir, _spoolDir;

  static Future<Directory> _systemTemp() async => Directory.systemTemp;

  @override
  Future<List<RawPick>> pick({required bool images, required bool multiple}) async {
    try {
      final files = await _native(images: images, multiple: multiple);
      final out = <RawPick>[];
      final chosen = [...multiple ? files : files.take(1)];
      pickerCopiesInUse.addAll([for (final f in chosen) ?f.path]); // cả lô, trước khi ghi tệp nào: lượt dọn không được chen vào giữa
      try {
        for (final f in chosen) {
          out.add(RawPick(name: f.name, path: f.path ?? await _spool(f)));
        }
      } catch (_) {
        for (final path in {for (final f in chosen) ?f.path, for (final r in out) r.path}) {
          await release(path);
        }
        rethrow;
      }
      return out;
    } on PlatformException catch (e) {
      if (e.code.contains('denied') || e.code.contains('permission')) throw const PickerDeniedException();
      rethrow;
    }
  }

  /// Tệp không nằm trên đĩa cục bộ: ghi luồng byte ra một tệp tạm để sao chép tiếp vào kho.
  Future<String> _spool(NativePick f) async {
    final tmp = await (await _spoolDir()).createTemp('pick_');
    final out = File(p.join(tmp.path, p.basename(f.name)));
    pickerCopiesInUse.add(out.path);
    try {
      final sink = out.openWrite();
      await sink.addStream(f.bytes());
      await sink.close();
    } catch (_) {
      pickerCopiesInUse.remove(out.path);
      await tmp.delete(recursive: true);
      rethrow;
    }
    return out.path;
  }

  /// Xóa bản chép ở [path] cùng thư mục riêng của nó, CHỈ khi nó nằm trong chỗ bộ chọn chép vào (Q334): `cache/file_picker/<mã>/` (Android),
  /// `tmp/flutter_file_picker/<mã>/` (iOS), `tmp/pick_*/` (tự ghi). Máy để bàn trả đường dẫn thật của người dùng nên không bao giờ xóa.
  @override
  Future<void> release(String path) async {
    pickerCopiesInUse.remove(path);
    if (defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      final dir = File(path).parent;
      final parent = await dir.parent.resolveSymbolicLinks();
      final cache = await (await _cacheDir()).resolveSymbolicLinks(), tmp = await (await _spoolDir()).resolveSymbolicLinks();
      final ours = p.equals(parent, p.join(cache, 'file_picker')) || p.equals(parent, p.join(tmp, 'flutter_file_picker')) || (p.equals(parent, tmp) && p.basename(dir.path).startsWith('pick_'));
      if (ours) await dir.delete(recursive: true);
    } on FileSystemException {
      // đã mất hoặc đang bị giữ: lần mở app sau dọn
    } catch (_) {}
  }
}

// coverage:ignore-start
/// Lời gọi plugin thật (không chạy được trong test: cần cửa sổ chọn của hệ điều hành).
Future<List<NativePick>> _pickNative({required bool images, required bool multiple}) async {
  final type = images ? FileType.image : FileType.any;
  final files = multiple ? await FilePicker.pickFiles(type: type) : [?await FilePicker.pickFile(type: type)];
  return [for (final f in files) (name: f.name, path: f.path, bytes: f.readAsByteStream)];
}
// coverage:ignore-end
