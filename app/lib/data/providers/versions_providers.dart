import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../fake/fake_versions_repository.dart';
import '../repositories/versions_repository.dart';
import '../versions/version_history.dart';
import 'members_providers.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Bản giả chỉ dùng khi KHÔNG phải release; release chưa có bản thật (TODO(chờ chủ dự án): nối máy chủ) nên giao diện báo "chưa khả dụng".
final versionsRepositoryProvider = Provider<VersionsRepository?>((ref) => ref.watch(releaseModeProvider) ? null : FakeVersionsRepository());

/// Lịch sử mới nhất lên đầu.
final versionHistoryProvider = FutureProvider.autoDispose.family<List<DocVersion>, String>(
  (ref, noteId) async {
    final repo = ref.watch(versionsRepositoryProvider);
    if (repo == null) throw const VersionException(VersionError.failed);
    return newestFirst(await repo.history(noteId));
  },
  retry: (_, _) => null,
);

/// Khôi phục một phiên bản: cần quyền sửa, cần mạng (D-48); thành công thì làm mới lịch sử. Lỗi → [VersionException].
final versionRestoreProvider = Provider<Future<DocVersion> Function(String noteId, String versionId)>((ref) => (noteId, versionId) async {
      if (!ref.read(currentRoleProvider).canEdit) throw const VersionException(VersionError.forbidden);
      if (ref.read(offlineProvider)) throw const VersionException(VersionError.needsNetwork);
      final repo = ref.read(versionsRepositoryProvider);
      if (repo == null) throw const VersionException(VersionError.failed);
      final v = await repo.restore(noteId, versionId, actorId: ref.read(meIdProvider));
      ref.invalidate(versionHistoryProvider(noteId));
      return v;
    });

/// Đặt/sửa/xóa tên phiên bản: cần quyền sửa và mạng (như khôi phục); không đổi nội dung; thành công thì làm mới lịch sử. Lỗi → [VersionException].
final versionRenameProvider = Provider<Future<DocVersion> Function(String noteId, String versionId, String? name)>((ref) => (noteId, versionId, name) async {
      if (!ref.read(currentRoleProvider).canEdit) throw const VersionException(VersionError.forbidden);
      if (ref.read(offlineProvider)) throw const VersionException(VersionError.needsNetwork);
      final repo = ref.read(versionsRepositoryProvider);
      if (repo == null) throw const VersionException(VersionError.failed);
      final v = await repo.rename(noteId, versionId, name);
      ref.invalidate(versionHistoryProvider(noteId));
      return v;
    });
