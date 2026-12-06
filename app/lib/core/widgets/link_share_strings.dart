/// Chuỗi của nhóm chia sẻ liên kết (SCR-SHARE-INVITE, SCR-SHARE-EVENT, SCR-LINK-OPEN, SCR-LINK-PREVIEW). TODO(i18n): chuyển sang ARB.
abstract final class LinkShareStrings {
  static const copy = 'Sao chép';
  static const copied = 'Đã sao chép liên kết';
  static const send = 'Gửi…';
  static const sendLink = 'Gửi liên kết…';
  static const cancel = 'Hủy';
  static const retry = 'Thử lại';
  static const back = 'Quay lại';
  static const unavailable = 'Chia sẻ bằng liên kết chưa khả dụng ở bản này';
  static const needNet = 'Cần mạng để tạo liên kết';
  static const failed = 'Không tạo được liên kết. Kiểm tra mạng rồi thử lại.';
  static const link = 'Liên kết';

  // Xem trước trong chat
  static const previewTitle = 'Xem trước trong chat';
  static const previewShow = 'Xem thẻ';
  static const previewNote = 'Trong chat chỉ hiện thẻ chung, không lộ giờ hay địa điểm.';
  static const previewWhatShows = 'Cái gì hiện, cái gì không';
  static const previewExplain = 'Nhóm chat có thể có người ngoài team. Thẻ chỉ mang thông tin chung — như nhau cho ghi chú, sự kiện và lời mời.';
  static const shows = 'Hiện: tên app và tên miền';
  static const hides = 'Không hiện: tiêu đề, giờ, địa điểm, tên không gian, nội dung';
  static const zalo = 'Zalo';
  static const line = 'LINE';

  // Chia sẻ sự kiện
  static const eventTitle = 'Chia sẻ sự kiện';
  static const eventOpensThis = 'Liên kết mở đúng lần họp này';
  static const eventSeries = 'Chuỗi lặp hằng tuần — người nhận thấy đúng ngày được chia sẻ, không phải cả chuỗi.';
  static const recipientSees = 'Người nhận sẽ thấy';
  static const ownTimezone = 'Giờ theo múi giờ của từng người';
  static const needLogin = 'Cần đăng nhập và là thành viên. Từ sự kiện, họ vào được ghi chú sự kiện theo quyền của mình.';
  static const creating = 'Đang tạo liên kết…';

  // Mời qua liên kết
  static const inviteTitle = 'Gửi liên kết mời';
  static const onlyAdmin = 'Chỉ Chủ sở hữu và Quản trị viên mới gửi được liên kết mời';
  static const onlyAdminHint = 'Bạn có thể nhờ họ mời đồng đội, hoặc xem ai đang ở trong không gian.';
  static const viewMembers = 'Xem thành viên';
  static const inviteHeadline = 'Mời đồng đội vào bằng một liên kết';
  static const roleLabel = 'Vai trò khi vào';
  static const roleNoAdmin = 'Quản trị viên chỉ cấp qua lời mời email hoặc đổi vai trò — không qua liên kết, vì liên kết có thể bị chuyển tiếp.';
  static const ttlLabel = 'Hạn dùng';
  static const ttlDay = '24 giờ';
  static const ttlWeek = '7 ngày';
  static const ttlMonth = '30 ngày';
  static const messageLabel = 'Lời nhắn gửi kèm';
  static const messageHint = 'Ví dụ: Vào nhóm mình nhé';
  static const messageNoName = 'Lời nhắn không nêu tên không gian — thẻ xem trước trong chat cũng không lộ.';
  static const messageLeaks = 'Lời nhắn đang nêu tên không gian. Hãy bỏ tên đi.';
  static const forwardedHint = 'Nếu liên kết bị chuyển tiếp, hạn dùng và thu hồi giúp bạn kiểm soát.';
  static const manage = 'Quản lý và thu hồi liên kết';
  static const noLinks = 'Chưa có liên kết nào';
  static const revoke = 'Thu hồi';
  static const revoked = 'Đã thu hồi';
  static const whatNonUsersSee = 'Người chưa cài app sẽ thấy gì?';
  static const createLink = 'Tạo liên kết';
  static const shownOnce = 'Liên kết chỉ hiện một lần. Hãy sao chép hoặc gửi ngay.';
  static const forbidden = 'Bạn không có quyền thực hiện thao tác này';

  // Mở liên kết
  static const openTitle = 'Mở liên kết';
  static const openEvent = 'Mở sự kiện';
  static const viewInvite = 'Xem lời mời';
  static const expiredTitle = 'Liên kết đã hết hạn';
  static const expiredText = 'Nhờ người gửi cho bạn một liên kết mới.';
  static const revokedTitle = 'Liên kết đã bị thu hồi';
  static const revokedText = 'Người gửi đã thu hồi liên kết này. Nhờ họ gửi liên kết mới.';
  static const exhaustedTitle = 'Liên kết đã hết lượt dùng';
  static const exhaustedText = 'Liên kết này chỉ dùng được một số lần nhất định. Nhờ người gửi tạo liên kết mới.';
  static const notFoundTitle = 'Không tìm thấy liên kết';
  static const notFoundText = 'Liên kết có thể đã bị gõ sai. Kiểm tra lại với người gửi.';
  static const validTitleEvent = 'Bạn được chia sẻ một sự kiện';
  static const validTitleInvite = 'Bạn được mời vào một không gian';
  static const validText = 'Đăng nhập bằng tài khoản của bạn để xem. Nội dung chỉ hiện khi bạn là thành viên.';
  static const loading = 'Đang mở liên kết';
  static const unsupported = 'App chưa mở được loại liên kết này';
}
