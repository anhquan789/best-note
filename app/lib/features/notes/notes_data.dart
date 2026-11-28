/// Dữ liệu mẫu lấy từ design/prototype/assets/js/data.js.
/// TODO(M2): thay bằng Repository đọc từ Drift/Firestore.
class NoteUser {
  const NoteUser(this.name, this.short, this.color);
  final String name, short;
  final int color;

  /// Prototype hiển thị từ cuối của tên (vd. "Linh Trần" → "Trần").
  String get displayName => name.split(' ').last;
}

class NoteItem {
  const NoteItem({
    required this.title,
    required this.preview,
    required this.time,
    required this.pinned,
    required this.folder,
    required this.tags,
    required this.by,
    required this.collab,
    required this.colorIndex,
  });
  final String title, preview, time, folder;
  final bool pinned;
  final List<String> tags;
  final NoteUser by;
  final int collab;
  final int colorIndex; // 0..7 ↔ --c1..--c8
}

class FolderItem {
  const FolderItem(this.name, this.colorIndex);
  final String name;
  final int colorIndex;
}

const _u1 = NoteUser('Quân Phạm', 'Q', 0xFF0F766E);
const _u2 = NoteUser('Linh Trần', 'L', 0xFFDB2777);
const _u3 = NoteUser('田中 優子', '田', 0xFF2563EB);
const _u6 = NoteUser('Hà Lê', 'H', 0xFFCA8A04);

const mockFolders = [
  FolderItem('Họp hằng tuần', 0),
  FolderItem('Ý tưởng sản phẩm', 2),
  FolderItem('Khách hàng', 4),
];

const mockTags = ['kế-hoạch', 'khách-hàng', 'ưu-tiên', '設計', 'retro'];

const mockNotes = [
  NoteItem(title: 'Họp kế hoạch quý 4', preview: 'Mục tiêu: ra bản beta trước 15/12. Việc cần làm: chốt phạm vi, phân công…', time: '14:20', pinned: true, folder: 'Họp hằng tuần', tags: ['kế-hoạch'], by: _u2, collab: 2, colorIndex: 0),
  NoteItem(title: 'Retro sprint 12', preview: 'Tốt: giao đúng hạn. Cần cải thiện: review chậm. Hành động: …', time: 'Hôm qua', pinned: true, folder: 'Họp hằng tuần', tags: ['retro'], by: _u3, collab: 0, colorIndex: 1),
  NoteItem(title: '顧客インタビューまとめ', preview: '田中さん：オフラインでも使えることが最重要。日本語入力の…', time: 'Hôm qua', pinned: false, folder: 'Khách hàng', tags: ['khách-hàng'], by: _u3, collab: 0, colorIndex: 2),
  NoteItem(title: 'Ý tưởng: ghi chú theo giọng nói', preview: 'Cho phép đọc nhanh một ý, tự chuyển thành checklist.', time: 'T2', pinned: false, folder: 'Ý tưởng sản phẩm', tags: [], by: _u1, collab: 0, colorIndex: 3),
  NoteItem(title: 'Danh sách việc tuần này', preview: '☐ Gửi báo giá  ☐ Đặt phòng họp  ☑ Cập nhật website', time: 'T2', pinned: false, folder: '', tags: ['ưu-tiên'], by: _u1, collab: 0, colorIndex: 5),
  NoteItem(title: 'Menu tiệc cuối năm', preview: 'Khoảng 24 người. Hỏi dị ứng: hải sản, đậu phộng.', time: '20/10', pinned: false, folder: '', tags: [], by: _u6, collab: 0, colorIndex: 6),
  NoteItem(title: 'Quy trình onboarding nhân sự mới', preview: 'Ngày 1: tài khoản, thiết bị. Ngày 2: giới thiệu team…', time: '18/10', pinned: false, folder: 'Họp hằng tuần', tags: ['kế-hoạch'], by: _u2, collab: 0, colorIndex: 7),
];
