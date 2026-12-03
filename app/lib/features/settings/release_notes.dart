/// Một bản phát hành trong màn "Có gì mới".
class ReleaseNote {
  const ReleaseNote({required this.version, required this.date, required this.items});
  final String version;
  final DateTime date;
  final List<String> items;
}

/// Mới nhất đứng đầu. Nội dung do chủ dự án chỉnh khi phát hành thật.
final List<ReleaseNote> releaseNotes = [
  ReleaseNote(version: '1.0.0', date: DateTime(2026, 12, 4), items: const [
    'Lịch tháng, tuần, ngày và danh sách; chọn ngày đầu tuần và giờ 12/24.',
    'Ghi chú, thư mục, thẻ, thùng rác và tìm kiếm.',
    'Khóa ứng dụng bằng sinh trắc học và tiết kiệm dữ liệu khi đồng bộ.',
    'Cỡ chữ lớn hơn và giao diện sáng/tối.',
  ]),
  ReleaseNote(version: '0.9.0', date: DateTime(2026, 11, 20), items: const [
    'Bản thử nghiệm đầu tiên: không gian làm việc, ghi chú và sự kiện.',
  ]),
];
