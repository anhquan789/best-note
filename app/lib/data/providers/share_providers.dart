import '../errors/err_code.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/env/app_env.dart';
import '../../core/state/app_state.dart';
import '../fake/fake_share_repository.dart';
import '../local/unavailable_share_repository.dart';
import 'silent_reload.dart' show stayAlive;
import 'reminder_providers.dart' show releaseModeProvider;
import 'workspace_admin_providers.dart' show currentWorkspaceProvider;
import '../models/share_link.dart';
import '../repositories/share_repository.dart';

/// Bản release phải nối repository thật (M4); chỉ debug/test dùng bản giả.
final shareRepositoryProvider = Provider<ShareRepository>((ref) {
  // Release chưa có máy chủ chia sẻ: báo "chưa khả dụng" có lý do thay vì ném ngoại lệ lạ (R0).
  if (ref.watch(releaseModeProvider)) return UnavailableShareRepository();
  return FakeShareRepository();
});

/// Tên miền của liên kết chia sẻ theo flavor (AppEnv).
final shareHostProvider = Provider<String?>((ref) => ref.watch(appEnvProvider).shareHost);

/// Chia sẻ bằng liên kết chỉ dùng được khi flavor có tên miền (prod chưa có thì ẩn).
final shareAvailableProvider = Provider<bool>((ref) => ref.watch(shareHostProvider) != null);

/// Trạng thái chia sẻ của một ghi chú. Bật/tắt công khai và tạo liên kết kiểm quyền và mạng ngay trong notifier;
/// lỗi thì giữ nguyên trạng thái cũ (không lạc quan vì bật công khai là quyết định nhạy cảm, chờ máy chủ xác nhận).
class ShareNotifier extends AsyncNotifier<ShareState> {
  ShareNotifier(this.noteId);
  final String noteId;

  @override
  Future<ShareState> build() => ref.watch(shareRepositoryProvider).load(noteId);

  ShareState get _cur => state.asData?.value ?? const ShareState();

  void _requireOnline(ErrCode needed) {
    if (ref.read(offlineProvider)) throw ShareException(needed.msg);
  }

  Future<T> _guard<T>(Future<T> Function() op) async {
    try {
      return await op();
    } on ShareException {
      rethrow;
    } catch (_) {
      throw ShareException(ErrCode.actionFailed.msg);
    }
  }

  /// Tạo liên kết thành viên nếu chưa có (cần mạng). Có rồi thì không làm gì.
  Future<void> ensureMemberLink() => stayAlive(ref, () => _ensureMemberLink());

  Future<void> _ensureMemberLink() async {
    final cur = _cur;
    if (cur.blocked != null || cur.member != null) return;
    _requireOnline(ErrCode.linkCreateNet);
    final link = await _guard(() => ref.read(shareRepositoryProvider).createMemberLink(noteId));
    state = AsyncData(_cur.copyWith(member: link));
  }

  Future<void>? _enabling;

  /// Bật liên kết công khai: chỉ Chủ sở hữu/Quản trị viên, cần mạng. IDEMPOTENT: đang bật thì không làm gì (giữ nguyên mã);
  /// gọi chồng khi một lần bật đang chạy (bấm đúp, thử lại) dùng chung đúng một lần gọi repository nên không sinh mã thừa còn hiệu lực.
  Future<void> enablePublic() {
    if (_cur.blocked != null) return Future.error(ShareException(ErrCode.cannotShareNote.msg));
    if (!ref.read(currentRoleProvider).canAdmin) return Future.error(ShareException(ErrCode.publicLinkOnPerm.msg));
    if (ref.read(offlineProvider)) return Future.error(ShareException(ErrCode.publicLinkOnNet.msg));
    if (_cur.public != null) return Future.value();
    return _enabling ??= stayAlive(ref, _enable).whenComplete(() => _enabling = null);
  }

  Future<void> _enable() async {
    final link = await _guard(() => ref.read(shareRepositoryProvider).enablePublic(noteId));
    state = AsyncData(_cur.copyWith(public: link));
  }

  /// Tắt liên kết công khai: liên kết ngừng dùng ngay.
  Future<void> disablePublic() => stayAlive(ref, () => _disablePublic());

  Future<void> _disablePublic() async {
    if (!ref.read(currentRoleProvider).canAdmin) throw ShareException(ErrCode.publicLinkOffPerm.msg);
    _requireOnline(ErrCode.publicLinkOffNet);
    await _guard(() => ref.read(shareRepositoryProvider).disablePublic(noteId));
    state = AsyncData(_cur.copyWith(clearPublic: true));
  }
}

final shareProvider = AsyncNotifierProvider.autoDispose.family<ShareNotifier, ShareState, String>(ShareNotifier.new, retry: (_, _) => null);

/// Tên không gian đang mở.
final currentWorkspaceNameProvider = Provider<String>((ref) => ref.watch(currentWorkspaceProvider)?.name ?? '');
