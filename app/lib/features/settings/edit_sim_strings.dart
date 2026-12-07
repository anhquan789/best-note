/// Chuỗi của SCR-EDIT-IME (thử gõ) và SCR-EDIT-OFFLINE (thử sửa ngoại tuyến rồi gộp). TODO(i18n): chuyển sang ARB cùng lát i18n của Ghi chú.
class EditSimStrings {
  // IME
  static const imeTitle = 'Thử gõ tiếng Việt và tiếng Nhật';
  static const imeOffline = 'Ngoại tuyến — gõ vẫn đúng như khi có mạng';
  static const imeLead = 'Bật Telex/VNI hoặc 日本語 trên bàn phím máy, chạm vào ô và gõ như bình thường. Chữ đang soạn có gạch chân; nhật ký bên dưới ghi lại từng thay đổi của bộ gõ.';
  static const imeFieldLabel = 'Ô thử gõ';
  static const imeHint = 'Gõ thử ở đây';
  static const imeViewerOnly = 'Bạn chỉ có quyền xem nên ô này không mở bàn phím, giống như trong ghi chú.';
  static const imeInsert = 'Linh gõ chen vào trước';
  static const imeInsertText = 'Linh: ';
  static const imeClear = 'Xóa nhật ký';
  static const imeLogHead = 'Nhật ký bộ gõ';
  static const imeLogEmpty = 'Chưa có sự kiện nào. Gõ thử để xem.';
  static String imeComposing(int a, int b) => 'Đang soạn [$a–$b]';
  static const imeDone = 'Soạn xong, chữ đã chốt';
  static const imeDeferred = 'Hoãn sửa của Linh vì đụng vào vùng đang soạn';
  static const imeApplied = 'Linh chèn chữ phía trước, vùng đang soạn giữ nguyên';
  static const imeNote = 'Khi đồng đội sửa ngay trước hoặc sau đoạn bạn đang soạn, đoạn gạch chân vẫn nguyên vị trí và không bị cắt hay chèn lẫn. Khi đang soạn, app không tự định dạng, không lưu tự động và không tách bước hoàn tác.';

  // OFFLINE
  static const mergeTitle = 'Thử sửa ngoại tuyến rồi gộp';
  static const mergeOffline = 'Ngoại tuyến — thay đổi lưu trên máy, gộp khi có mạng';
  static const mergeLead = 'Chọn một tình huống: bạn và Linh cùng sửa ghi chú khi mất mạng, rồi có mạng lại và app gộp theo từng khối, không mất chữ của bên nào.';
  static const mergeBaseHead = 'Bản gốc lúc mất mạng';
  static const mergeScenarioDiff = 'Sửa hai khối khác nhau';
  static const mergeScenarioSame = 'Sửa cùng một khối';
  static const mergeMineHead = 'Máy của bạn';
  static const mergeTheirsHead = 'Máy của Linh';
  static const mergeQueue = 'Hàng đợi: 1 thay đổi chờ gộp';
  static const mergeOnline = 'Có mạng — gộp';
  static const mergeConflictHead = 'Cả hai sửa cùng một chỗ';
  static const mergeConflictText = 'Chọn giữ bản nào cho khối này; chọn "Giữ cả hai" thì không mất chữ nào.';
  static const mergeKeepMine = 'Giữ của tôi';
  static const mergeKeepTheirs = 'Giữ của Linh';
  static const mergeKeepBoth = 'Giữ cả hai';
  static const mergeApply = 'Hoàn tất gộp';
  static const mergedHead = 'Bản đã gộp — không mất chữ nào';
  static String mergedAuto(int n) => n == 0 ? 'Không cần gộp tự động.' : 'Đã tự gộp $n khối chỉ một bên sửa.';
  static const mergeAgain = 'Thử lại từ đầu';
  static const mergeIdle = 'Chọn một tình huống ở trên để bắt đầu.';
  static const blockMine = 'Của bạn';
  static const blockTheirs = 'Của Linh';
}
