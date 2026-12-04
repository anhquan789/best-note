/// Báo lỗi đã lọc: chỉ gồm trường kỹ thuật cho phép.
class CrashReport {
  const CrashReport({required this.id, required this.appVersion, required this.os, required this.device, required this.errorType, required this.frames, required this.atUtc, required this.anonId});
  final String id, appVersion, os, device, errorType, anonId;
  final List<String> frames;
  final DateTime atUtc;
}

/// Dựng báo lỗi từ lỗi thô: CHỈ giữ phiên bản app, hệ điều hành, mẫu máy, loại lỗi, tên hàm + dòng mã, giờ, mã ẩn danh.
/// Thông điệp lỗi KHÔNG bao giờ được giữ (có thể chứa tiêu đề/nội dung ghi chú, email, token).
CrashReport buildCrashReport({
  required String id,
  required Object error,
  required String stack,
  required String appVersion,
  required String os,
  required String device,
  required DateTime now,
  required String anonId,
  Set<String> privateStrings = const {},
}) =>
    throw UnimplementedError();

/// Toàn bộ chữ của báo lỗi (để hiển thị và để kiểm tra rò rỉ).
String reportText(CrashReport r) => throw UnimplementedError();

/// Thêm vào hàng đợi trên máy, giữ tối đa [maxItems] báo lỗi mới nhất (không sửa [queue]).
List<CrashReport> enqueueReport(List<CrashReport> queue, CrashReport r, {int maxItems = 20}) => throw UnimplementedError();

/// Báo lỗi được phép gửi lúc này: rỗng khi ngoại tuyến hoặc chưa được phép; còn lại là cả hàng đợi.
List<CrashReport> flushable(List<CrashReport> queue, {required bool canSend, required bool offline}) => throw UnimplementedError();
