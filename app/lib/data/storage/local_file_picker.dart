import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../repositories/file_picker_service.dart';

/// Một tệp bộ chọn của hệ điều hành vừa trả về: [path] thường nằm trong thư mục tạm của bộ chọn nên phải sao chép đi chỗ khác.
class RawPick {
  const RawPick({required this.name, required this.path});
  final String name, path;
}

/// Cổng mỏng tới cửa sổ chọn tệp của hệ điều hành (plugin `file_picker`), để phần còn lại test được mà không cần plugin.
/// Hủy thì trả danh sách rỗng; từ chối quyền thì ném [PickerDeniedException].
abstract class RawFilePicker {
  Future<List<RawPick>> pick({required bool images, required bool multiple});
}

// coverage:ignore-start
/// Thư mục kho tệp đính kèm trong thư mục tài liệu của app (cần nền tảng thật, không chạy trong test).
Future<Directory> attachmentsStoreDir() async => Directory(p.join((await getApplicationDocumentsDirectory()).path, 'attachments'));
// coverage:ignore-end

/// Bộ chọn tệp/ảnh thật cho bản release: mỗi tệp được chọn SAO CHÉP vào kho cục bộ của app (không phụ thuộc thư mục tạm của bộ chọn),
/// rồi trả tên gốc, cỡ thật và đường dẫn trong kho. Hủy trả null/rỗng, từ chối quyền ném [PickerDeniedException] (không tạo gì).
/// Chụp ảnh trực tiếp chưa hỗ trợ ([PickerUnsupportedException]): gói chọn tệp không có máy ảnh.
class LocalFilePickerService implements FilePickerService, TransientFilePicker {
  LocalFilePickerService({required this.raw, required this.storeDir, required this.newId});
  final RawFilePicker raw;

  /// Thư mục kho tệp đính kèm (tạo nếu chưa có).
  final Future<Directory> Function() storeDir;
  final String Function() newId;

  Future<PickedFile?> _copy(RawPick r) async {
    final src = File(r.path);
    if (!await src.exists()) return null;
    final dir = await storeDir();
    await dir.create(recursive: true);
    final dest = File(p.join(dir.path, '${newId()}_${p.basename(r.name)}'));
    await src.copy(dest.path);
    // iOS/macOS chép cả giờ sửa của tệp gốc: ảnh cũ vừa chọn, chưa kịp có bản ghi, sẽ bị bộ dọn tệp mồ côi coi là tệp cũ (Q232).
    try {
      await dest.setLastModified(DateTime.now());
    } on FileSystemException {
      // không đặt được giờ thì vẫn dùng tệp bình thường
    }
    return PickedFile(name: r.name, sizeBytes: await dest.length(), path: dest.path);
  }

  Future<List<PickedFile>> _pickMany({required bool images, required bool multiple}) async {
    final picked = await raw.pick(images: images, multiple: multiple);
    final out = <PickedFile>[];
    try {
      for (final r in picked) {
        final f = await _copy(r);
        if (f != null) out.add(f);
      }
    } finally {
      // Đã có bản trong kho (hoặc cả lượt hỏng): bản chép của bộ chọn không còn cần.
      for (final r in picked) {
        await _releaseRaw(r.path);
      }
    }
    return out;
  }

  Future<void> _releaseRaw(String path) async {
    final source = raw;
    if (source is RawPickRelease) await (source as RawPickRelease).release(path);
  }

  @override
  Future<PickedFile?> pickTransient() async {
    final r = (await raw.pick(images: false, multiple: false)).firstOrNull;
    if (r == null) return null;
    final src = File(r.path);
    try {
      if (await src.exists()) return PickedFile(name: r.name, sizeBytes: await src.length(), path: r.path);
    } catch (_) {
      await _releaseRaw(r.path);
      rethrow;
    }
    await _releaseRaw(r.path);
    return null;
  }

  @override
  Future<void> release(PickedFile file) => _releaseRaw(file.path);

  @override
  Future<PickedFile?> pickFile() async => (await _pickMany(images: false, multiple: false)).firstOrNull;

  @override
  Future<List<PickedFile>> pickImages() => _pickMany(images: true, multiple: true);

  @override
  Future<PickedFile?> takePhoto() async => throw const PickerUnsupportedException();
}
