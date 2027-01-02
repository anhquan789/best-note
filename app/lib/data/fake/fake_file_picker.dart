import '../repositories/file_picker_service.dart';

/// Bản giả chỉ cho debug và test: lần lượt trả các tệp mẫu như prototype (kể cả tệp quá cỡ và loại bị từ chối để thử lỗi).
class FakeFilePicker implements FilePickerService {
  FakeFilePicker({this.denied = false});

  /// Giả lập người dùng từ chối quyền ảnh/máy ảnh.
  bool denied;

  static const samples = <PickedFile>[
    PickedFile(name: 'Ke-hoach-Q4.xlsx', sizeBytes: 1153434),
    PickedFile(name: 'デザイン案_v3.pdf', sizeBytes: 3355443),
    PickedFile(name: 'Hop-dong-scan.pdf', sizeBytes: 9017753),
    PickedFile(name: 'demo-san-pham.mov', sizeBytes: 90177536),
    PickedFile(name: 'installer.exe', sizeBytes: 12582912),
  ];

  static const photos = <PickedFile>[
    PickedFile(name: 'bang-trang.jpg', sizeBytes: 1887437),
    PickedFile(name: 'hoa-don-tiep-khach.png', sizeBytes: 912384),
    PickedFile(name: 'mat-bang-quan-moi.jpg', sizeBytes: 2411724),
  ];

  var _file = 0, _photo = 0;

  @override
  Future<PickedFile?> pickFile() async => samples[_file++ % samples.length];

  @override
  Future<List<PickedFile>> pickImages() async {
    if (denied) throw const PickerDeniedException();
    return [photos[_photo++ % photos.length]];
  }

  @override
  Future<PickedFile?> takePhoto() async {
    if (denied) throw const PickerDeniedException();
    return PickedFile(name: 'IMG_${1000 + _photo++}.jpg', sizeBytes: 2097152);
  }
}
