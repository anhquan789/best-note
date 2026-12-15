import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:path/path.dart' as p;

import '../repositories/file_picker_service.dart';
import 'local_file_picker.dart';

/// Gói chọn tệp/ảnh duy nhất của app: `file_picker` (cửa sổ chọn gốc của hệ điều hành: tệp bất kỳ và thư viện ảnh, nhiều ảnh một lần).
/// Chỉ phần mỏng này gọi plugin; lỗi quyền của nền tảng đổi thành [PickerDeniedException].
class FilePickerPlugin implements RawFilePicker {
  @override
  Future<List<RawPick>> pick({required bool images, required bool multiple}) async {
    try {
      final type = images ? FileType.image : FileType.any;
      final files = multiple ? await FilePicker.pickFiles(type: type) : [?await FilePicker.pickFile(type: type)];
      final out = <RawPick>[];
      for (final f in files) {
        final path = f.path ?? await _spool(f);
        if (path != null) out.add(RawPick(name: f.name, path: path));
      }
      return out;
    } on PlatformException catch (e) {
      if (e.code.contains('denied') || e.code.contains('permission')) throw const PickerDeniedException();
      rethrow;
    }
  }

  /// Tệp không nằm trên đĩa cục bộ (đường dẫn null): ghi luồng byte ra một tệp tạm để sao chép tiếp.
  Future<String?> _spool(PlatformFile f) async {
    final tmp = await Directory.systemTemp.createTemp('pick_');
    final out = File(p.join(tmp.path, p.basename(f.name)));
    final sink = out.openWrite();
    await sink.addStream(f.readAsByteStream());
    await sink.close();
    return out.path;
  }
}
