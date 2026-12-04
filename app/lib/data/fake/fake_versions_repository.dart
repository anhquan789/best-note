import '../repositories/versions_repository.dart';
import '../versions/version_history.dart';

/// Lịch sử phiên bản giả trong bộ nhớ (debug/test). Ghi chú chưa có lịch sử thì sinh sẵn một lịch sử mẫu ổn định.
class FakeVersionsRepository implements VersionsRepository {
  FakeVersionsRepository({Map<String, List<DocVersion>>? seed, DateTime Function()? now, String Function()? newId});

  /// Lịch sử mẫu 5 phiên bản của [noteId] (tạo sớm → muộn), phiên bản cuối là bản hiện tại.
  static List<DocVersion> sampleHistory(String noteId) => const [];

  @override
  Future<List<DocVersion>> history(String noteId) async => const [];

  @override
  Future<DocVersion> restore(String noteId, String versionId, {required String actorId}) async => throw const VersionException(VersionError.failed);
}
