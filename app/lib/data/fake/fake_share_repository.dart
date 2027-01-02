import 'dart:async';
import '../errors/err_code.dart';
import 'dart:math';

import '../../core/utils/secure_code.dart';
import '../models/share_link.dart';
import '../repositories/share_repository.dart';

enum FakeShareScenario { normal, loading, error, trash, noAccess }

/// Bản giả trong bộ nhớ (debug và test). Cư xử như bản thật phải cư xử (xem `shareRepositoryContract`): mã mạnh, bật công khai
/// idempotent, tắt rồi bật ra mã mới và mã cũ bị thu hồi vĩnh viễn.
class FakeShareRepository implements ShareRepository {
  FakeShareRepository([this.scenario = FakeShareScenario.normal, this.random]);
  final FakeShareScenario scenario;

  /// Nguồn ngẫu nhiên để test tất định; null = Random.secure().
  final Random? random;
  final _member = <String, ShareLink>{};
  final _public = <String, ShareLink>{};
  final _revoked = <String>{};

  Future<void> _lag() => Future<void>.delayed(const Duration(milliseconds: 250));

  /// Mã mới, không trùng bất kỳ mã đang dùng hay đã thu hồi.
  String _freshCode() {
    final taken = {..._member.values.map((l) => l.code), ..._public.values.map((l) => l.code), ..._revoked};
    while (true) {
      final c = newSecureCode(random: random);
      if (!taken.contains(c)) return c;
    }
  }

  @override
  Future<ShareState> load(String noteId) async {
    if (scenario == FakeShareScenario.loading) return Completer<ShareState>().future;
    await _lag();
    if (scenario == FakeShareScenario.error) throw ShareException(ErrCode.shareStateLoadFail.msg);
    if (scenario == FakeShareScenario.trash) return const ShareState(blocked: ShareBlock.trash);
    if (scenario == FakeShareScenario.noAccess) return const ShareState(blocked: ShareBlock.noAccess);
    return ShareState(member: _member[noteId], public: _public[noteId]);
  }

  @override
  Future<ShareLink> createMemberLink(String noteId) async {
    await _lag();
    return _member[noteId] ??= ShareLink(code: _freshCode(), isPublic: false);
  }

  @override
  Future<ShareLink> enablePublic(String noteId) async {
    await _lag();
    return _public[noteId] ??= ShareLink(code: _freshCode(), isPublic: true);
  }

  @override
  Future<void> disablePublic(String noteId) async {
    await _lag();
    final old = _public.remove(noteId);
    if (old != null) _revoked.add(old.code);
  }

  @override
  Future<ShareResolve> resolve(String code) async {
    if ([..._member.values, ..._public.values].any((l) => l.code == code)) return ShareResolve.active;
    return _revoked.contains(code) ? ShareResolve.revoked : ShareResolve.notFound;
  }
}
