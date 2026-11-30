import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../fake/fake_share_repository.dart';
import '../models/share_link.dart';
import '../repositories/share_repository.dart';

/// Bản release phải nối repository thật (M4); chỉ debug/test dùng bản giả.
final shareRepositoryProvider = Provider<ShareRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('ShareRepository thật chưa được nối (M4). Ghi đè shareRepositoryProvider.');
  return FakeShareRepository();
});

/// Tên miền của liên kết chia sẻ. TODO(M4): lấy từ AppEnv theo flavor.
final shareHostProvider = Provider<String>((ref) => 'teamnotes.example');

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

  /// Bật liên kết công khai: chỉ Chủ sở hữu/Quản trị viên, cần mạng.
  Future<void> enablePublic() async {
    if (_cur.blocked != null) throw const ShareException('Không chia sẻ được ghi chú này');
    if (!ref.read(currentRoleProvider).canAdmin) throw const ShareException('Chỉ Chủ sở hữu hoặc Quản trị viên mới bật được liên kết công khai');
    _requireOnline('bật liên kết công khai');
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

/// Tên không gian đang mở. Khung khai báo (bước ĐỎ).
final currentWorkspaceNameProvider = Provider<String>((ref) => '');
