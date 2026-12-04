import '../../data/gcal/gcal.dart';

/// Chuỗi giao diện Lịch Google (chỉ đọc). Tên quyền `calendar.readonly` là mã kỹ thuật, không dịch.
class GcalStrings {
  static const settingsTitle = 'Lịch Google';
  static const back = 'Quay lại';
  static const gBadge = 'Google';
  static const readOnlyChip = 'Chỉ đọc';
  static const unavailableTitle = 'Lịch Google chưa khả dụng';
  static const unavailableText =
      'Tính năng này chưa khả dụng ở bản này. Lịch và ghi chú của không gian làm việc vẫn dùng bình thường.';
  static const back2 = 'Về Cài đặt';

  // Giới thiệu và kết nối.
  static const introTitle = 'Xem Lịch Google ngay trong app';
  static const introText =
      'Giữ lịch bạn đang dùng. Sự kiện Google hiện cạnh lịch của không gian làm việc, và chỉ mình bạn thấy.';
  static const oneWay =
      'Một chiều: lịch đi từ Google sang app, không đi ngược lại.';
  static const stepsHead = '3 bước, chạm 1 lần';
  static const steps = [
    (
      'Đồng ý trên trang của Google',
      'Bạn thấy đúng quyền được xin: chỉ xem lịch.',
    ),
    (
      'App chỉ đọc lịch của bạn',
      'Không sửa, không xóa, không tạo sự kiện trên Google.',
    ),
    (
      'Chọn lịch muốn hiển thị',
      'Bật hoặc tắt lớp Google trên Lịch bất cứ lúc nào.',
    ),
  ];
  static const willHead = 'App sẽ';
  static const will = [
    'Xem tên, giờ, địa điểm sự kiện',
    'Chỉ hiện cho riêng bạn',
  ];
  static const willNotHead = 'App sẽ không';
  static const willNot = [
    'Sửa, xóa hay tạo sự kiện Google',
    'Cho đồng đội thấy lịch của bạn',
  ];
  static const scopeNote = 'Quyền xin: chỉ đọc lịch · $gcalScope';
  static const continueGoogle = 'Tiếp tục tới Google';
  static const later = 'Để sau';
  static const needNetConnect = 'Cần mạng để kết nối.';
  static const needNetReconnect = 'Cần mạng để kết nối lại.';
  static const connectFailed = 'Chưa kết nối được. Kiểm tra mạng rồi thử lại.';

  static const cancelledTitle = 'Chưa kết nối Lịch Google';
  static const cancelledText =
      'Bạn đã hủy ở màn hình của Google nên không có kết nối nào được tạo. Không có gì thay đổi trong lịch của bạn.';
  static const retry = 'Thử lại';
  static const blockedTitle = 'Tài khoản này không được phép kết nối';
  static const blockedText =
      'Quản trị viên Google của tổ chức bạn đã chặn ứng dụng này. Đây không phải lỗi của app hay của bạn.';
  static const blockedHint =
      'Thử một tài khoản Google cá nhân khác, hoặc nhờ quản trị viên của tổ chức cho phép app.';
  static const otherAccount = 'Dùng tài khoản khác';

  // Đã kết nối.
  static const connectedTitle = 'Đã kết nối tài khoản Google';
  static const pickHead = 'Chọn lịch muốn hiển thị';
  static const pickHint = 'Bạn đổi lựa chọn này bất cứ lúc nào trong Lịch.';
  static const onlyMe =
      'Chỉ mình bạn thấy các lịch này — đồng đội và cả quản trị viên đều không thấy.';
  static const viewOnCalendar = 'Xem trên Lịch';
  static const disconnectLink = 'Ngắt kết nối Lịch Google';
  static String selectedCount(int n, int total) => 'Đang hiện $n/$total lịch';

  // Sự cố.
  static const errorScreenTitle = 'Kết nối Lịch Google gặp sự cố';
  static String errorTitle(GcalStatus s) => switch (s) {
    GcalStatus.expired => 'Phiên kết nối đã hết hạn',
    GcalStatus.revoked => 'Quyền truy cập đã bị thu hồi',
    _ => 'Google đang gặp sự cố',
  };
  static String errorText(GcalStatus s) => switch (s) {
    GcalStatus.expired =>
      'Google yêu cầu đồng ý lại. Sự kiện đã tải vẫn còn nhưng có thể đã cũ.',
    GcalStatus.revoked => 'Bạn hoặc Google đã thu hồi quyền của app. Kết nối lại để xem tiếp lịch Google.',
    _ => 'Chưa tải được Lịch Google lúc này. Sự kiện đã tải vẫn còn nhưng có thể đã cũ.',
  };
  static const workspaceOk =
      'Lịch và ghi chú của không gian làm việc vẫn dùng bình thường. Sự cố này chỉ ảnh hưởng lớp Lịch Google.';
  static const hideStale = 'Ẩn sự kiện Google có thể đã cũ';
  static const hideStaleHint = 'Hoặc để mờ như hiện tại, kèm dấu cảnh báo.';
  static const toCalendar = 'Về Lịch';
  static const reconnect = 'Kết nối lại';
  static const reconnectHint =
      'Bạn sẽ chuyển sang Google để đồng ý lại quyền chỉ đọc lịch. Các lịch đã chọn được giữ nguyên.';
  static const dropIt = 'Không dùng nữa — ngắt kết nối';
  static const reconnectFailed = 'Chưa kết nối lại được. Dữ liệu cũ vẫn còn.';

  // Ngắt kết nối.
  static const disconnectTitle = 'Ngắt kết nối Lịch Google';
  static const notConnected = 'Chưa kết nối Lịch Google';
  static const notConnectedText =
      'Không có gì để ngắt. Bạn có thể kết nối lại bất cứ lúc nào trong Cài đặt.';
  static String connectedSince(DateTime d) =>
      'Kết nối từ ${d.day}/${d.month}/${d.year} · chỉ đọc';
  static const whenHead = 'Khi bạn ngắt kết nối';
  static const consequences = [
    (
      'App thu hồi quyền đã nhận từ Google',
      'Token bị xóa; app không thể đọc lịch của bạn nữa.',
    ),
    ('Xóa dữ liệu lịch Google đã lưu', 'Trên máy này và trên máy chủ của app.'),
    (
      'Lớp Lịch Google biến khỏi Lịch',
      'Sự kiện Google không còn hiện cạnh lịch của không gian.',
    ),
    (
      'Không đổi: lịch trên Google và lịch của team',
      'Không sự kiện nào bị xóa.',
    ),
  ];
  static const offlineNote =
      'Ngoại tuyến — dữ liệu trên máy xóa ngay, thu hồi ở Google khi có mạng.';
  static const keep = 'Giữ kết nối';
  static const confirmTitle = 'Ngắt kết nối Lịch Google?';
  static const confirmText =
      'App sẽ thu hồi quyền, xóa dữ liệu lịch Google trên máy và máy chủ. Lịch trên Google của bạn không bị ảnh hưởng.';
  static const cancel = 'Hủy';
  static const confirmDisconnect = 'Ngắt kết nối';
  static const disconnectedToast = 'Đã ngắt kết nối Lịch Google';
  static const revokePendingToast =
      'Đã xóa dữ liệu trên máy. Sẽ thu hồi quyền ở Google khi có mạng.';

  // Lớp phủ trên Lịch.
  static const overlayTitle = 'Lịch có lớp Google';
  static const whoSees = 'Ai thấy lịch Google của bạn?';
  static const whoSeesText =
      'Chỉ mình bạn. Đồng đội và cả quản trị viên đều không thấy.';
  static const layerTitle = 'Hiện lớp Google trên Lịch';
  static const layerHint = 'Chỉ trên máy này, theo tài khoản của bạn';
  static const layerOff = 'Lớp Google đang tắt';
  static const layerOffText =
      'Bật lại ở trên để xem sự kiện Google cạnh lịch của không gian.';
  static const refresh = 'Làm mới';
  static const refreshVerb = 'làm mới Lịch Google';
  static const manage = 'Quản lý kết nối';
  static const emptyEvents = 'Không có sự kiện Google trong thời gian tới';
  static const staleBanner = 'Sự kiện Google có thể đã cũ. Chạm để xem sự cố.';
  static const staleHidden = 'Đang ẩn sự kiện Google có thể đã cũ.';
  static const overlayConnectTitle = 'Chưa kết nối Lịch Google';
  static const overlayConnectText =
      'Kết nối để xem sự kiện Google cạnh lịch của không gian. Chỉ đọc và chỉ mình bạn thấy.';
  static const connect = 'Kết nối Lịch Google';
  static const detailReadOnly =
      'Chỉ đọc — sự kiện này thuộc Lịch Google, không sửa hay xóa được ở đây.';
  static const close = 'Đóng';
  static const allDay = 'Cả ngày';
  static const weekdays = [
    'Thứ hai',
    'Thứ ba',
    'Thứ tư',
    'Thứ năm',
    'Thứ sáu',
    'Thứ bảy',
    'Chủ nhật',
  ];
  static String dayLabel(DateTime d) =>
      '${weekdays[d.weekday - 1]}, ${d.day}/${d.month}';
  static String hm(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
