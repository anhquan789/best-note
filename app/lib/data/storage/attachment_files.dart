import 'dart:io';

import 'package:path/path.dart' as p;

/// Đường dẫn tệp đính kèm thật trên máy hiện tại (Q346). Bản ghi lưu đường dẫn TUYỆT ĐỐI, mà iOS đổi thư mục chứa app sau khi cập nhật
/// hoặc khôi phục máy: đường dẫn còn đúng thì dùng nguyên, không thì tìm theo TÊN tệp (có mã duy nhất) trong kho hiện tại [storeDir].
/// Không thấy ở đâu thì trả nguyên [localPath] (nơi gọi coi như không có tệp). Dữ liệu cũ không cần ai làm gì.
String resolveAttachmentPath(String localPath, Directory storeDir) {
  if (localPath.isEmpty) return localPath;
  try {
    if (File(localPath).existsSync()) return localPath;
    final byName = p.join(storeDir.path, p.basename(localPath));
    if (File(byName).existsSync()) return byName;
  } catch (_) {}
  return localPath;
}
