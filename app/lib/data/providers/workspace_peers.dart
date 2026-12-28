import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/member.dart';
import 'members_providers.dart' show membersRepositoryProvider;

/// Người viết ở không gian chung mà máy này đã biết: [members] theo mã, [asked] là mã đã hỏi máy chủ (không có trong [members] thì đã rời).
class KnownPeers {
  const KnownPeers({this.members = const {}, this.asked = const {}});
  final Map<String, Member> members;
  final Set<String> asked;
}

/// Tên người viết ở không gian chung, hỏi máy chủ NGẦM và chỉ khi gặp mã chưa biết: danh sách ghi chú không chờ mạng,
/// và mỗi lần ghi không đọc lại cả danh sách thành viên (mỗi lần đọc là tiền và thời gian).
class WorkspacePeersNotifier extends Notifier<KnownPeers> {
  var _busy = false;

  @override
  KnownPeers build() {
    ref.watch(membersRepositoryProvider); // đổi không gian hay tài khoản: hỏi lại từ đầu
    _busy = false;
    return const KnownPeers();
  }

  /// Báo các mã đang cần tên. Hỏng (mất mạng) thì thôi; lần đọc danh sách sau sẽ hỏi lại.
  Future<void> need(Set<String> ids) async {
    if (_busy || state.asked.containsAll(ids)) return;
    _busy = true;
    final repo = ref.read(membersRepositoryProvider);
    try {
      final members = {for (final m in await repo.load()) m.id: m};
      if (!ref.mounted || !identical(repo, ref.read(membersRepositoryProvider))) return;
      state = KnownPeers(members: members, asked: {...state.asked, ...ids, ...members.keys});
    } catch (_) {
      // Chưa biết thì giao diện không hiện tác giả.
    } finally {
      if (ref.mounted && identical(repo, ref.read(membersRepositoryProvider))) _busy = false;
    }
  }
}

final workspacePeersProvider = NotifierProvider<WorkspacePeersNotifier, KnownPeers>(WorkspacePeersNotifier.new);
