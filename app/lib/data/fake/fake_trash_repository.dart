import 'dart:async';

import '../errors/err_code.dart';
import '../models/note.dart';
import '../repositories/event_notes_repository.dart';
import '../repositories/trash_repository.dart';

enum FakeTrashScenario { normal, empty, loading, error }

/// Dữ liệu mẫu lấy từ design/prototype/screens/03-notes/note-trash.html, chỉ dùng cho debug và test.
class FakeTrashRepository implements TrashRepository {
  /// [links]: kho liên kết sự kiện ⇄ ghi chú; có thì xóa vĩnh viễn gỡ liên kết của ghi chú (debug giống release).
  FakeTrashRepository([this.scenario = FakeTrashScenario.normal, DateTime Function()? clock, this.links]) : _clock = clock ?? DateTime.now;
  final EventNotesRepository? links;
  final FakeTrashScenario scenario;
  final DateTime Function() _clock;

  @override
  Future<List<TrashedNote>> load() async {
    if (scenario == FakeTrashScenario.loading) return Completer<List<TrashedNote>>().future;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    switch (scenario) {
      case FakeTrashScenario.error:
        throw TrashException(ErrCode.trashLoadFail.msg);
      case FakeTrashScenario.empty:
        return const [];
      default:
        final now = _clock();
        DateTime ago(int d) => now.subtract(Duration(days: d));
        return [
          TrashedNote(id: 't1', title: 'Retro sprint 11', preview: 'Tốt: demo trơn tru. Cần cải thiện: họp quá dài.', deletedBy: 'Linh Trần', trashedAt: ago(2), folderId: 'f1', colorIndex: 1),
          TrashedNote(id: 't2', title: 'Menu thử nghiệm quán mới', preview: 'Bún chả, nem rán, chè đậu xanh. Giá dự kiến 65.000đ/suất.', deletedBy: 'Hà Lê', trashedAt: ago(7), colorIndex: 6),
          TrashedNote(id: 't3', title: '旧仕様メモ（ログイン画面）', preview: '旧仕様：メールとパスワードでログイン。新仕様：GoogleとAppleのみ。', deletedBy: '田中 優子', trashedAt: ago(12), folderId: 'f2', colorIndex: 2),
          TrashedNote(id: 't4', title: 'Danh sách khách hàng Hà Nội', preview: 'Công ty A — anh Hùng. Công ty B — chị Lan.', deletedBy: 'Phương Võ', trashedAt: ago(24), folderId: 'f_deleted', colorIndex: 4),
          TrashedNote(id: 't5', title: 'Ý tưởng logo bản nháp', preview: 'Ba hướng: hoa mai, bút mực, lịch tờ. Chốt hoa mai + bút mực.', deletedBy: 'Quân Phạm', trashedAt: ago(29), folderId: 'f2', colorIndex: 3),
        ];
    }
  }

  @override
  Future<void> restore(String id) => Future<void>.delayed(const Duration(milliseconds: 200));

  @override
  Future<void> undoRestore(String id) => Future<void>.delayed(const Duration(milliseconds: 200));

  @override
  Future<void> purge(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await links?.unlinkNote(id);
  }
}
