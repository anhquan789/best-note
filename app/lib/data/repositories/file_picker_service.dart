/// Một tệp người dùng vừa chọn. [path] là đường dẫn cục bộ ('' nếu bản giả không có tệp thật).
class PickedFile {
  const PickedFile({required this.name, required this.sizeBytes, this.path = ''});
  final String name, path;
  final int sizeBytes;
}

/// Chọn tệp/ảnh từ hệ điều hành. Giao diện trừu tượng để thay bằng bản thật (file_picker/image_picker) mà không đổi màn hình.
/// null/rỗng = người dùng hủy. Từ chối quyền ném [PickerDeniedException].
abstract class FilePickerService {
  Future<PickedFile?> pickFile();
  Future<List<PickedFile>> pickImages();
  Future<PickedFile?> takePhoto();
}

/// Chụp ảnh trực tiếp chưa có ở bản này (gói chọn tệp không có máy ảnh): màn hình báo rõ thay vì im lặng.
class PickerUnsupportedException implements Exception {
  const PickerUnsupportedException();
  @override
  String toString() => 'PickerUnsupportedException';
}

class PickerDeniedException implements Exception {
  const PickerDeniedException();
  @override
  String toString() => 'PickerDeniedException';
}
