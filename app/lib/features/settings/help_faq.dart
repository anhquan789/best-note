/// Một câu hỏi thường gặp trong màn Trợ giúp.
class FaqItem {
  const FaqItem(this.question, this.answer);
  final String question, answer;
}

/// Nội dung nháp, chủ dự án chỉnh khi có trang hỗ trợ thật.
const List<FaqItem> helpFaq = [
  FaqItem('Làm sao để cả team cùng xem lịch và ghi chú?', 'Tạo không gian làm việc rồi mời đồng đội bằng liên kết mời. Mọi người trong không gian thấy cùng lịch và ghi chú.'),
  FaqItem('App có dùng được khi không có mạng không?', 'Có. Bạn vẫn xem và sửa được; thay đổi được lưu trên máy và gửi lên máy chủ khi có mạng trở lại.'),
  FaqItem('Tôi muốn app chỉ đồng bộ bằng Wi-Fi.', 'Vào Cài đặt › Đồng bộ và tiết kiệm dữ liệu, bật "Chỉ Wi-Fi". Khi dùng dữ liệu di động, thay đổi sẽ chờ tới khi có Wi-Fi.'),
  FaqItem('Làm sao khóa app bằng vân tay hoặc Face ID?', 'Vào Cài đặt › Khóa ứng dụng, bật khóa và chọn sau bao lâu thì hỏi lại.'),
  FaqItem('Ghi chú đã xóa có lấy lại được không?', 'Có. Ghi chú nằm trong thùng rác một thời gian trước khi bị xóa hẳn; bạn khôi phục từ đó.'),
  FaqItem('Tuần của tôi bắt đầu từ Chủ Nhật, đổi thế nào?', 'Vào Cài đặt › Ngôn ngữ và khu vực › Tuần bắt đầu từ, rồi chọn ngày bạn muốn.'),
];
