import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../drift/drift_attachments_repository.dart';
import '../fake/fake_attachments_repository.dart';
import '../fake/fake_file_picker.dart';
import '../models/note_attachment.dart';
import '../repositories/attachments_repository.dart';
import '../repositories/file_picker_service.dart';
import 'database_providers.dart';
import 'reminder_providers.dart' show releaseModeProvider;
import '../../core/utils/ids.dart';

/// Release dùng repository Drift (dữ liệu thật trong máy); debug/test dùng bản giả.
final attachmentsRepositoryProvider = Provider<AttachmentsRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) {
    return DriftAttachmentsRepository(ref.watch(appDatabaseProvider), now: () => DateTime.now().toUtc(), actorId: () => ref.read(currentUserIdProvider), newId: newUuid, outbox: ref.watch(outboxRecorderProvider));
  }
  return FakeAttachmentsRepository();
});

/// Bộ chọn tệp/ảnh của hệ điều hành; null = chưa có bản thật (release): màn hình báo "chưa khả dụng" thay vì dùng bản giả âm thầm.
/// TODO(M2): nối `file_picker`/`image_picker` thật và xin quyền ảnh/máy ảnh.
final filePickerProvider = Provider<FilePickerService?>((ref) => ref.watch(releaseModeProvider) ? null : FakeFilePicker());

class AttachmentDeniedException implements Exception {
  const AttachmentDeniedException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Tệp đính kèm của một ghi chú. Thêm/gỡ/thử lại cập nhật ngay (lạc quan, hoàn lại khi lỗi). Quyền (editor+) được kiểm ở đây,
/// nên không phụ thuộc giao diện; Security Rules vẫn là kiểm soát thật ở M2.
class AttachmentsNotifier extends AsyncNotifier<List<NoteAttachment>> {
  AttachmentsNotifier(this.noteId);
  final String noteId;

  @override
  Future<List<NoteAttachment>> build() => ref.watch(attachmentsRepositoryProvider).list(noteId);

  /// Ném [AttachmentException] khi tệp không hợp lệ, [AttachmentDeniedException] khi không có quyền.
  Future<NoteAttachment> add({required String name, required int sizeBytes, String localPath = ''}) async => throw UnimplementedError();

  Future<void> remove(String id) async => throw UnimplementedError();

  Future<void> retry(String id) async => throw UnimplementedError();
}

final attachmentsProvider = AsyncNotifierProvider.autoDispose.family<AttachmentsNotifier, List<NoteAttachment>, String>(AttachmentsNotifier.new, retry: (_, _) => null);
