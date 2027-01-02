import 'dart:io' show Directory;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/err_code.dart';
import '../../core/state/app_state.dart';
import '../drift/attachment_cleanup.dart';
import '../drift/drift_attachments_repository.dart';
import '../storage/attachment_files.dart';
import '../storage/attachment_references.dart';
import '../fake/fake_attachments_repository.dart';
import '../fake/fake_file_picker.dart';
import '../models/note_attachment.dart';
import '../repositories/attachments_repository.dart';
import 'rescue_providers.dart' show databaseDirProvider;
import '../repositories/file_picker_service.dart';
import '../storage/file_picker_plugin.dart';
import '../storage/local_file_picker.dart';
import 'silent_reload.dart' show stayAlive;
import 'database_providers.dart';
import 'reminder_providers.dart' show releaseModeProvider;
import '../../core/utils/ids.dart';

/// Release dùng repository Drift (dữ liệu thật trong máy); debug/test dùng bản giả.
final attachmentsRepositoryProvider = Provider<AttachmentsRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) {
    return DriftAttachmentsRepository(ref.watch(appDatabaseProvider), now: () => DateTime.now().toUtc(), actorId: () => ref.read(currentUserIdProvider), newId: newUuid, outbox: ref.watch(outboxRecorderProvider), removeFiles: ref.watch(localFileRemoverProvider));
  }
  return FakeAttachmentsRepository();
});

/// Có nơi để tải tệp đính kèm lên không. Dữ liệu thật trong máy chưa nối Storage nên không: giao diện không được ghi "chờ tải lên"
/// hay hứa tự tải. Bản giả (debug/test) mô phỏng đủ các trạng thái.
final fileUploadAvailableProvider = Provider<bool>((ref) => !ref.watch(useLocalDataProvider));

/// Thư mục kho tệp đính kèm hiện tại (đổi được trong test).
final attachmentStoreDirProvider = Provider<Future<Directory> Function()>((_) => attachmentsStoreDir);

/// Đường dẫn thật của tệp đính kèm [localPath] trên máy này (tìm theo tên khi thư mục app đã đổi chỗ, Q346).
final attachmentFilePathProvider = FutureProvider.family<String, String>((ref, localPath) async => resolveAttachmentPath(localPath, await ref.read(attachmentStoreDirProvider)()));

/// Xóa tệp cục bộ trong kho đính kèm (tệp bị gỡ, ghi chú xóa hẳn, bản chép của lần thêm lỗi), trừ tệp mà tài khoản khác trên máy còn dùng.
/// Đường dẫn rỗng/không có thì bỏ qua; không bao giờ ném lỗi. Mọi nơi xóa tệp đính kèm phải đi qua đây.
final localFileRemoverProvider = Provider<LocalFileRemover?>((ref) => (paths) => deleteUnreferencedFiles(ref.read(databaseDirProvider), paths));

/// Bộ chọn tệp/ảnh của hệ điều hành. Release dùng bản thật (`file_picker`, sao chép tệp vào kho cục bộ `attachments/` của app);
/// debug/test dùng `FakeFilePicker`. Không bao giờ null: không còn nút "chưa khả dụng" ở bản thật.
final filePickerProvider = Provider<FilePickerService?>((ref) {
  if (!ref.watch(releaseModeProvider)) return FakeFilePicker();
  return LocalFilePickerService(
    raw: FilePickerPlugin(),
    storeDir: attachmentsStoreDir,
    newId: newUuid,
  );
});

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

  AttachmentsRepository get _repo => ref.read(attachmentsRepositoryProvider);
  List<NoteAttachment> get _items => state.asData?.value ?? const [];

  void _requireEdit() {
    if (!ref.read(currentRoleProvider).canEdit) throw AttachmentDeniedException(ErrCode.attachViewOnly.msg);
  }

  /// Ném [AttachmentException] khi tệp không hợp lệ, [AttachmentDeniedException] khi không có quyền.
  Future<NoteAttachment> add({required String name, required int sizeBytes, String localPath = ''}) => stayAlive(ref, () => _add(name: name, sizeBytes: sizeBytes, localPath: localPath));

  Future<NoteAttachment> _add({required String name, required int sizeBytes, String localPath = ''}) async {
    try {
      _requireEdit();
      final a = await _repo.add(noteId, name: name, sizeBytes: sizeBytes, localPath: localPath);
      state = AsyncData([..._items, a]);
      return a;
    } catch (_) {
      await discard(localPath); // không có bản ghi thì bản chép trong kho không còn ai dùng (Q341)
      rethrow;
    }
  }

  /// Bỏ bản chép trong kho của một tệp vừa chọn mà không được thêm (không phải ảnh, không đủ quyền, thêm lỗi). Lỗi xóa tệp bị nuốt.
  Future<void> discard(String localPath) async {
    if (localPath.isEmpty) return;
    await AttachmentCleanup.removeAfterCommit(ref.read(localFileRemoverProvider), [localPath]);
  }

  /// Gỡ ngay (lạc quan); repository lỗi thì đặt tệp lại đúng vị trí cũ rồi ném lại lỗi.
  Future<void> remove(String id) => stayAlive(ref, () => _remove(id));

  Future<void> _remove(String id) async {
    _requireEdit();
    final before = _items;
    state = AsyncData([for (final a in before) if (a.id != id) a]);
    try {
      await _repo.remove(id);
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }

  /// Thử lại tệp thất bại: đổi trạng thái ngay (lạc quan), lỗi thì hoàn lại.
  Future<void> retry(String id) => stayAlive(ref, () => _retry(id));

  Future<void> _retry(String id) async {
    _requireEdit();
    final before = _items;
    state = AsyncData([for (final a in before) a.id == id && a.status == AttachmentStatus.failed ? a.copyWith(status: AttachmentStatus.local) : a]);
    try {
      await _repo.retry(id);
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }
}

final attachmentsProvider = AsyncNotifierProvider.autoDispose.family<AttachmentsNotifier, List<NoteAttachment>, String>(AttachmentsNotifier.new, retry: (_, _) => null);
