import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:path/path.dart' as p;

import '../repositories/file_picker_service.dart';
import 'local_file_picker.dart';

/// Một tệp do plugin trả về, đã gỡ khỏi kiểu của plugin: [path] null khi tệp không nằm trên đĩa cục bộ (chỉ còn luồng byte [bytes]).
typedef NativePick = ({String name, String? path, Stream<List<int>> Function() bytes});

typedef NativePicker = Future<List<NativePick>> Function({required bool images, required bool multiple});

/// Gói chọn tệp/ảnh duy nhất của app: `file_picker` (cửa sổ chọn gốc của hệ điều hành: tệp bất kỳ và thư viện ảnh, nhiều ảnh một lần).
/// Chỉ [_pickNative] gọi plugin; phần còn lại (đổi lỗi quyền thành [PickerDeniedException], ghi tệp không có đường dẫn ra tệp tạm,
/// chọn một tệp) nằm ở đây và test được bằng [native] giả.
class FilePickerPlugin implements RawFilePicker {
  FilePickerPlugin({NativePicker? native}) : _native = native ?? _pickNative;
  final NativePicker _native;

  @override
  Future<List<RawPick>> pick({required bool images, required bool multiple}) async {
    try {
      final files = await _native(images: images, multiple: multiple);
      final out = <RawPick>[];
      for (final f in multiple ? files : files.take(1)) {
        final path = f.path ?? await _spool(f);
        out.add(RawPick(name: f.name, path: path));
      }
      return out;
    } on PlatformException catch (e) {
      if (e.code.contains('denied') || e.code.contains('permission')) throw const PickerDeniedException();
      rethrow;
    }
  }

  /// Tệp không nằm trên đĩa cục bộ: ghi luồng byte ra một tệp tạm để sao chép tiếp vào kho.
  Future<String> _spool(NativePick f) async {
    final tmp = await Directory.systemTemp.createTemp('pick_');
    final out = File(p.join(tmp.path, p.basename(f.name)));
    final sink = out.openWrite();
    await sink.addStream(f.bytes());
    await sink.close();
    return out.path;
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
