import '../../core/utils/note_time.dart';
import 'dart:async';

import '../errors/err_code.dart';
import '../models/note.dart';
import '../repositories/notes_repository.dart';

/// Kịch bản của bản giả: bình thường, rỗng, không bao giờ xong (đang tải), lỗi mạng.
enum FakeNotesScenario { normal, empty, loading, error }

/// Dữ liệu mẫu lấy từ design/prototype/assets/js/data.js, chỉ dùng cho debug và test.
/// TODO(M2): thay bằng repository đọc từ Drift/Firestore.
class FakeNotesRepository implements NotesRepository {
  const FakeNotesRepository([this.scenario = FakeNotesScenario.normal]);
  final FakeNotesScenario scenario;

  @override
  Future<NotesSnapshot> loadNotes() async {
    if (scenario == FakeNotesScenario.loading) return Completer<NotesSnapshot>().future;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    switch (scenario) {
      case FakeNotesScenario.error:
        throw NotesLoadException(ErrCode.localDataOk.msg);
      case FakeNotesScenario.empty:
        return const NotesSnapshot(notes: []);
      default:
        return NotesSnapshot(notes: _notes);
    }
  }
}

/// Bản giả có trạng thái: các thao tác ghi chú (ghim, chuyển thư mục, xóa…) đổi danh sách này nên giao diện debug phản hồi thật.
class FakeNotesStore extends FakeNotesRepository {
  FakeNotesStore() : items = List.of(_notes);
  final List<NoteItem> items;

  @override
  Future<NotesSnapshot> loadNotes() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return NotesSnapshot(notes: List.of(items));
  }
}

const _u1 = NoteUser('Quân Phạm', 'Q', 0);
const _u2 = NoteUser('Linh Trần', 'L', 3);
const _u3 = NoteUser('田中 優子', '田', 1);
const _u6 = NoteUser('Hà Lê', 'H', 5);

DateTime _ago(Duration d) => DateTime.now().toUtc().subtract(d);

final _notes = [
  NoteItem(id: 'n1', title: 'Họp kế hoạch quý 4', preview: 'Mục tiêu: ra bản beta trước 15/12. Việc cần làm: chốt phạm vi, phân công…', time: const NoteTime(NoteTimeKind.clock, text: '14:20'), pinned: true, folderId: 'f1', tagIds: ['t1'], by: _u2, collab: 2, colorIndex: 0, updatedAtUtc: _ago(Duration(hours: 1)), hasChecklist: true),
  NoteItem(id: 'n2', title: 'Retro sprint 12', preview: 'Tốt: giao đúng hạn. Cần cải thiện: review chậm. Hành động: …', time: const NoteTime(NoteTimeKind.yesterday), pinned: true, folderId: 'f1', tagIds: ['t5'], by: _u3, collab: 0, colorIndex: 1, updatedAtUtc: _ago(Duration(days: 1))),
  NoteItem(id: 'n3', title: '顧客インタビューまとめ', preview: '田中さん：オフラインでも使えることが最重要。日本語入力の…', time: const NoteTime(NoteTimeKind.yesterday), pinned: false, folderId: 'f3', tagIds: ['t2'], by: _u3, collab: 0, colorIndex: 2, updatedAtUtc: _ago(Duration(days: 2))),
  NoteItem(id: 'n4', title: 'Ý tưởng: ghi chú theo giọng nói', preview: 'Cho phép đọc nhanh một ý, tự chuyển thành checklist.', time: const NoteTime(NoteTimeKind.weekday, weekday: DateTime.monday), pinned: false, folderId: 'f2', tagIds: [], by: _u1, collab: 0, colorIndex: 3, updatedAtUtc: _ago(Duration(days: 3))),
  NoteItem(id: 'n5', title: 'Danh sách việc tuần này', preview: '☐ Gửi báo giá  ☐ Đặt phòng họp  ☑ Cập nhật website', time: const NoteTime(NoteTimeKind.weekday, weekday: DateTime.monday), pinned: false, folderId: '', tagIds: ['t3'], by: _u1, collab: 0, colorIndex: 5, updatedAtUtc: _ago(Duration(days: 4)), hasChecklist: true),
  NoteItem(id: 'n6', title: 'Menu tiệc cuối năm', preview: 'Khoảng 24 người. Hỏi dị ứng: hải sản, đậu phộng.', time: const NoteTime(NoteTimeKind.date, text: '20/10'), pinned: false, folderId: '', tagIds: [], by: _u6, collab: 0, colorIndex: 6, updatedAtUtc: _ago(Duration(days: 20))),
  NoteItem(id: 'n7', title: 'Quy trình onboarding nhân sự mới', preview: 'Ngày 1: tài khoản, thiết bị. Ngày 2: giới thiệu team…', time: const NoteTime(NoteTimeKind.date, text: '18/10'), pinned: false, folderId: 'f1', tagIds: ['t1'], by: _u2, collab: 0, colorIndex: 7, updatedAtUtc: _ago(Duration(days: 22))),
];
