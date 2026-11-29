import 'dart:async';

import '../models/note.dart';
import '../repositories/trash_repository.dart';

enum FakeTrashScenario { normal, empty, loading, error }

/// Dữ liệu mẫu lấy từ design/prototype/screens/03-notes/note-trash.html, chỉ dùng cho debug và test.
class FakeTrashRepository implements TrashRepository {
  FakeTrashRepository([this.scenario = FakeTrashScenario.normal]);
  final FakeTrashScenario scenario;

  @override
  Future<List<TrashedNote>> load() async {
    if (scenario == FakeTrashScenario.loading) return Completer<List<TrashedNote>>().future;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    switch (scenario) {
      case FakeTrashScenario.error:
        throw const TrashException('Chưa tải được thùng rác. Thử lại khi có mạng.');
      case FakeTrashScenario.empty:
        return const [];
      default:
        return const [
          TrashedNote(id: 't1', title: 'Retro sprint 11', preview: 'Tốt: demo trơn tru. Cần cải thiện: họp quá dài.', deletedBy: 'Linh Trần', daysAgo: 2, folder: 'Họp hằng tuần', colorIndex: 1),
          TrashedNote(id: 't2', title: 'Menu thử nghiệm quán mới', preview: 'Bún chả, nem rán, chè đậu xanh. Giá dự kiến 65.000đ/suất.', deletedBy: 'Hà Lê', daysAgo: 7, colorIndex: 6),
          TrashedNote(id: 't3', title: '旧仕様メモ（ログイン画面）', preview: '旧仕様：メールとパスワードでログイン。新仕様：GoogleとAppleのみ。', deletedBy: '田中 優子', daysAgo: 12, folder: 'Ý tưởng sản phẩm', colorIndex: 2),
          TrashedNote(id: 't4', title: 'Danh sách khách hàng Hà Nội', preview: 'Công ty A — anh Hùng. Công ty B — chị Lan.', deletedBy: 'Phương Võ', daysAgo: 24, folder: 'Khách hàng cũ', folderGone: true, colorIndex: 4),
          TrashedNote(id: 't5', title: 'Ý tưởng logo bản nháp', preview: 'Ba hướng: hoa mai, bút mực, lịch tờ. Chốt hoa mai + bút mực.', deletedBy: 'Quân Phạm', daysAgo: 29, folder: 'Ý tưởng sản phẩm', colorIndex: 3),
        ];
    }
  }

  @override
  Future<void> restore(String id) => Future<void>.delayed(const Duration(milliseconds: 200));

  @override
  Future<void> purge(String id) => Future<void>.delayed(const Duration(milliseconds: 200));
}
