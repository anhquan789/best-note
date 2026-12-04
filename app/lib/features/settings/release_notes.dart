/// Một bản phát hành trong màn "Có gì mới".
class ReleaseNote {
  const ReleaseNote({required this.version, required this.date, required this.items});
  final String version;
  final DateTime date;
  final List<String> items;
}

/// Mới nhất đứng đầu. Chỉ ghi chức năng chạy được ở bản phát hành (không bịa lịch sử, không khoe tính năng chưa nối).
/// Ngày 0.1.0 là ngày mở PR release v0.1.0. Thêm bản mới khi Tech Lead phát hành.
final List<ReleaseNote> releaseNotes = [
  ReleaseNote(version: '0.1.0', date: DateTime(2026, 12, 3), items: const [
    'Lịch tháng, tuần, ngày và danh sách; chọn ngày đầu tuần, giờ 12/24 và hiện số tuần.',
    'Tạo nhanh sự kiện với thời lượng mặc định tùy chọn.',
    'Ghi chú, thư mục, thẻ, thùng rác và tìm kiếm.',
    'Cỡ chữ lớn hơn và giao diện sáng/tối.',
  ]),
];
