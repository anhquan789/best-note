import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/prefs.dart' show sharedPreferencesProvider;
import '../local/local_workspace_store.dart' show localWorkspaceId;
import '../models/member.dart';
import 'cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'database_providers.dart' show currentUserIdProvider;
import 'members_providers.dart' show membersProvider, membersRepositoryProvider;
import 'workspace_admin_providers.dart' show currentWorkspaceIdProvider;

/// Tên thành viên của không gian chung đã biết lần cuối, nhớ trên máy (mỗi tài khoản, mỗi không gian một danh sách) để mở app không mạng
/// vẫn hiện đúng tên. Chỉ mã, tên, chữ cái đầu, màu, vai; KHÔNG lưu email. Xóa khi rời hoặc bị gỡ ([forget]).
class PeersCache {
  const PeersCache(this._prefs);
  final SharedPreferences? _prefs;

  static const _prefix = 'peers.v1.';
  static String _key(String uid, String wid) => '$_prefix$uid.$wid';

  Map<String, Member> load(String uid, String wid) {
    final raw = _prefs?.getString(_key(uid, wid));
    if (raw == null) return const {};
    try {
      return {
        for (final e in jsonDecode(raw) as List)
          (e as Map)['id'] as String: Member(
            id: e['id'] as String,
            name: e['n'] as String,
            initial: e['i'] as String,
            colorIndex: e['c'] as int,
            role: WorkspaceRole.values.asNameMap()[e['r']] ?? WorkspaceRole.viewer,
          ),
      };
    } catch (_) {
      return const {}; // hỏng thì coi như chưa biết, không làm app lỗi
    }
  }

  Future<void> save(String uid, String wid, Iterable<Member> members) async => _prefs?.setString(_key(uid, wid), jsonEncode([for (final m in members) {'id': m.id, 'n': m.name, 'i': m.initial, 'c': m.colorIndex, 'r': m.role.name}]));

  Future<void> forget(String uid, String wid) async => _prefs?.remove(_key(uid, wid));

  /// Tài khoản [uid] bị xóa: quên người ở mọi không gian của nó.
  Future<void> forgetAccount(String uid) async {
    final p = _prefs;
    if (p == null) return;
    for (final k in p.getKeys().where((k) => k.startsWith('$_prefix$uid.')).toList()) {
      await p.remove(k);
    }
  }
}

final peersCacheProvider = Provider<PeersCache>((ref) => PeersCache(ref.watch(sharedPreferencesProvider)));

/// Người viết ở không gian chung mà máy này đã biết: [members] theo mã, [asked] là mã đã hỏi máy chủ (không có trong [members] thì đã rời).
class KnownPeers {
  const KnownPeers({this.members = const {}, this.asked = const {}, this.sure = false});
  final Map<String, Member> members;
  final Set<String> asked;

  /// Danh sách đã được máy chủ trả lời trong phiên này: vắng mặt nghĩa là đã rời. Chưa thì (danh sách nhớ lại có thể cũ) chưa được khẳng định.
  final bool sure;
}

/// Tên người viết ở không gian chung, hỏi máy chủ NGẦM và chỉ khi gặp mã chưa biết: danh sách ghi chú không chờ mạng,
/// và mỗi lần ghi không đọc lại cả danh sách thành viên (mỗi lần đọc là tiền và thời gian).
class WorkspacePeersNotifier extends Notifier<KnownPeers> {
  var _busy = false;
  late String _uid, _wid;

  @override
  KnownPeers build() {
    ref.watch(membersRepositoryProvider); // đổi không gian hay tài khoản: hỏi lại từ đầu
    _uid = ref.watch(currentUserIdProvider);
    _wid = ref.watch(currentWorkspaceIdProvider);
    _busy = false;
    // Tên lần cuối đã biết hiện ngay (kể cả không mạng); `asked` rỗng nên vẫn hỏi máy chủ một lần để làm mới, và người vắng mặt chưa bị coi là đã rời.
    return KnownPeers(members: ref.read(peersCacheProvider).load(_uid, _wid));
  }

  /// Nhận danh sách mới nhất từ máy chủ (màn đã tải sẵn): hiện tên và nhớ lại, không đọc thêm.
  /// [wid] là nơi danh sách thuộc về: đã đổi không gian trong lúc đó thì bỏ, không ghi người của nơi này vào nơi kia.
  void adopt(String wid, List<Member> list) {
    if (wid != _wid) return;
    final members = {for (final m in list) m.id: m};
    final same = members.length == state.members.length && members.entries.every((e) => state.members[e.key]?.name == e.value.name && state.members[e.key]?.role == e.value.role);
    if (same && state.sure) return;
    state = KnownPeers(members: members, asked: {...state.asked, ...members.keys}, sure: true);
    unawaited(ref.read(peersCacheProvider).save(_uid, _wid, list));
  }

  /// Báo các mã đang cần tên. Hỏng (mất mạng) thì thôi; lần đọc danh sách sau sẽ hỏi lại.
  Future<void> need(Set<String> ids) async {
    if (_busy || state.asked.containsAll(ids)) return;
    _busy = true;
    final repo = ref.read(membersRepositoryProvider);
    try {
      final members = {for (final m in await repo.load()) m.id: m};
      if (!ref.mounted || !identical(repo, ref.read(membersRepositoryProvider))) return;
      state = KnownPeers(members: members, asked: {...state.asked, ...ids, ...members.keys}, sure: true);
      unawaited(ref.read(peersCacheProvider).save(_uid, _wid, members.values));
    } catch (_) {
      // Chưa biết thì giao diện không hiện tác giả.
    } finally {
      if (ref.mounted && identical(repo, ref.read(membersRepositoryProvider))) _busy = false;
    }
  }
}

final workspacePeersProvider = NotifierProvider<WorkspacePeersNotifier, KnownPeers>(WorkspacePeersNotifier.new);

/// Ai là ai để ghi tên người viết ở bình luận, lịch sử phiên bản, thùng rác: MỘT nguồn cho mọi màn. Danh sách sống của màn Thành viên
/// (khi đã tải) đè lên danh sách đã nhớ; không có mạng thì dùng danh sách đã nhớ. [sure] false thì người vắng mặt chưa chắc đã rời.
class AuthorDirectory {
  const AuthorDirectory(this.members, {required this.sure});
  final Map<String, Member> members;
  final bool sure;

  /// Tên hiện ra cho [id] (không phải mình): có tên thì tên; chưa đặt tên thì [unnamed]; không có trong danh sách thì [former] khi chắc đã rời,
  /// ngược lại để trống (không đoán).
  String nameOf(String id, {required String unnamed, required String former}) {
    final m = members[id];
    if (m != null) return m.name.trim().isEmpty ? unnamed : m.name;
    return sure ? former : '';
  }
}

final authorDirectoryProvider = Provider<AuthorDirectory>((ref) {
  final live = ref.watch(membersProvider).asData?.value;
  final wid = ref.watch(currentWorkspaceIdProvider);
  final shared = ref.watch(cloudAdminUidProvider) != null && wid != localWorkspaceId;
  if (!shared) return AuthorDirectory({for (final m in live ?? const <Member>[]) m.id: m}, sure: true);
  final peers = ref.watch(workspacePeersProvider);
  if (live != null) Future.microtask(() => ref.mounted ? ref.read(workspacePeersProvider.notifier).adopt(wid, live) : null);
  return AuthorDirectory({...peers.members, if (live != null) for (final m in live) m.id: m}, sure: live != null || peers.sure);
});
