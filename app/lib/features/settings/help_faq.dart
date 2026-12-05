/// Một câu hỏi thường gặp trong màn Trợ giúp.
class FaqItem {
  const FaqItem(this.question, this.answer);
  final String question, answer;
}

/// Chỉ nêu tính năng chạy được ở bản release hiện tại (chưa có sinh trắc học, đồng bộ máy chủ, liên kết mời);
/// thêm câu mới khi tính năng đó nối xong. Nội dung nháp, chủ dự án chỉnh khi có trang hỗ trợ thật.
const List<FaqItem> helpFaq = [
  FaqItem('App có dùng được khi không có mạng không?', 'Có. Ghi chú và lịch được lưu ngay trên máy nên bạn xem và sửa được mà không cần mạng.'),
  FaqItem('Ghi chú đã xóa có lấy lại được không?', 'Có. Ghi chú nằm trong thùng rác một thời gian trước khi bị xóa hẳn; bạn khôi phục từ đó.'),
  FaqItem('Tuần của tôi bắt đầu từ Chủ Nhật, đổi thế nào?', 'Vào Cài đặt › Ngôn ngữ và khu vực › Tuần bắt đầu từ, rồi chọn ngày bạn muốn.'),
  FaqItem('Chữ trong app quá nhỏ, làm sao phóng to?', 'Vào Cài đặt › Cỡ chữ và trợ năng, rồi chọn cỡ chữ bạn muốn hoặc để app theo cỡ chữ của máy.'),
  FaqItem('Làm sao đổi giữa giao diện sáng và tối?', 'Vào Cài đặt › Giao diện, rồi chọn Sáng, Tối hoặc Theo hệ thống.'),
];
