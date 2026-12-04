import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/versions_repository.dart';
import '../versions/version_history.dart';

/// Bản giả chỉ dùng khi KHÔNG phải release; release chưa có bản thật nên giao diện báo "chưa khả dụng".
final versionsRepositoryProvider = Provider<VersionsRepository?>((ref) => null);

/// Lịch sử mới nhất lên đầu.
final versionHistoryProvider = FutureProvider.autoDispose.family<List<DocVersion>, String>((ref, noteId) async => const []);

/// Khôi phục một phiên bản: cần quyền sửa, cần mạng; thành công thì làm mới lịch sử. Lỗi → [VersionException].
final versionRestoreProvider = Provider<Future<DocVersion> Function(String noteId, String versionId)>((ref) => (noteId, versionId) async => throw const VersionException(VersionError.failed));
