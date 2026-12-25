import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/prefs.dart';

/// Trạng thái phiên cho redirect (docs/APP-FLOW-AND-STRUCTURE.md mục 3).
/// TODO(M1): thay bằng Firebase Auth + hồ sơ người dùng thật (đồng ý, danh sách không gian).
class SessionState {
  const SessionState({this.signedIn = false, this.consented = false, this.workspaceChosen = false, this.expired = false});

  /// [expired]: mất phiên ngoài ý muốn (thu hồi, đổi mật khẩu ở máy khác). Khác "chưa đăng nhập": giữ cờ đồng ý/không gian để đăng nhập lại đúng chỗ.
  final bool signedIn, consented, workspaceChosen, expired;

  SessionState copyWith({bool? signedIn, bool? consented, bool? workspaceChosen, bool? expired}) => SessionState(
        signedIn: signedIn ?? this.signedIn,
        consented: consented ?? this.consented,
        workspaceChosen: workspaceChosen ?? this.workspaceChosen,
        expired: expired ?? this.expired,
      );
}

class SessionNotifier extends Notifier<SessionState> {
  /// Đích deep link lưu lại khi chưa đăng nhập; đăng nhập và đồng ý xong mới đi tiếp. Không phải state để khỏi kích hoạt redirect.
  String? pendingLocation;

  /// Đã đăng nhập trong lần chạy này (khác với phiên được khôi phục): chỉ khi đó mới gợi ý thiết lập lần đầu.
  bool signedInThisRun = false;

  static const _consentKey = 'pref.session.consented', _workspaceKey = 'pref.session.workspaceChosen', _ownerKey = 'pref.session.ownerUid';

  /// Đã đồng ý và đã chọn không gian được khôi phục khi mở lại app (không đòi onboarding lần nữa). `signedIn` thì do repository đăng nhập
  /// xác nhận (xem `AuthController`), nên không lưu ở đây.
  @override
  SessionState build() {
    final p = ref.read(sharedPreferencesProvider);
    return SessionState(consented: p?.getBool(_consentKey) ?? false, workspaceChosen: p?.getBool(_workspaceKey) ?? false);
  }

  void _persist(SessionState s) {
    final p = ref.read(sharedPreferencesProvider);
    p?.setBool(_consentKey, s.consented);
    p?.setBool(_workspaceKey, s.workspaceChosen);
  }

  /// Tài khoản sở hữu cờ đồng ý/không gian đang lưu. Lưu trên máy: app có thể bị tắt lúc phiên đã mất rồi người khác đăng nhập.
  String? _memOwner;
  String? get _owner => _memOwner ?? ref.read(sharedPreferencesProvider)?.getString(_ownerKey);
  void _setOwner(String? uid) {
    _memOwner = uid;
    final p = ref.read(sharedPreferencesProvider);
    uid == null ? p?.remove(_ownerKey) : p?.setString(_ownerKey, uid);
  }

  bool _expectLoss = false;

  /// Đăng nhập thành công của [uid]. Cờ đang lưu là của tài khoản KHÁC thì bỏ hết (đồng ý, không gian). Đích chỉ bỏ khi vừa hết phiên trong
  /// lần chạy này (là màn của tài khoản cũ); sau khi mở lại app thì đích là liên kết người dùng vừa mở nên giữ.
  void signIn({String? uid}) {
    final owner = _owner;
    if (owner != null && uid != owner && (uid != null || state.expired)) signOut(keepPending: !state.expired);
    if (uid != null) _setOwner(uid);
    _expectLoss = false;
    signedInThisRun = true;
    state = state.copyWith(signedIn: true, expired: false);
  }

  /// Báo trước: mất phiên kế tiếp là do chính người dùng (xóa tài khoản), không phải hết phiên.
  void expectSessionLoss() => _expectLoss = true;

  /// Hủy báo trước (việc đó thất bại, người dùng vẫn đăng nhập).
  void cancelExpectedLoss() => _expectLoss = false;

  /// Phiên mất ở nơi khác. Chủ ý (đã báo trước) → đăng xuất hẳn như cũ; ngoài ý muốn → [SessionState.expired], giữ cờ và đích.
  void loseSession({String? uid}) {
    if (_expectLoss) {
      signOut();
      return;
    }
    if (uid != null) _setOwner(uid);
    signedInThisRun = false;
    state = state.copyWith(signedIn: false, expired: true);
  }

  void consent() {
    state = state.copyWith(consented: true);
    _persist(state);
  }

  void chooseWorkspace() {
    state = state.copyWith(workspaceChosen: true);
    _persist(state);
  }


  /// Đăng xuất và xóa đích đã lưu để phiên sau không dùng nhầm đích của phiên trước.
  /// [keepPending] chỉ dùng khi chủ ý đặt đích rồi mới đổi tài khoản (màn lời mời).
  void signOut({bool keepPending = false}) {
    if (!keepPending) pendingLocation = null;
    signedInThisRun = false;
    _setOwner(null);
    _expectLoss = false;
    state = const SessionState();
    _persist(state);
  }

  /// Lấy đích đã lưu (và xóa nó); không có thì trả [fallback].
  String takePending(String fallback) {
    final p = pendingLocation;
    pendingLocation = null;
    return p ?? fallback;
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

// '/delete/done': tài khoản vừa bị xóa nên phiên đã mất; màn kết quả tĩnh vẫn phải hiện.
const _public = {'/welcome', '/login', '/legal', '/session-expired', '/delete/done'};
const _onboarding = {'/welcome', '/login', '/consent', '/intro', '/choose'};

bool _isJoin(String path) => path.startsWith('/join/');

/// Quy tắc redirect, một chỗ duy nhất:
/// 1. Chưa đăng nhập → /welcome; vừa mất phiên ngoài ý muốn → /session-expired (trừ màn công khai và /join/:token tự hiện trạng thái "cần đăng nhập").
/// 2. Đã đăng nhập chưa đồng ý → /consent.
/// 3. Đã đồng ý chưa có không gian → /choose (cho phép /intro, tạo, tham gia).
/// 4. Xong hết mà vào màn mở đầu → /notes.
/// Trả null nếu giữ nguyên. [onDeferred] nhận đích cần lưu khi bị chặn.
String? guardRedirect(SessionState s, Uri uri, {void Function(String location)? onDeferred}) {
  final path = uri.path;
  if (!s.signedIn) {
    if (_public.contains(path) || _isJoin(path)) return null;
    onDeferred?.call(uri.toString());
    return s.expired ? '/session-expired' : '/welcome';
  }
  if (!s.consented) {
    if (path == '/consent' || path == '/legal') return null;
    if (_isJoin(path)) onDeferred?.call(uri.toString());
    return '/consent';
  }
  if (!s.workspaceChosen) {
    // /consent vẫn được phép: ngay sau khi đồng ý, màn này còn hiện thêm một nhịp trước khi sang /intro.
    if (path == '/legal' || path == '/consent' || path == '/intro' || path == '/choose' || path.startsWith('/workspace/') || _isJoin(path)) return null;
    return '/choose';
  }
  if (_onboarding.contains(path)) return '/notes';
  return null;
}
