/// Chuỗi của ba màn: Thiết bị đã đăng nhập, Bảo mật, Báo cáo nội dung lạm dụng.
abstract final class SecurityStrings {
  static const back = 'Quay lại';

  // Thiết bị đã đăng nhập.
  static const devicesTitle = 'Thiết bị đã đăng nhập';
  static const devicesLead =
      'Những máy đang đăng nhập tài khoản của bạn. Không nhận ra máy nào? Đăng xuất nó ngay — thông báo của tài khoản sẽ ngừng gửi tới máy đó.';
  static const devicesOffline =
      'Ngoại tuyến — đang xem danh sách đã lưu. Đăng xuất máy khác cần mạng.';
  static const devicesUnavailable =
      'Danh sách thiết bị chưa khả dụng ở bản này.';
  static const devicesFailed = 'Chưa tải được danh sách thiết bị. Thử lại sau.';
  static const devicesRetry = 'Thử lại';
  static const thisDevice = 'Máy này';
  static const otherDevices = 'Máy khác';
  static const currentBadge = 'Đang dùng';
  static const noOthers = 'Không có máy nào khác đang đăng nhập.';
  static const noOthersSub = 'Tài khoản của bạn chỉ đang dùng trên máy này.';
  static const signOut = 'Đăng xuất';
  static const signOutAll = 'Đăng xuất tất cả máy khác';
  static String signOutLabel(String name) => 'Đăng xuất $name';
  static String lastActive(DateTime nowUtc, DateTime atUtc) {
    final d = nowUtc.difference(atUtc);
    if (d.inMinutes < 1) return 'Vừa dùng';
    if (d.inMinutes < 60) return 'Dùng ${d.inMinutes} phút trước';
    if (d.inHours < 24) return 'Dùng ${d.inHours} giờ trước';
    return 'Dùng ${d.inDays} ngày trước';
  }

  static String platform(int index) => switch (index) {
    0 => 'iPhone/iPad',
    1 => 'Android',
    _ => 'Trình duyệt',
  };
  static const confirmNo = 'Hủy';
  static const confirmYes = 'Đăng xuất';
  static String confirmOneTitle(String name) => 'Đăng xuất $name?';
  static const confirmOneText =
      'Máy đó sẽ ngừng nhận thông báo và không mở được ghi chú, lịch của bạn. Dữ liệu vẫn an toàn trên máy chủ. Đăng nhập lại trên máy đó là dùng được.';
  static const confirmAllTitle = 'Đăng xuất tất cả máy khác?';
  static const confirmAllText =
      'Mọi máy khác sẽ bị đăng xuất. Thay đổi chưa đồng bộ trên các máy đó có thể không gửi được.';
  static const signedOutOne = 'Đã đăng xuất máy đó.';
  static const signedOutAll = 'Đã đăng xuất các máy khác.';
  static const needsNetwork = 'Cần có mạng để đăng xuất máy khác.';
  static const signOutFailed = 'Chưa đăng xuất được. Thử lại nhé.';
  static const whyHead = 'Điều gì xảy ra khi đăng xuất từ xa';
  static const why = [
    'Máy đó ngừng nhận thông báo của tài khoản bạn.',
    'Ghi chú và lịch của bạn không còn mở được trên máy đó. Dữ liệu vẫn an toàn trên máy chủ.',
    'Thay đổi chưa đồng bộ trên máy đó có thể không gửi được.',
    'Đăng xuất nhầm cũng không sao: đăng nhập lại trên máy đó là được.',
  ];
  static const placeNote =
      'Địa điểm chỉ là ước tính từ địa chỉ mạng, không phải vị trí chính xác.';

  // Bảo mật.
  static const securityTitle = 'Bảo mật';
  static const heroOnTitle = 'Ứng dụng đang được khóa';
  static const heroOnText =
      'Ai cầm máy mở khóa của bạn cũng phải xác thực mới đọc được ghi chú.';
  static const heroOffTitle = 'Ứng dụng chưa có khóa';
  static const heroOffText =
      'Ai cầm máy đang mở khóa của bạn đều mở được app và đọc ghi chú.';
  static const lockUnavailable = 'Khóa ứng dụng chưa khả dụng ở bản này.';
  static const lockHead = 'Khóa ứng dụng';
  static const lockRow = 'Khóa ứng dụng';
  static const lockRowOn = 'Đang bật';
  static const lockRowOff = 'Đang tắt';
  static const lockWhen = 'Khóa lại sau';
  static const limits =
      'Khóa chỉ che app trên máy này. Nó không mã hóa dữ liệu và không thay khóa màn hình của điện thoại.';
  static const accountHead = 'Tài khoản';
  static const newDeviceTitle = 'Đăng nhập trên máy mới';
  static const newDeviceBadge = 'Luôn bật';
  static const newDeviceText =
      'Máy chưa từng đăng nhập phải xác minh qua Google hoặc Apple. Bạn sẽ thấy nó trong danh sách thiết bị và có thể đăng xuất từ xa.';
  static const newDeviceFixed =
      'Không tắt được — đây là nền tảng của bảo mật tài khoản.';
  static const devicesRow = 'Thiết bị đã đăng nhập';
  static const devicesRowSub = 'Xem và đăng xuất máy lạ';

  // Báo cáo.
  static const reportTitle = 'Báo cáo nội dung lạm dụng';
  static const reportOffline = 'Ngoại tuyến — cần có mạng để gửi báo cáo.';
  static const reportUnavailable = 'Báo cáo chưa khả dụng ở bản này.';
  static const reportError =
      'Chưa gửi được báo cáo. Nội dung bạn nhập vẫn còn, thử lại nhé.';
  static const reportLead =
      'Cho hỗ trợ biết nội dung hoặc người dùng nào đang gây hại. Chỉ mã nội dung và mã không gian được đính kèm — không kèm tiêu đề hay nội dung.';
  static const kindNote = 'Ghi chú';
  static const kindComment = 'Bình luận';
  static const kindMember = 'Thành viên';
  static const codeLabel = 'Mã nội dung';
  static const codeHint = 'Dán mã nội dung cần báo cáo';
  static const contextHead = 'Nội dung được báo cáo';
  static const reasonHead = 'Lý do';
  static const reasons = [
    ('Spam hoặc quảng cáo', 'Liên kết lừa đảo, tin rác lặp lại'),
    ('Quấy rối hoặc lăng mạ', 'Đe dọa, xúc phạm một người hoặc nhóm'),
    ('Nội dung không phù hợp', 'Bạo lực, khiêu dâm, nội dung gây hại'),
    ('Lộ thông tin cá nhân', 'Số điện thoại, địa chỉ, giấy tờ của người khác'),
    ('Lý do khác', 'Mô tả ngắn ở ô ghi chú bên dưới'),
  ];
  static const noteLabel =
      'Ghi chú thêm (không bắt buộc, bắt buộc với "Lý do khác")';
  static const noteHint = 'Điều gì đang xảy ra?';
  static const anonymous = 'Người bị báo cáo không biết ai đã gửi.';
  static const send = 'Gửi tới hỗ trợ';
  static const sending = 'Đang gửi tới hỗ trợ…';
  static const doneTitle = 'Đã gửi tới hỗ trợ';
  static const doneText =
      'Chúng tôi đã nhận báo cáo của bạn. Hỗ trợ sẽ xem xét và xử lý; bạn không cần làm gì thêm.';
  static const doneCode = 'Mã báo cáo';
  static const doneButton = 'Xong';
  static const another = 'Gửi báo cáo khác';
}
