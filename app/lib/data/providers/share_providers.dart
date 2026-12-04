import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/env/app_env.dart';
import '../../core/state/app_state.dart';
import '../fake/fake_share_repository.dart';
import '../models/share_link.dart';
import '../repositories/share_repository.dart';

/// Bản release phải nối repository thật (M4); chỉ debug/test dùng bản giả.
final shareRepositoryProvider = Provider<ShareRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('ShareRepository thật chưa được nối (M4). Ghi đè shareRepositoryProvider.');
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

  void _requireOnline(String what) {
    if (ref.read(offlineProvider)) throw ShareException('Cần mạng để $what');
  }

  Future<T> _guard<T>(Future<T> Function() op) async {
    try {
      return await op();
    } on ShareException {
      rethrow;
    } catch (_) {
      throw const ShareException('Không thực hiện được. Kiểm tra mạng rồi thử lại.');
    }
  }

  /// Tạo liên kết thành viên nếu chưa có (cần mạng). Có rồi thì không làm gì.
  Future<void> ensureMemberLink() async {
    final cur = _cur;
    if (cur.blocked != null || cur.member != null) return;
    _requireOnline('tạo liên kết');
    final link = await _guard(() => ref.read(shareRepositoryProvider).createMemberLink(noteId));
    state = AsyncData(_cur.copyWith(member: link));
  }

  Future<void>? _enabling;

  /// Bật liên kết công khai: chỉ Chủ sở hữu/Quản trị viên, cần mạng. IDEMPOTENT: đang bật thì không làm gì (giữ nguyên mã);
  /// gọi chồng khi một lần bật đang chạy (bấm đúp, thử lại) dùng chung đúng một lần gọi repository nên không sinh mã thừa còn hiệu lực.
  Future<void> enablePublic() {
    if (_cur.blocked != null) return Future.error(const ShareException('Không chia sẻ được ghi chú này'));
    if (!ref.read(currentRoleProvider).canAdmin) return Future.error(const ShareException('Chỉ Chủ sở hữu hoặc Quản trị viên mới bật được liên kết công khai'));
    if (ref.read(offlineProvider)) return Future.error(const ShareException('Cần mạng để bật liên kết công khai'));
    if (_cur.public != null) return Future.value();
    return _enabling ??= _enable().whenComplete(() => _enabling = null);
  }

  Future<void> _enable() async {
    final link = await _guard(() => ref.read(shareRepositoryProvider).enablePublic(noteId));
    state = AsyncData(_cur.copyWith(public: link));
  }

  /// Tắt liên kết công khai: liên kết ngừng dùng ngay.
  Future<void> disablePublic() async {
    if (!ref.read(currentRoleProvider).canAdmin) throw const ShareException('Chỉ Chủ sở hữu hoặc Quản trị viên mới tắt được liên kết công khai');
    _requireOnline('tắt liên kết công khai');
    await _guard(() => ref.read(shareRepositoryProvider).disablePublic(noteId));
    state = AsyncData(_cur.copyWith(clearPublic: true));
  }
}

final shareProvider = AsyncNotifierProvider.autoDispose.family<ShareNotifier, ShareState, String>(ShareNotifier.new, retry: (_, _) => null);

/// Tên không gian đang mở. TODO(M1): lấy từ không gian hiện tại (workspaces/{wid}.name) khi có Firebase.
final currentWorkspaceNameProvider = Provider<String>((ref) => 'Studio Hoa Mai');
