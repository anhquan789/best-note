import 'dart:async';
import 'dart:math';

import '../models/share_link.dart';
import '../repositories/share_repository.dart';

enum FakeShareScenario { normal, loading, error, trash, noAccess }

/// Mã mẫu lấy từ design/prototype/screens/10-share-links/share-note.html (k7Qx9a, Zr83mW); chỉ dùng cho debug và test.
class FakeShareRepository implements ShareRepository {
  FakeShareRepository([this.scenario = FakeShareScenario.normal, this.random]);
  final FakeShareScenario scenario;

  /// Nguồn ngẫu nhiên để test tất định; null = Random.secure().
  final Random? random;
  final _member = <String, ShareLink>{};
  final _public = <String, ShareLink>{};

  Future<void> _lag() => Future<void>.delayed(const Duration(milliseconds: 250));

  @override
  Future<ShareState> load(String noteId) async {
    if (scenario == FakeShareScenario.loading) return Completer<ShareState>().future;
    await _lag();
    if (scenario == FakeShareScenario.error) throw const ShareException('Chưa tải được trạng thái chia sẻ. Thử lại khi có mạng.');
    if (scenario == FakeShareScenario.trash) return const ShareState(blocked: ShareBlock.trash);
    if (scenario == FakeShareScenario.noAccess) return const ShareState(blocked: ShareBlock.noAccess);
    return ShareState(member: _member[noteId], public: _public[noteId]);
  }

  @override
  Future<ShareLink> createMemberLink(String noteId) async {
    await _lag();
    return _member[noteId] ??= const ShareLink(code: 'k7Qx9a', isPublic: false);
  }

  @override
  Future<ShareLink> enablePublic(String noteId) async {
    await _lag();
    return _public[noteId] = const ShareLink(code: 'Zr83mW', isPublic: true);
  }

  @override
  Future<void> disablePublic(String noteId) async {
    await _lag();
    _public.remove(noteId);
  }

  @override
  Future<ShareResolve> resolve(String code) => throw UnimplementedError('resolve');
}
