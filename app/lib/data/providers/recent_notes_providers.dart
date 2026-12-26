import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/guards.dart';
import '../../core/state/prefs.dart';
import '../db/database_file_name.dart' show encodeUidForKey;
import 'database_providers.dart' show currentUserIdProvider;
import 'workspace_admin_providers.dart' show currentWorkspaceIdProvider;

const _prefix = 'pref.recentNotes.';
const _max = 20;

/// Mã các ghi chú đã mở, mới nhất đứng đầu, riêng từng tài khoản và không gian. Chỉ nằm trên máy (shared_preferences),
/// chỉ lưu mã nên ghi chú đã xóa hoặc mất quyền tự không hiện.
class RecentNotesNotifier extends Notifier<List<String>> {
  late String _key;

  @override
  List<String> build() {
    _key = '$_prefix${encodeUidForKey(ref.watch(currentUserIdProvider))}.${ref.watch(currentWorkspaceIdProvider)}';
    return ref.read(sharedPreferencesProvider)?.getStringList(_key) ?? const [];
  }

  void opened(String id) {
    if (id.isEmpty || (state.isNotEmpty && state.first == id)) return;
    state = [id, ...state.where((x) => x != id)].take(_max).toList();
    ref.read(sharedPreferencesProvider)?.setStringList(_key, state).catchError((Object _) => false);
  }
}

final recentNotesProvider = NotifierProvider<RecentNotesNotifier, List<String>>(RecentNotesNotifier.new);

/// Đăng xuất (gồm cả sau khi xóa tài khoản) thì bỏ mọi danh sách đã mở, như lịch sử tìm kiếm. Gốc app theo dõi provider này.
final recentNotesCleanupProvider = Provider<void>((ref) {
  ref.listen(sessionProvider.select((s) => s.signedIn), (prev, next) {
    if (prev != true || next) return;
    final prefs = ref.read(sharedPreferencesProvider);
    for (final k in [...?prefs?.getKeys()]) {
      if (k.startsWith(_prefix)) prefs!.remove(k);
    }
    ref.invalidate(recentNotesProvider);
  });
});
