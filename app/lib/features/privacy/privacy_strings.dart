import '../../data/privacy/privacy_state.dart';

class PrivacyStrings {
  static const back = 'Quay lại';
  static const title = 'Quyền riêng tư';
  static const lead =
      'Dữ liệu của bạn thuộc về bạn. Chọn cho app gửi gì, xem lại chính sách và giới thiệu.';

  static String status(PrivacyState s, {required bool needsChoice}) {
    if (s.version == null) {
      return 'Bạn chưa chọn. App chưa gửi gì về dữ liệu sử dụng.';
    }
    if (needsChoice) {
      return 'Chính sách đã đổi. Hãy xem lại lựa chọn của bạn.';
    }
    if (!s.shareUsage) {
      return 'Không chia sẻ dữ liệu sử dụng. App không gửi gì.';
    }
    return s.crashReports ? 'Đang chia sẻ dữ liệu sử dụng ẩn danh và báo lỗi.' : 'Đang chia sẻ dữ liệu sử dụng ẩn danh. Báo lỗi tắt.';
  }

  static const usage = 'Chia sẻ dữ liệu sử dụng';
  static const usageSub = 'Xem lại hoặc rút lại đồng ý bất cứ lúc nào';
  static const crash = 'Báo lỗi không lộ nội dung';
  static const crashSub = 'Xem một báo lỗi gồm những gì';
  static const legal = 'Chính sách riêng tư và điều khoản';
  static const intro = 'Xem lại giới thiệu';
  static const introSub = '3 màn giới thiệu ngắn';
  static const features = 'Tính năng tạm tắt';
  static String featuresSub(int n) => '$n tính năng đang tắt từ xa';

  // Báo lỗi.
  static const crashTitle = 'Báo lỗi';
  static const crashHead = 'Báo lỗi khi app gặp sự cố';
  static const crashLead =
      'Khi app bị đóng đột ngột, một báo lỗi kỹ thuật có thể được gửi để chúng tôi sửa. Nội dung ghi chú không bao giờ nằm trong đó.';
  static const crashNotConsented =
      'Bạn chưa đồng ý chia sẻ dữ liệu nên báo lỗi chỉ lưu trên máy, chưa gửi.';
  static const crashWillSend = 'Báo lỗi sẽ được gửi khi có mạng.';
  static const crashKilled =
      'Người vận hành đã tạm dừng nhận báo lỗi. Báo lỗi chỉ lưu trên máy.';
  static const sendsHead = 'Có gửi';
  static const sends = [
    'Phiên bản app, hệ điều hành, mẫu máy',
    'Dấu vết lỗi: tên hàm và dòng mã',
    'Thời điểm xảy ra, mã thiết bị ẩn danh',
  ];
  static const neverHead = 'Không bao giờ gửi';
  static const never = [
    'Nội dung ghi chú, tiêu đề, bình luận',
    'Email, tên, mã đăng nhập (token)',
  ];
  static const filterHead = 'Xem bộ lọc làm việc';
  static const runFilter = 'Chạy bộ lọc';
  static const reset = 'Đặt lại';
  static const beforeHead = 'Lỗi thô (không bao giờ rời máy)';
  static const afterHead = 'Báo lỗi sau khi lọc';
  static const sampleMessage =
      'Không lưu được "Họp ngân sách quý 1" của quan@example.com, token=eyJhbGciOiJIUzI1NiJ9.abc.def';
  static const sampleStack =
      '#0      NoteRepo.save (package:best_note/data/note_repo.dart:42:7)\n#1      EditorState.onSave (package:best_note/features/editor/editor_page.dart:118:5)';
  static const mineHead = 'Báo lỗi của bạn';
  static const none = 'Chưa có báo lỗi nào trên máy.';
  static String count(int n) => '$n báo lỗi trên máy';
  static const viewSample = 'Xem một báo lỗi';
  static const clear = 'Xóa báo lỗi trên máy';
  static const close = 'Đóng';
  static const openUsage = 'Chia sẻ dữ liệu sử dụng';
  static const crashFoot =
      'Ngoại tuyến: báo lỗi lưu trên máy (có giới hạn dung lượng) và gửi khi có mạng, nếu bạn đã đồng ý.';

  // Tính năng tạm tắt.
  static const featuresTitle = 'Tính năng của app';
  static const allOn = 'Mọi tính năng đang bật';
  static const allOnText =
      'Hiện không có tính năng nào bị người vận hành tạm tắt.';
  static const someOff = 'Tính năng tạm thời tắt';
  static const offText =
      'Người vận hành đã tạm tắt các tính năng này. Chúng sẽ tự bật lại khi sự cố được xử lý.';
  static const working = 'Vẫn dùng bình thường';
  static const syncSafe =
      'Dữ liệu và các thay đổi đang chờ gửi vẫn an toàn trên máy. Chúng được gửi khi tính năng bật lại.';
  static const recheck = 'Kiểm tra lại';
  static const needNet = 'Cần mạng để kiểm tra lại.';
  static const checkFailed =
      'Chưa kiểm tra được. Giữ nguyên trạng thái hiện tại.';
  static String featureName(String id) => switch (id) {
    'gcal' => 'Lịch Google',
    'sync' => 'Đồng bộ',
    'notes' => 'Ghi chú',
    'calendar' => 'Lịch của không gian làm việc',
    _ => id,
  };
}
