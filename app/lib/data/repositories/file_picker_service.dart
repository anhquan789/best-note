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

/// Đường dẫn các bản chép mà bộ chọn vừa tạo và app còn đang đọc: việc dọn thư mục tạm phải chừa ra (Q334).
final pickerCopiesInUse = <String>{};

/// Bộ chọn gốc biết bỏ bản chép do chính nó tạo. Đường dẫn không phải bản chép (tệp thật của người dùng) thì không làm gì.
abstract class RawPickRelease {
  Future<void> release(String path);
}

/// Chọn một tệp chỉ để ĐỌC một lần (nhập dữ liệu): không chép vào kho đính kèm. Đọc xong phải gọi [release].
abstract class TransientFilePicker {
  Future<PickedFile?> pickTransient();
  Future<void> release(PickedFile file);
}
