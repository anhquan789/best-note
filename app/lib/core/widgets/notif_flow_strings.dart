/// Chuỗi của luồng xin quyền thông báo (SCR-NOTIF-PRIMER, SCR-NOTIF-OSPROMPT, SCR-NOTIF-DENIED). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class NotifFlowStrings {
  static const close = 'Đóng';
  static const primerTitle = 'Để bạn không lỡ cuộc họp';
  static const primerLead = 'Team Notes chỉ nhắn khi có việc thật sự cần bạn: lời nhắc sự kiện, việc được giao và bình luận nhắc đến bạn. Bạn tắt được bất cứ lúc nào.';
  static const primerBadge1 = 'Chỉ 3 loại';
  static const primerBadge2 = 'Không quảng cáo';
  static const primerBadge3 = 'Tắt từng loại';
  static const primerFoot = 'Từ chối cũng không sao — mọi tính năng vẫn dùng được, bạn bật lại ở Cài đặt.';
  static const primerYes = 'Bật thông báo';
  static const primerLater = 'Để sau';
  static const deniedTitle = 'Thông báo đang tắt';
  static const deniedSub = 'Bật lại trong 3 bước';
  static const deniedLead = 'Bạn vẫn dùng đủ mọi tính năng. Lời nhắc vẫn được ghi trong app, chỉ là máy sẽ không đẩy lên màn hình.';
  static const deniedStep1 = 'Mở Cài đặt của máy';
  static const deniedStep2 = 'Chọn Team Notes › Thông báo';
  static const deniedStep3 = 'Bật "Cho phép thông báo"';
  static const deniedNote = 'Tên các mục có thể khác chút tùy phiên bản hệ điều hành.';
  static const deniedOpen = 'Mở Cài đặt';
  static const deniedStillOff = 'Thông báo vẫn đang tắt. Hãy bật rồi quay lại app.';

  // Xem thử thông báo ở màn giải thích
  static const previewHint = 'Chạm một dòng để xem thử thông báo trông thế nào';
  static const previewEvent = 'Lời nhắc sự kiện';
  static const previewTask = 'Việc được giao';
  static const previewComment = 'Bình luận mới';
  static const previewEventTitle = 'Họp tuần sản phẩm bắt đầu sau 10 phút';
  static const previewEventBody = 'Phòng Hà Nội · 09:00';
  static const previewTaskTitle = 'Linh giao cho bạn: Gửi báo giá cho Kuma';
  static const previewTaskBody = 'Hạn thứ Sáu';
  static const previewCommentTitle = 'Minh nhắc đến bạn trong "Họp ngân sách"';
  static const previewCommentBody = '"Bạn xem giúp mục chi phí quảng cáo nhé"';
  static const previewApp = 'Team Notes · bây giờ';

  // Hộp thoại hệ điều hành mô phỏng (chỉ bản debug)
  static const osTitle = '"Team Notes" muốn gửi thông báo cho bạn';
  static const osBody = 'Thông báo có thể gồm cảnh báo, âm thanh và nhãn biểu tượng. Bạn chỉnh được trong Cài đặt.';
  static const osAllow = 'Cho phép';
  static const osDeny = 'Không cho phép';
  static const osNote = 'Đây là hộp thoại của hệ điều hành mô phỏng — bản thật do máy hiển thị, app không sửa được chữ.';
}
